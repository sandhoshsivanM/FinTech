import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/di/data_providers.dart';
import '../../../core/services/notification_providers.dart';
import 'package:khazana_domain/entities/budget.dart';
import 'package:khazana_domain/entities/transaction.dart';
import 'package:khazana_domain/services/budget_calculator.dart';
import 'package:khazana_domain/services/notification_scheduler.dart';
import 'package:khazana_domain/services/liability_dues.dart';
import 'package:khazana_domain/services/savings_guard.dart';
import '../../liabilities/providers/liability_providers.dart';
import '../../transactions/providers/category_providers.dart';
import '../../transactions/providers/recurring_providers.dart';
import '../../transactions/providers/transaction_providers.dart';

const _uuid = Uuid();

/// This month: is spending running past income? See `SavingsGuard.drawdown`.
///
/// No emergency-fund flag here yet: Flutter goals do not link an account, so
/// there is no account to watch. The web client has one.
final savingsDrawdownProvider = Provider<SavingsDrawdown>((ref) {
  final state = ref.watch(transactionListProvider);
  final txns = state is TransactionData ? state.transactions : const <Txn>[];
  final rules = ref.watch(recurringListProvider).valueOrNull ?? const [];
  final debts = ref.watch(liabilityListProvider).valueOrNull ?? const [];
  return SavingsGuard.drawdown(txns, rules, liabilities: debts);
});

/// Loan and pay-later EMIs still to pay before month end. Card bills are not
/// spending, so they are left out.
final emisDueThisMonthProvider = Provider<Decimal>((ref) {
  final debts = ref.watch(liabilityListProvider).valueOrNull ?? const [];
  final now = DateTime.now();
  final end = DateTime(now.year, now.month + 1)
      .subtract(const Duration(milliseconds: 1));
  return LiabilityDues.dues(
          debts.where((l) => l.isInstalment).toList(),
          now.add(const Duration(milliseconds: 1)),
          end)
      .fold(Decimal.zero, (s, d) => s + d.amount);
});

/// This month's spending on categories labelled (or defaulting to) want.
final wantsSpendProvider = Provider<Decimal>((ref) {
  final state = ref.watch(transactionListProvider);
  final txns = state is TransactionData ? state.transactions : const <Txn>[];
  final cats = ref.watch(categoryListProvider).valueOrNull ?? const [];
  final wants = {
    for (final c in cats)
      if (categoryKind(c.name, stored: c.kind) == CategoryKind.want) c.id,
  };
  final now = DateTime.now();
  final start = DateTime(now.year, now.month);
  var sum = Decimal.zero;
  for (final t in txns) {
    if (t.type != TxnType.expense || t.date.isBefore(start) || t.date.isAfter(now)) continue;
    if (wants.contains(t.categoryId)) sum += t.amount;
  }
  return sum;
});

/// The savings warning for the notification planner, or null when on track.
SavingsFact? savingsFactFor(SavingsDrawdown g, String period) {
  if (g.status == DrawdownStatus.ok) return null;
  final shown = g.status == DrawdownStatus.atRisk
      ? g.projected
      : g.fromEmergencyFund > Decimal.zero
          ? g.fromEmergencyFund
          : g.drawnSoFar;
  return SavingsFact(
    status: g.status.key,
    fromEmergencyFund: g.fromEmergencyFund > Decimal.zero,
    period: period,
    amountText: shown.round().toBigInt().toString(),
  );
}

final budgetCalculatorProvider =
    Provider<BudgetCalculator>((ref) => const BudgetCalculator());

/// Streams the vault's budgets.
final budgetListProvider = StreamProvider<List<Budget>>((ref) {
  final repo = ref.watch(budgetRepositoryProvider);
  return repo.watch(ref.watch(currentVaultIdProvider));
});

/// Budgets evaluated against the current month's spend (PRD §7C: computed on
/// read, never stored).
final budgetProgressProvider = Provider<List<BudgetProgress>>(
  (ref) => ref.watch(budgetProgressForMonthProvider(_monthOf(DateTime.now()))),
);

/// Budgets evaluated against any month's spend, keyed by the month's 1st.
///
/// The Calendar shows whichever month you step to; its budget panel read
/// [budgetProgressProvider] and so kept showing this month's figures under a
/// grid for March.
final budgetProgressForMonthProvider =
    Provider.family<List<BudgetProgress>, DateTime>((ref, month) {
  final budgets = ref.watch(budgetListProvider).valueOrNull ?? const [];
  final txnState = ref.watch(transactionListProvider);
  final calc = ref.watch(budgetCalculatorProvider);
  final List<Txn> txns =
      txnState is TransactionData ? txnState.transactions : const <Txn>[];
  final (first, last) = calc.monthRange(month);
  return [
    for (final b in budgets)
      calc.evaluate(b, calc.spent(txns, b.categoryId, first, last)),
  ];
});

DateTime _monthOf(DateTime d) => DateTime(d.year, d.month);

/// Budget CRUD + 50/30/20 quick-start (PRD §7A).
final budgetActionsProvider = Provider<BudgetActions>((ref) => BudgetActions(ref));

class BudgetActions {
  BudgetActions(this._ref);
  final Ref _ref;

  Future<void> add({
    required String categoryId,
    required Decimal limit,
    bool rollover = false,
    int alertThresholdPct = 90,
  }) async {
    final repo = _ref.read(budgetRepositoryProvider);
    await repo.save(Budget(
      id: _uuid.v4(),
      vaultId: _ref.read(currentVaultIdProvider),
      categoryId: categoryId,
      amountLimit: limit,
      rolloverEnabled: rollover,
      alertThresholdPct: alertThresholdPct,
    ));
  }

  /// Saves [updated] over the budget with the same id (the repository's save
  /// is an upsert), so progress and alert history stay attached to it.
  Future<void> update(Budget updated) =>
      _ref.read(budgetRepositoryProvider).save(updated);

  Future<void> delete(String id) =>
      _ref.read(budgetRepositoryProvider).delete(id);

  /// Re-evaluates budgets after a change and fires an overspend notification
  /// for any category at/over its alert threshold (PRD §7A).
  ///
  /// This used to notify unconditionally, once per budget, on every saved
  /// transaction — so five grocery runs in an over-budget month produced five
  /// identical alerts. It now goes through [planNotifications], which owns the
  /// dedupe key and the cooldown, and which is the same code the web client
  /// runs.
  ///
  /// Budgets are the one trigger where being serverless is *better*: spend only
  /// changes when the user records a transaction on this device, so the device
  /// knows first. A server could not tell them without being sent the ledger.
  Future<void> checkAndNotify() async {
    final prefs = _ref.read(notifyPrefsProvider);
    if (!prefs.allows(NotifyCategory.budget) &&
        !prefs.allows(NotifyCategory.savings)) {
      return;
    }

    final calc = _ref.read(budgetCalculatorProvider);
    final categories = _ref.read(categoryListProvider).valueOrNull ?? const [];
    final byId = {for (final c in categories) c.id: c};
    final now = DateTime.now();
    final period =
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}';

    final plan = planNotifications(NotificationPlanInput(
      now: now.millisecondsSinceEpoch,
      tzOffsetMinutes: now.timeZoneOffset.inMinutes,
      routes: notifyRoutes,
      prefs: prefs,
      deliveries: _ref.read(deliveryLogProvider),
      budgets: [
        for (final p in _ref.read(budgetProgressProvider))
          BudgetFact(
            categoryId: p.budget.categoryId,
            categoryName: byId[p.budget.categoryId]?.name ?? 'Category',
            thresholdPct: p.budget.alertThresholdPct,
            spentPct: calc.spentPct(p.budget, p.spent),
            period: period,
          ),
      ],
      savings: savingsFactFor(_ref.read(savingsDrawdownProvider), period),
    ));

    final service = _ref.read(notificationServiceProvider);
    for (final n in plan.immediate) {
      await service.showFrom(n);
    }
    _ref
        .read(deliveryLogProvider.notifier)
        .record(plan.immediate, now.millisecondsSinceEpoch);
  }
}
