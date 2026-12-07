import 'package:decimal/decimal.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:khazana/core/di/data_providers.dart';
import 'package:khazana/core/services/notification_sync_service.dart';
import 'package:khazana/data/database/app_database.dart';
import 'package:khazana/features/budget/providers/budget_providers.dart';
import 'package:khazana/features/liabilities/providers/liability_providers.dart';
import 'package:khazana/features/liabilities/screens/liabilities_screen.dart';
import 'package:khazana/features/transactions/providers/recurring_providers.dart';
import 'package:khazana/features/transactions/providers/transaction_providers.dart';
import 'package:khazana_domain/entities/liability.dart';
import 'package:khazana_domain/repositories/liability_repository.dart';

/// Pay-later loans and due dates on the Flutter liabilities screen: rows say
/// when the next payment is due, and a new loan shows its cost before saving.
class _NoReconcile extends NotificationSyncService {
  _NoReconcile(super.ref);
  @override
  void scheduleReconcile({Duration delay = const Duration(seconds: 2)}) {}
}

class _FixedTxns extends StateNotifier<TransactionState>
    implements TransactionNotifier {
  _FixedTxns(super.state);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Liabilities implements ILiabilityRepository {
  final saved = <Liability>[];
  @override
  Future<void> save(Liability l) async => saved.add(l);
  @override
  Stream<List<Liability>> watch(String vaultId) => const Stream.empty();
  @override
  Future<List<Liability>> getAll(String vaultId) async => const [];
  @override
  Future<void> delete(String id) async {}
}

Liability _l(String id, String name, LiabilityKind kind,
        {required String owed,
        String? emi,
        int? dueDay,
        int? left,
        String? lender}) =>
    Liability(
      id: id,
      vaultId: 'v1',
      name: name,
      kind: kind,
      principal: Decimal.parse(owed),
      aprPct: Decimal.zero,
      emiAmount: emi == null ? null : Decimal.parse(emi),
      dueDay: dueDay,
      instalmentsLeft: left,
      lender: lender,
    );

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<_Liabilities> pump(WidgetTester tester, List<Liability> debts) async {
    final repo = _Liabilities();
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWith((ref) async => db),
        currentVaultIdProvider.overrideWithValue('v1'),
        notificationSyncProvider.overrideWith((ref) => _NoReconcile(ref)),
        transactionListProvider
            .overrideWith((ref) => _FixedTxns(TransactionData(const []))),
        recurringListProvider.overrideWith((ref) => Stream.value(const [])),
        liabilityRepositoryProvider.overrideWithValue(repo),
        liabilityListProvider.overrideWith((ref) => Stream.value(debts)),
      ],
      child: const MaterialApp(home: LiabilitiesScreen()),
    ));
    await tester.pumpAndSettle();
    return repo;
  }

  Finder field(String label) => find.widgetWithText(TextField, label);

  testWidgets('rows show the next payment; pay-later is totalled',
      (tester) async {
    await pump(tester, [
      _l('s', 'Phone', LiabilityKind.bnpl,
          owed: '2333', emi: '1167', dueDay: 28, left: 2, lender: 'Snapmint'),
      _l('c', 'Axis card', LiabilityKind.creditCard, owed: '8000', dueDay: 28),
    ]);
    expect(find.text('Phone · Snapmint'), findsOneWidget);
    expect(find.text('Pay later'), findsOneWidget);
    final next = tester.widget<Text>(find.byKey(const ValueKey('next-s'))).data!;
    expect(next, startsWith('Next: '));
    expect(next, endsWith(' · 2 left'));
    final card = tester.widget<Text>(find.byKey(const ValueKey('next-c'))).data!;
    expect(card, startsWith('Pay '));
    expect(card, contains(' in full by '));
    expect(find.byKey(const ValueKey('pay-later-open')), findsOneWidget);
  });

  testWidgets('a new pay-later loan shows its cost and saves its due day',
      (tester) async {
    final repo = await pump(tester, [
      _l('a', 'Axio', LiabilityKind.bnpl, owed: '1970', emi: '985', left: 2),
    ]);
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    await tester.enterText(field('Name'), 'Earbuds');
    await tester.tap(find.text('Pay later').last);
    await tester.pumpAndSettle();
    await tester.enterText(field('Outstanding (₹)'), '3499');
    await tester.enterText(field('Instalments left'), '3');
    await tester.enterText(field('Due day'), '5');
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('loan-impact')), findsOneWidget);
    expect(find.textContaining('a month for 3 months · no extra cost'),
        findsOneWidget);
    expect(find.textContaining('EMIs a month: '), findsOneWidget);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final s = repo.saved.single;
    expect(s.name, 'Earbuds');
    expect(s.kind, LiabilityKind.bnpl);
    expect(s.aprPct, Decimal.zero);
    expect([s.instalmentsLeft, s.dueDay], [3, 5]);
    expect(s.id, isNot('draft'));
  });

  test('EMIs still due this month leave card bills out', () async {
    final now = DateTime.now();
    final c = ProviderContainer(overrides: [
      currentVaultIdProvider.overrideWithValue('v1'),
      liabilityListProvider.overrideWith((ref) => Stream.value([
            _l('s', 'Snap', LiabilityKind.bnpl,
                owed: '2333', emi: '1167', dueDay: 31, left: 2),
            _l('c', 'Card', LiabilityKind.creditCard, owed: '8000', dueDay: 31),
          ])),
    ]);
    addTearDown(c.dispose);
    await c.read(liabilityListProvider.future);
    // Due on the month's last day at noon: still to come unless that is now.
    final lastNoon = DateTime(now.year, now.month + 1, 0, 12);
    expect(c.read(emisDueThisMonthProvider),
        now.isBefore(lastNoon) ? Decimal.fromInt(1167) : Decimal.zero);
  });
}
