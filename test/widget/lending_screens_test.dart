import 'package:decimal/decimal.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:khazana/core/di/data_providers.dart';
import 'package:khazana/core/router/app_router.dart';
import 'package:khazana/core/theme/app_tokens.dart';
import 'package:khazana/data/database/app_database.dart';
import 'package:khazana/features/accounts/providers/account_providers.dart';
import 'package:khazana/features/accounts/providers/transfer_providers.dart';
import 'package:khazana/features/budget/providers/budget_providers.dart';
import 'package:khazana/features/capture/providers/capture_providers.dart';
import 'package:khazana/features/lending/screens/loan_screen.dart';
import 'package:khazana/features/lending/screens/people_screen.dart';
import 'package:khazana/features/lending/screens/split_screen.dart';
import 'package:khazana/features/lending/split_providers.dart';
import 'package:khazana/features/lending/widgets/people_cards.dart';
import 'package:khazana/features/transactions/providers/category_providers.dart';
import 'package:khazana/features/transactions/providers/transaction_providers.dart';
import 'package:khazana/features/transactions/screens/add_transaction_screen.dart';
import 'package:khazana/features/transactions/screens/transactions_screen.dart';
import 'package:khazana_domain/entities/account.dart';
import 'package:khazana_domain/entities/category.dart';
import 'package:khazana_domain/entities/posting.dart';
import 'package:khazana_domain/entities/transaction.dart';
import 'package:khazana_domain/entities/transfer.dart';

/// The lending screens, with lists fed in directly (as in
/// transfer_screen_test) so nothing waits on a live query.
typedef _Bill = ({
  String title,
  Decimal amount,
  Decimal mine,
  Map<String, Decimal> shares,
  String accountId,
  Txn? from,
});

class _FakeSplit extends SplitActions {
  _FakeSplit(super.ref);
  final saved = <_Bill>[];

  @override
  Future<String> save({
    required String title,
    required Decimal amount,
    required DateTime date,
    required String accountId,
    required Decimal myShare,
    required Map<String, Decimal> shares,
    String? categoryId,
    SplitBill? editing,
    Txn? from,
  }) async {
    SplitActions.validate(
      title: title,
      amount: amount,
      myShare: myShare,
      shares: shares,
      categoryId: categoryId,
    );
    saved.add((
      title: title,
      amount: amount,
      mine: myShare,
      shares: shares,
      accountId: accountId,
      from: from,
    ));
    return 'b';
  }
}

class _FakeTransfers extends TransferActions {
  _FakeTransfers(super.ref);
  final saved = <(Decimal, String, String, String?)>[];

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
    saved.add((amount, fromAccountId, toAccountId, replacing?.id));
    return 't';
  }
}

class _NoTxns extends StateNotifier<TransactionState>
    implements TransactionNotifier {
  _NoTxns() : super(const TransactionData([]));
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _NoBudget implements BudgetActions {
  @override
  Future<void> checkAndNotify() async {}
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  late AppDatabase db;
  late _FakeSplit split;
  late _FakeTransfers transfers;
  const vault = 'v1';
  Decimal d(String s) => Decimal.parse(s);

  Account account(String id, String name, String subtype) => Account(
    id: id,
    vaultId: vault,
    name: name,
    type: AccountType.asset,
    subtype: subtype,
  );
  final all = [
    account('bank', 'HDFC', 'bank'),
    account('ravi', 'Ravi', 'receivable'),
    account('priya', 'Priya', 'receivable'),
  ];
  Posting owes(String id, String amount) => Posting(
    id: '$id-$amount',
    vaultId: vault,
    entryId: 'e-$id',
    accountId: id,
    amount: d(amount),
  );

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<void> open(
    WidgetTester tester,
    Widget screen, {
    List<Account>? accounts,
    List<Posting> postings = const [],
    List<Transfer> entries = const [],
    double scale = 1,
  }) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWith((ref) async => db),
          currentVaultIdProvider.overrideWithValue(vault),
          accountListProvider.overrideWith(
            (ref) => Stream.value(accounts ?? all),
          ),
          postingListProvider.overrideWith((ref) => Stream.value(postings)),
          transferListProvider.overrideWith((ref) => Stream.value(entries)),
          splitBillListProvider.overrideWith((ref) => Stream.value(const [])),
          transactionListProvider.overrideWith((ref) => _NoTxns()),
          budgetListProvider.overrideWith((ref) => Stream.value(const [])),
          pendingCaptureListProvider.overrideWith(
            (ref) => Stream.value(const []),
          ),
          categoryListProvider.overrideWith(
            (ref) => Stream.value(const [
              Category(id: 'food', vaultId: vault, name: 'Food'),
            ]),
          ),
          budgetActionsProvider.overrideWithValue(_NoBudget()),
          splitActionsProvider.overrideWith((ref) => split = _FakeSplit(ref)),
          transferActionsProvider.overrideWith(
            (ref) => transfers = _FakeTransfers(ref),
          ),
        ],
        child: MaterialApp.router(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          routerConfig: GoRouter(
            initialLocation: '/s',
            routes: [
              GoRoute(
                path: '/',
                builder: (_, _) => const Scaffold(body: Text('home')),
                routes: [GoRoute(path: 's', builder: (_, _) => screen)],
              ),
              for (final r in [Routes.splitBill, Routes.loan])
                GoRoute(
                  path: r,
                  builder: (_, s) => r == Routes.splitBill
                      ? SplitScreen(
                          args: s.extra is SplitArgs
                              ? s.extra! as SplitArgs
                              : const SplitArgs(),
                        )
                      : LoanScreen(
                          args: s.extra is LoanArgs
                              ? s.extra! as LoanArgs
                              : const LoanArgs(),
                        ),
                ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    final f = find.byKey(ValueKey(key));
    await tester.scrollUntilVisible(
      f,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String key, String value) async {
    await tester.enterText(find.byKey(ValueKey(key)), value);
    await tester.pumpAndSettle();
  }

  Future<void> pickFood(WidgetTester tester) async {
    await tapKey(tester, 'split-category-1');
    await tester.tap(find.text('Food').last);
    await tester.pumpAndSettle();
  }

  testWidgets('a bill split equally saves everyone\'s share to the paisa', (
    tester,
  ) async {
    await open(tester, const SplitScreen());
    await type(tester, 'split-amount', '100');
    await type(tester, 'split-title', 'Dinner');
    await tapKey(tester, 'split-with-ravi');
    await tapKey(tester, 'split-with-priya');
    expect(find.text('₹33.34'), findsOneWidget);
    expect(find.text('₹33.33'), findsNWidgets(2));
    await pickFood(tester);
    await tapKey(tester, 'split-save');

    final b = split.saved.single;
    expect(b.mine, d('33.34'));
    expect(b.shares, {'ravi': d('33.33'), 'priya': d('33.33')});
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('amounts that do not add up say so and save nothing', (
    tester,
  ) async {
    await open(tester, const SplitScreen());
    await type(tester, 'split-amount', '3000');
    await type(tester, 'split-title', 'Trip');
    await tapKey(tester, 'split-with-ravi');
    await tester.tap(find.text('By amount'));
    await tester.pumpAndSettle();
    await type(tester, 'split-exact-ravi', '1000');
    expect(find.text('₹500.00 left to share'), findsOneWidget);
    await pickFood(tester);
    await tapKey(tester, 'split-save');
    expect(find.text('The shares do not add up to the bill.'), findsOneWidget);
    expect(split.saved, isEmpty);
  });

  testWidgets('nobody to split with is refused', (tester) async {
    await open(tester, const SplitScreen());
    await type(tester, 'split-amount', '300');
    await type(tester, 'split-title', 'Tea');
    await tapKey(tester, 'split-save');
    expect(find.text('Add at least one friend to split with.'), findsOneWidget);
  });

  testWidgets('leaving yourself off makes the whole bill theirs', (
    tester,
  ) async {
    await open(tester, const SplitScreen());
    await type(tester, 'split-amount', '900');
    await type(tester, 'split-title', 'Tickets');
    await tapKey(tester, 'split-with-ravi');
    await tester.tap(find.widgetWithText(FilterChip, 'You'));
    await tester.pumpAndSettle();
    await tapKey(tester, 'split-save');
    expect(split.saved.single.mine, Decimal.zero);
    expect(split.saved.single.shares, {'ravi': d('900')});
  });

  testWidgets('people are listed by what they owe, with the total', (
    tester,
  ) async {
    await open(
      tester,
      const PeopleScreen(),
      postings: [owes('ravi', '400'), owes('priya', '1000')],
    );
    expect(find.text('₹1,400.00'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Priya')).dy,
      lessThan(tester.getTopLeft(find.text('Ravi')).dy),
    );
  });

  testWidgets('the card\'s total sits at the right edge', (tester) async {
    await open(
      tester,
      Scaffold(body: ListView(children: const [PeopleCard()])),
      postings: [owes('ravi', '400')],
    );
    // 360 wide, less the card's own padding.
    expect(
      tester.getTopRight(find.text('₹400.00')).dx,
      moreOrLessEquals(360 - AppSpacing.lg, epsilon: 1),
    );
  });

  testWidgets('amounts line up with each other', (tester) async {
    await open(
      tester,
      const PeopleScreen(),
      postings: [owes('ravi', '400'), owes('priya', '100000')],
    );
    expect(
      tester.getTopRight(find.text('₹400.00')).dx,
      moreOrLessEquals(
        tester.getTopRight(find.text('₹1,00,000.00')).dx,
        epsilon: 1,
      ),
    );
  });

  testWidgets('adding a person does not bring the keyboard back', (
    tester,
  ) async {
    await open(tester, const SplitScreen());
    await tester.tap(find.byType(TextField).first);
    await tester.pump();
    expect(tester.testTextInput.isVisible, isTrue);
    await tester.tap(find.byKey(const ValueKey('split-add-person')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('with nobody yet, lending is offered and splitting is not', (
    tester,
  ) async {
    await open(tester, const PeopleScreen(), accounts: [all.first]);
    expect(find.text('Nobody owes you anything'), findsOneWidget);
    expect(find.byKey(const ValueKey('split-a-bill')), findsNothing);
    expect(find.byKey(const ValueKey('lend')), findsOneWidget);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('Activity opens the split form, at text size $scale', (
      tester,
    ) async {
      await open(tester, const TransactionsScreen(), scale: scale);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const ValueKey('split-a-bill')));
      await tester.pumpAndSettle();
      expect(find.byType(SplitScreen), findsOneWidget);
    });
  }

  testWidgets('someone who still owes money cannot be removed', (tester) async {
    await open(
      tester,
      const PersonScreen(personId: 'ravi'),
      postings: [owes('ravi', '400')],
    );
    expect(find.byKey(const ValueKey('got-back')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('person-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(find.text('Ravi is not settled yet'), findsOneWidget);
  });

  testWidgets('a repayment moves money from the friend to the bank', (
    tester,
  ) async {
    await open(tester, const LoanScreen(personId: 'ravi', back: true));
    expect(find.text('Got back'), findsOneWidget);
    await type(tester, 'loan-amount', '1,400');
    await tapKey(tester, 'loan-account');
    await tester.tap(find.text('HDFC').last);
    await tester.pumpAndSettle();
    await tapKey(tester, 'loan-save');
    expect(transfers.saved, [(d('1400'), 'ravi', 'bank', null)]);
  });

  testWidgets('correcting a repayment opens as one', (tester) async {
    await open(
      tester,
      LoanScreen(
        args: LoanArgs(
          editing: Transfer(
            id: 'x',
            vaultId: vault,
            amount: d('400'),
            fromAccountId: 'ravi',
            toAccountId: 'bank',
            date: DateTime(2027),
            createdAt: DateTime(2027),
          ),
        ),
      ),
    );
    expect(find.text('Got back'), findsOneWidget);
    expect(find.text('Ravi'), findsOneWidget);
    expect(find.text('HDFC'), findsOneWidget);
  });

  group('turning a saved entry into what it was', () {
    Txn txn(TxnType type) => Txn(
      id: 'cap',
      vaultId: vault,
      amount: d('2700'),
      type: type,
      categoryId: 'food',
      merchant: 'ravi@upi',
      date: DateTime(2027),
      createdAt: DateTime(2027),
      accountId: 'bank',
    );

    testWidgets('an expense can be split', (tester) async {
      await open(tester, AddTransactionScreen(editing: txn(TxnType.expense)));
      await tapKey(tester, 'txn-split');
      await tapKey(tester, 'split-with-ravi');
      await tapKey(tester, 'split-save');
      final b = split.saved.single;
      expect(b.from?.id, 'cap');
      expect(b.accountId, 'bank');
      expect(b.mine, d('1350'));
      expect(find.text('home'), findsOneWidget, reason: 'not the old form');
    });

    testWidgets('income can be money got back', (tester) async {
      await open(
        tester,
        AddTransactionScreen(editing: txn(TxnType.income)),
        postings: [owes('ravi', '2700')],
      );
      expect(find.byKey(const ValueKey('txn-split')), findsNothing);
      await tapKey(tester, 'txn-loan');
      // Somebody new has nothing to pay back.
      expect(find.byKey(const ValueKey('loan-add-person')), findsNothing);
      await tapKey(tester, 'loan-person-null-2');
      await tester.tap(find.text('Ravi').last);
      await tester.pumpAndSettle();
      await tapKey(tester, 'loan-save');
      expect(transfers.saved, [(d('2700'), 'ravi', 'bank', 'cap')]);
    });

    testWidgets('income stays income when nobody owes anything', (
      tester,
    ) async {
      await open(tester, AddTransactionScreen(editing: txn(TxnType.income)));
      expect(find.byKey(const ValueKey('txn-loan')), findsNothing);
    });
  });

  group('at 200% text on a 360dp phone', () {
    for (final (name, screen) in [
      ('people', const PeopleScreen() as Widget),
      ('person', const PersonScreen(personId: 'ravi')),
      ('split', const SplitScreen()),
      ('loan', const LoanScreen(personId: 'ravi')),
      ('cards', ListView(children: const [ToGetBackCard(), PeopleCard()])),
    ]) {
      testWidgets('$name does not overflow', (tester) async {
        await open(
          tester,
          Scaffold(body: screen),
          postings: [owes('ravi', '1234567.89'), owes('priya', '1000')],
          scale: 2,
        );
        expect(tester.takeException(), isNull);
      });
    }
  });
}
