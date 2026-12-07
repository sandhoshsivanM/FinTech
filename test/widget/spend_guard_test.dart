import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:khazana/core/di/data_providers.dart';
import 'package:khazana/features/budget/providers/budget_providers.dart';
import 'package:khazana/features/budget/screens/budget_screen.dart';
import 'package:khazana/features/liabilities/providers/liability_providers.dart';
import 'package:khazana/features/transactions/providers/category_providers.dart';
import 'package:khazana/features/transactions/providers/recurring_providers.dart';
import 'package:khazana/features/transactions/providers/transaction_providers.dart';
import 'package:khazana_domain/entities/budget.dart';
import 'package:khazana_domain/entities/category.dart';
import 'package:khazana_domain/entities/transaction.dart';
import 'package:khazana_domain/repositories/category_repository.dart';
import 'package:khazana_domain/services/savings_guard.dart';

/// Need / want / save labels and the savings guard on Flutter: the sheet saves
/// the label on the category, and the providers behind the dashboard card
/// agree with the shared domain rules.
class _FixedTxns extends StateNotifier<TransactionState>
    implements TransactionNotifier {
  _FixedTxns(super.state);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Cats implements ICategoryRepository {
  final saved = <Category>[];
  @override
  Future<void> save(Category c) async => saved.add(c);
  @override
  Stream<List<Category>> watch(String vaultId) => const Stream.empty();
  @override
  Future<List<Category>> getAll(String vaultId) async => const [];
  @override
  Future<Category?> getById(String id) async => null;
}

const _cats = [
  Category(id: 'food', vaultId: 'v1', name: 'Food'),
  Category(id: 'rent', vaultId: 'v1', name: 'Rent'),
  Category(id: 'gym', vaultId: 'v1', name: 'Gym', kind: 'want'),
  Category(id: 'sal', vaultId: 'v1', name: 'Salary'),
];

Txn _t(String id, String cat, int amount, TxnType type, DateTime date) => Txn(
      id: id,
      vaultId: 'v1',
      amount: Decimal.fromInt(amount),
      type: type,
      categoryId: cat,
      date: date,
      createdAt: date,
    );

void main() {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day, 0, 0, 1);
  final txns = [
    _t('i', 'sal', 30000, TxnType.income, today),
    _t('f', 'food', 1200, TxnType.expense, today),
    _t('g', 'gym', 800, TxnType.expense, today),
    _t('r', 'rent', 9000, TxnType.expense, today),
  ];

  List<Override> base(List<Txn> t) => [
        currentVaultIdProvider.overrideWithValue('v1'),
        transactionListProvider
            .overrideWith((ref) => _FixedTxns(TransactionData(t))),
        categoryListProvider.overrideWith((ref) => Stream.value(_cats)),
        recurringListProvider.overrideWith((ref) => Stream.value(const [])),
        liabilityListProvider.overrideWith((ref) => Stream.value(const [])),
        budgetListProvider.overrideWith((ref) => Stream.value([
              Budget(
                  id: 'b',
                  vaultId: 'v1',
                  categoryId: 'food',
                  amountLimit: Decimal.fromInt(5000)),
            ])),
      ];

  testWidgets('the sheet shows defaults, flags unlimited wants and saves a label',
      (tester) async {
    final repo = _Cats();
    await tester.pumpWidget(ProviderScope(
      overrides: [...base(txns), categoryRepositoryProvider.overrideWithValue(repo)],
      child: const MaterialApp(home: Scaffold(body: CategoryKindSheet())),
    ));
    await tester.pumpAndSettle();

    // Salary only ever earns, so it is not offered.
    expect(find.text('Salary'), findsNothing);
    // Gym is a want with no limit; Food has one.
    expect(find.text('No limit yet'), findsOneWidget);

    SegmentedButton<CategoryKind> seg(String id) => tester
        .widget<SegmentedButton<CategoryKind>>(find.byKey(ValueKey('kind-$id')));
    expect(seg('food').selected, {CategoryKind.want});
    expect(seg('rent').selected, {CategoryKind.need});

    await tester.tap(find.descendant(
        of: find.byKey(const ValueKey('kind-food')), matching: find.text('Need')));
    await tester.pumpAndSettle();
    expect(repo.saved.single.id, 'food');
    expect(repo.saved.single.kind, 'need');
    expect(repo.saved.single.name, 'Food');
  });

  test('wants spend counts default and stored wants only', () async {
    final c = ProviderContainer(overrides: base(txns));
    addTearDown(c.dispose);
    await c.read(categoryListProvider.future);
    expect(c.read(wantsSpendProvider), Decimal.fromInt(2000));
  });

  test('spending past income reads as drawing and makes a savings fact',
      () async {
    final c = ProviderContainer(overrides: base([
      ...txns,
      _t('big', 'food', 25000, TxnType.expense, today),
    ]));
    addTearDown(c.dispose);
    await c.read(recurringListProvider.future);
    final g = c.read(savingsDrawdownProvider);
    expect(g.status, DrawdownStatus.drawing);
    expect(g.drawnSoFar, Decimal.fromInt(6000));
    final fact = savingsFactFor(g, '2026-11')!;
    expect(fact.status, 'drawing');
    expect(fact.amountText, '6000');
    expect(fact.fromEmergencyFund, isFalse);
  });

  test('on track makes no savings fact', () {
    final g = SavingsGuard.drawdown(const [], const []);
    expect(g.status, DrawdownStatus.ok);
    expect(savingsFactFor(g, '2026-11'), isNull);
  });
}
