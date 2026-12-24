import 'package:decimal/decimal.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khazana/core/di/data_providers.dart';
import 'package:khazana/data/database/app_database.dart';
import 'package:khazana/features/accounts/providers/account_providers.dart';
import 'package:khazana/features/transactions/providers/category_providers.dart';
import 'package:khazana/features/transactions/providers/recurring_providers.dart';
import 'package:khazana/features/transactions/providers/recurring_spend_providers.dart';
import 'package:khazana/features/transactions/screens/recurring_screen.dart';
import 'package:khazana_domain/entities/category.dart';
import 'package:khazana_domain/entities/recurring_rule.dart';
import 'package:khazana_domain/entities/transaction.dart';
import 'package:khazana_domain/services/recurring_spend.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// "Found in your spending" on the Recurring screen: a repeating payment that
/// is not scheduled is offered, can be added in one tap, or dismissed.
class _FakeActions extends RecurringActions {
  _FakeActions(super.ref);
  final added = <Map<String, Object?>>[];

  @override
  Future<void> add({
    required Decimal amount,
    required TxnType type,
    required String categoryId,
    required Frequency frequency,
    required DateTime firstRun,
    String? merchant,
    String? accountId,
  }) async {
    added.add({
      'amount': amount,
      'type': type,
      'categoryId': categoryId,
      'frequency': frequency,
      'firstRun': firstRun,
      'merchant': merchant,
      'accountId': accountId,
    });
  }
}

void main() {
  late AppDatabase db;
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    SharedPreferences.setMockInitialValues({});
  });
  tearDown(() => db.close());

  final netflix = RecurringSpend(
    payerKey: 'netflix',
    merchant: 'Netflix',
    frequency: SpendFrequency.monthly,
    typicalAmount: Decimal.parse('649'),
    yearlyCost: Decimal.parse('7788'),
    categoryId: 'c1',
    accountId: 'a1',
    lastDate: DateTime(2026, 12, 12, 12),
    nextDate: DateTime(2027, 1, 12, 12),
    txnIds: const {'n1', 'n2', 'n3'},
  );

  Widget harness(_FakeActions Function(Ref) actions) => ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWith((ref) async => db),
          currentVaultIdProvider.overrideWithValue('v1'),
          recurringListProvider.overrideWith((ref) => Stream.value(const [])),
          categoryListProvider.overrideWith(
            (ref) => Stream.value(const [
              Category(id: 'c1', vaultId: 'v1', name: 'Entertainment'),
            ]),
          ),
          accountListProvider.overrideWith((ref) => Stream.value(const [])),
          recurringActionsProvider.overrideWith(actions),
          recurringSpendProvider.overrideWith((ref) => [
                for (final s in [netflix])
                  if (!ref.watch(notRecurringProvider).contains(s.payerKey)) s,
              ]),
        ],
        child: const MaterialApp(home: RecurringScreen()),
      );

  testWidgets('a find shows even before any rule exists, with its yearly cost',
      (tester) async {
    await tester.pumpWidget(harness(_FakeActions.new));
    await tester.pumpAndSettle();
    expect(find.text('Found in your spending'), findsOneWidget);
    expect(find.text('Netflix'), findsOneWidget);
    expect(find.textContaining('a year'), findsOneWidget);
    expect(find.text('No recurring rules yet'), findsNothing);
  });

  testWidgets('Add to recurring schedules it from the entries', (tester) async {
    late _FakeActions fake;
    await tester.pumpWidget(harness((ref) => fake = _FakeActions(ref)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('found-add-netflix')));
    await tester.pumpAndSettle();
    expect(fake.added.single, {
      'amount': Decimal.parse('649'),
      'type': TxnType.expense,
      'categoryId': 'c1',
      'frequency': Frequency.monthly,
      'firstRun': DateTime(2027, 1, 12, 12),
      'merchant': 'Netflix',
      'accountId': 'a1',
    });
  });

  testWidgets('Not regular hides it and saves the choice', (tester) async {
    await tester.pumpWidget(harness(_FakeActions.new));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('found-dismiss-netflix')));
    await tester.pumpAndSettle();
    expect(find.text('Found in your spending'), findsNothing);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList(kNotRecurringKey), ['netflix']);
  });
}
