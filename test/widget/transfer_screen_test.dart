import 'package:decimal/decimal.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:khazana/core/di/data_providers.dart';
import 'package:khazana/core/utils/money_format.dart';
import 'package:khazana/data/database/app_database.dart';
import 'package:khazana/features/accounts/providers/account_providers.dart';
import 'package:khazana/features/accounts/providers/transfer_providers.dart';
import 'package:khazana/features/accounts/screens/add_transfer_screen.dart';
import 'package:khazana/features/accounts/services/ledger_writer.dart';
import 'package:khazana/features/budget/providers/budget_providers.dart';
import 'package:khazana/features/capture/providers/capture_providers.dart';
import 'package:khazana/features/lending/split_providers.dart';
import 'package:khazana/features/transactions/providers/category_providers.dart';
import 'package:khazana/features/transactions/providers/transaction_providers.dart';
import 'package:khazana/features/transactions/screens/transactions_screen.dart';
import 'package:khazana_domain/entities/account.dart';
import 'package:khazana_domain/entities/transaction.dart';
import 'package:khazana_domain/entities/transfer.dart';

/// The phone's Transfer screen, and transfers in the Activity list. Lists are
/// fed in directly, as in transactions_screen_test, so nothing waits on a
/// live query.
class _FakeActions extends TransferActions {
  _FakeActions(super.ref);
  final saved = <(Decimal, String, String)>[];

  @override
  Future<String> save({
    required Decimal amount,
    required String fromAccountId,
    required String toAccountId,
    required DateTime date,
    String? note,
    Transfer? editing,
    Txn? replacing,
    String? splitBillId,
  }) async {
    TransferActions.validate(amount, fromAccountId, toAccountId);
    saved.add((amount, fromAccountId, toAccountId));
    return 'tf';
  }
}

class _FixedTxns extends StateNotifier<TransactionState>
    implements TransactionNotifier {
  _FixedTxns(super.state);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late AppDatabase db;
  const vault = 'v1';
  final cash = LedgerWriter.cashId(vault);
  final bank = Account(
    id: 'bank',
    vaultId: vault,
    name: 'HDFC',
    type: AccountType.asset,
    subtype: 'bank',
  );

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  List<Override> base() => [
    appDatabaseProvider.overrideWith((ref) async => db),
    currentVaultIdProvider.overrideWithValue(vault),
    accountListProvider.overrideWith((ref) => Stream.value([bank])),
  ];

  Widget form(_FakeActions Function(Ref) actions) => ProviderScope(
    overrides: [...base(), transferActionsProvider.overrideWith(actions)],
    child: MaterialApp.router(
      routerConfig: GoRouter(
        initialLocation: '/t',
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => const Scaffold(body: Text('home')),
            routes: [
              GoRoute(path: 't', builder: (_, _) => const AddTransferScreen()),
            ],
          ),
        ],
      ),
    ),
  );

  testWidgets('a transfer from the bank to Cash is saved and the form closes', (
    tester,
  ) async {
    late _FakeActions fake;
    await tester.pumpWidget(form((ref) => fake = _FakeActions(ref)));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('transfer-amount')),
      '2,000',
    );
    await tester.tap(find.byKey(const ValueKey('transfer-from')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('HDFC').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('transfer-save')));
    await tester.pumpAndSettle();

    expect(fake.saved, [(Decimal.parse('2000'), 'bank', cash)]);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('the same account on both sides says so and saves nothing', (
    tester,
  ) async {
    late _FakeActions fake;
    await tester.pumpWidget(form((ref) => fake = _FakeActions(ref)));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('transfer-amount')),
      '500',
    );
    await tester.tap(find.byKey(const ValueKey('transfer-save')));
    await tester.pumpAndSettle();

    expect(find.text('Pick two different accounts.'), findsOneWidget);
    expect(fake.saved, isEmpty);
  });

  testWidgets("the Activity list shows a transfer, outside the day's net", (
    tester,
  ) async {
    final now = DateTime.now();
    final tf = Transfer(
      id: 'tf1',
      vaultId: vault,
      amount: Decimal.parse('2000'),
      fromAccountId: 'bank',
      toAccountId: cash,
      date: now,
      createdAt: now,
    );
    final spend = Txn(
      id: 't1',
      vaultId: vault,
      amount: Decimal.parse('100'),
      type: TxnType.expense,
      categoryId: 'c1',
      date: now,
      createdAt: now,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...base(),
          transferListProvider.overrideWith((ref) => Stream.value([tf])),
          splitBillListProvider.overrideWith((ref) => Stream.value(const [])),
          transactionListProvider.overrideWith(
            (ref) => _FixedTxns(TransactionData([spend])),
          ),
          categoryListProvider.overrideWith((ref) => Stream.value(const [])),
          budgetListProvider.overrideWith((ref) => Stream.value(const [])),
          pendingCaptureListProvider.overrideWith(
            (ref) => Stream.value(const []),
          ),
        ],
        child: const MaterialApp(home: TransactionsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('HDFC to Cash'), findsOneWidget);
    expect(find.text(Money.format(Decimal.parse('2000'))), findsOneWidget);
    // The day's net is the expense alone: the transfer is not spending.
    expect(find.text(Money.format(Decimal.parse('-100'))), findsOneWidget);
  });

  testWidgets('Activity says who a loan or a share of a bill is with', (
    tester,
  ) async {
    final now = DateTime.now();
    Transfer move(String id, String from, String to, {String? bill}) =>
        Transfer(
          id: id,
          vaultId: vault,
          amount: Decimal.parse('500'),
          fromAccountId: from,
          toAccountId: to,
          date: now,
          createdAt: now,
          splitBillId: bill,
        );
    final ravi = Account(
      id: 'ravi',
      vaultId: vault,
      name: 'Ravi',
      type: AccountType.asset,
      subtype: 'receivable',
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...base(),
          accountListProvider.overrideWith((ref) => Stream.value([bank, ravi])),
          transferListProvider.overrideWith(
            (ref) => Stream.value([
              move('a', 'bank', 'ravi'),
              move('b', 'ravi', 'bank'),
              move('c', 'bank', 'ravi', bill: 'dinner'),
            ]),
          ),
          splitBillListProvider.overrideWith(
            (ref) => Stream.value([
              SplitBill(
                id: 'dinner',
                title: 'Dinner',
                amount: Decimal.parse('1000'),
                accountId: 'bank',
                txnId: 't1',
                date: now,
                createdAt: now,
              ),
            ]),
          ),
          transactionListProvider.overrideWith(
            (ref) => _FixedTxns(const TransactionData([])),
          ),
          categoryListProvider.overrideWith((ref) => Stream.value(const [])),
          budgetListProvider.overrideWith((ref) => Stream.value(const [])),
          pendingCaptureListProvider.overrideWith(
            (ref) => Stream.value(const []),
          ),
        ],
        child: const MaterialApp(home: TransactionsScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Lent to Ravi'), findsOneWidget);
    expect(find.text('Got back from Ravi'), findsOneWidget);
    expect(find.text("Ravi's share"), findsOneWidget);
  });
}
