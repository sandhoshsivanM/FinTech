import '../../../core/help/info_hint.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/semantic_colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/money_format.dart';
import 'package:khazana_domain/entities/liability.dart';
import 'package:khazana_domain/entities/transaction.dart';
import 'package:khazana_domain/services/debt_calculator.dart';
import 'package:khazana_domain/services/liability_dues.dart';
import 'package:khazana_domain/services/savings_guard.dart';
import 'package:uuid/uuid.dart';
import '../../../core/di/data_providers.dart';
import '../../transactions/providers/recurring_providers.dart';
import '../../transactions/providers/transaction_providers.dart';
import '../../../presentation/data_gate.dart';
import '../../../presentation/glass_card.dart';
import '../../../presentation/stat_tile.dart';
import '../../../presentation/zentra_kit.dart';
import '../providers/liability_providers.dart';

const _uuid = Uuid();

const _kindLabel = {
  LiabilityKind.creditCard: 'Credit card',
  LiabilityKind.loan: 'Loan',
  LiabilityKind.bnpl: 'Pay later',
};

String _dmy(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

/// "Next: ₹1,167 on 05/01/2027 · 2 left", or "Pay ₹8,000 in full by …".
String? nextDueText(Liability l, DateTime now) {
  final due =
      LiabilityDues.dues([l], now, now.add(const Duration(days: 62)));
  if (due.isEmpty) return null;
  final d = due.first;
  if (l.kind == LiabilityKind.creditCard) {
    return 'Pay ${Money.format(d.amount)} in full by ${_dmy(d.dueAt)}';
  }
  final left = l.instalmentsLeft;
  return 'Next: ${Money.format(d.amount)} on ${_dmy(d.dueAt)}'
      '${left != null ? ' · $left left' : ''}';
}

class LiabilitiesScreen extends StatelessWidget {
  const LiabilitiesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(body: const DataGate(child: _Body()));
  }
}

class _Body extends ConsumerWidget {
  const _Body();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liabilities =
        ref.watch(liabilityListProvider).valueOrNull ?? const [];
    final totalDebt = liabilities.fold(Decimal.zero, (s, l) => s + l.principal);
    final emis = liabilities
        .where((l) => l.isInstalment)
        .fold(Decimal.zero, (s, l) => s + LiabilityDues.monthlyPayment(l));
    final payLater = liabilities
        .where((l) => l.kind == LiabilityKind.bnpl && l.principal > Decimal.zero)
        .toList();
    final now = DateTime.now();

    final text = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              KpiGrid(
                children: [
                  StatTile(
                    label: 'Total outstanding',
                    term: 'liabilities',
                    value: Money.format(totalDebt),
                    valueColor: totalDebt > Decimal.zero
                        ? context.colors.expense
                        : null,
                    footer:
                        '${liabilities.length} ${liabilities.length == 1 ? 'debt' : 'debts'}',
                  ),
                  StatTile(
                    label: 'Monthly EMIs',
                    value: Money.format(emis),
                    footer: 'Loan and pay-later',
                  ),
                  if (payLater.isNotEmpty)
                    StatTile(
                      key: const ValueKey('pay-later-open'),
                      label: 'Pay-later open',
                      term: 'liabilities.bnpl',
                      value: Money.format(payLater.fold(
                          Decimal.zero, (s, l) => s + l.principal)),
                      footer: '${payLater.length} open',
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              if (liabilities.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(AppSpacing.xl),
                  child: Center(child: Text('No liabilities tracked.')),
                ),
              for (final l in liabilities)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: InkWell(
                    onTap: () => _add(context, ref, existing: l),
                    borderRadius: BorderRadius.circular(AppRadii.card),
                    child: GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              TypeChip(_kindLabel[l.kind] ?? 'Loan'),
                              const Spacer(),
                              IconAction(
                                icon: Icons.delete_outline,
                                tooltip: 'Delete',
                                onPressed: () => ref
                                    .read(liabilityActionsProvider)
                                    .delete(l.id),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            l.lender != null && l.lender != l.name
                                ? '${l.name} · ${l.lender}'
                                : l.name,
                            style: text.titleLarge,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            'Outstanding',
                            style: text.bodySmall?.copyWith(color: muted),
                          ),
                          Text(
                            Money.format(l.principal),
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w300,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Builder(builder: (_) {
                            final emi = l.isInstalment
                                ? LiabilityDues.monthlyPayment(l)
                                : Decimal.zero;
                            return Text(
                              '${l.aprPct}% APR'
                              '${emi > Decimal.zero ? ' · EMI ${Money.format(emi)}' : ''}',
                              style: text.bodySmall?.copyWith(color: muted),
                            );
                          }),
                          if (nextDueText(l, now) case final next?)
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                next,
                                key: ValueKey('next-${l.id}'),
                                style: text.bodySmall,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: liabilities.isEmpty
                      ? null
                      : () => _simulate(context, ref, liabilities),
                  icon: const Icon(Icons.calculate_outlined),
                  label: const Text('Payoff plan'),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _add(context, ref),
                  icon: const Icon(Icons.add),
                  label: const Text('Add'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _add(
    BuildContext context,
    WidgetRef ref, {
    Liability? existing,
  }) async {
    // Passing [existing] opens the same form prefilled; saving keeps its id.
    TextEditingController c(Object? v) =>
        TextEditingController(text: v?.toString() ?? '');
    final name = c(existing?.name);
    final principal = c(existing?.principal);
    final apr = c(existing?.aprPct);
    final term = c(existing?.termMonths);
    final limit = c(existing?.creditLimit);
    final lender = c(existing?.lender);
    final emi = c(existing?.emiAmount);
    final left = c(existing?.instalmentsLeft);
    final dueDay = c(existing?.dueDay);
    final statementDay = c(existing?.statementDay);
    var kind = existing?.kind ?? LiabilityKind.creditCard;

    int? day(TextEditingController t) {
      final n = int.tryParse(t.text.trim());
      return n != null && n >= 1 && n <= 31 ? n : null;
    }

    /// The form as a Liability, or null while it is not a valid one. Shared
    /// by Save and the cost panel. An empty APR is 0 (most pay-later loans).
    Liability? draft() {
      final p = Decimal.tryParse(principal.text.trim());
      final a = apr.text.trim().isEmpty
          ? Decimal.zero
          : Decimal.tryParse(apr.text.trim());
      if (p == null || p <= Decimal.zero || a == null || name.text.trim().isEmpty) {
        return null;
      }
      final instalment = kind != LiabilityKind.creditCard;
      final l = instalment ? int.tryParse(left.text.trim()) : null;
      final e = instalment ? Decimal.tryParse(emi.text.trim()) : null;
      return Liability(
        id: existing?.id ?? 'draft',
        vaultId: existing?.vaultId ?? ref.read(currentVaultIdProvider),
        name: name.text.trim(),
        kind: kind,
        principal: p,
        aprPct: a,
        // Only loans have a term; a card switched from loan drops it.
        termMonths:
            kind == LiabilityKind.loan ? int.tryParse(term.text.trim()) : null,
        creditLimit: kind == LiabilityKind.creditCard
            ? Decimal.tryParse(limit.text.trim())
            : null,
        lender: instalment && lender.text.trim().isNotEmpty
            ? lender.text.trim()
            : null,
        emiAmount: e != null && e > Decimal.zero ? e : null,
        dueDay: day(dueDay),
        instalmentsLeft: l != null && l >= 0 ? l : null,
        statementDay: kind == LiabilityKind.creditCard ? day(statementDay) : null,
      );
    }

    Widget num(TextEditingController t, String label,
            {String? hint, String? prefix, VoidCallback? onChanged}) =>
        TextField(
          controller: t,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
              labelText: label, helperText: hint, prefixText: prefix),
          onChanged: onChanged == null ? null : (_) => onChanged(),
        );

    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          void redraw() => setState(() {});
          final d = draft();
          return AlertDialog(
            title: InfoHint.titled(
              Text(existing == null ? 'Add liability' : 'Edit liability'),
              'liabilities.form',
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: name,
                    decoration: const InputDecoration(labelText: 'Name'),
                    onChanged: (_) => redraw(),
                  ),
                  SegmentedButton<LiabilityKind>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(
                        value: LiabilityKind.creditCard,
                        label: Text('Card'),
                      ),
                      ButtonSegment(
                        value: LiabilityKind.loan,
                        label: Text('Loan'),
                      ),
                      ButtonSegment(
                        value: LiabilityKind.bnpl,
                        label: Text('Pay later'),
                      ),
                    ],
                    selected: {kind},
                    onSelectionChanged: (s) => setState(() => kind = s.first),
                  ),
                  num(principal, 'Outstanding (₹)', prefix: '₹ ', onChanged: redraw),
                  num(apr, 'APR %',
                      hint: kind == LiabilityKind.bnpl
                          ? 'Leave blank if interest-free'
                          : null,
                      onChanged: redraw),
                  if (kind == LiabilityKind.loan)
                    num(term, 'Term (months)', onChanged: redraw),
                  if (kind != LiabilityKind.creditCard) ...[
                    TextField(
                      controller: lender,
                      decoration: const InputDecoration(labelText: 'Lender'),
                      onChanged: (_) => redraw(),
                    ),
                    num(emi, 'EMI (₹)',
                        hint: 'Worked out if blank', prefix: '₹ ', onChanged: redraw),
                    num(left, 'Instalments left',
                        hint: 'Counting the next one', onChanged: redraw),
                  ],
                  if (kind == LiabilityKind.creditCard) ...[
                    num(limit, 'Credit limit (₹)', prefix: '₹ '),
                    num(statementDay, 'Statement day'),
                  ],
                  num(dueDay, 'Due day',
                      hint: kind == LiabilityKind.creditCard
                          ? 'Pay in full by, 1–31'
                          : 'Day of the month, 1–31',
                      onChanged: redraw),
                  if (d != null && d.isInstalment)
                    _LoanImpactPanel(draft: d),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  final l = draft();
                  if (l == null) return;
                  final actions = ref.read(liabilityActionsProvider);
                  if (existing != null) {
                    actions.update(l);
                  } else {
                    actions.update(Liability(
                      id: _uuid.v4(),
                      vaultId: l.vaultId,
                      name: l.name,
                      kind: l.kind,
                      principal: l.principal,
                      aprPct: l.aprPct,
                      termMonths: l.termMonths,
                      creditLimit: l.creditLimit,
                      lender: l.lender,
                      emiAmount: l.emiAmount,
                      dueDay: l.dueDay,
                      instalmentsLeft: l.instalmentsLeft,
                      statementDay: l.statementDay,
                    ));
                  }
                  Navigator.pop(context);
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _simulate(
    BuildContext context,
    WidgetRef ref,
    List<Liability> liabilities,
  ) async {
    final budget = TextEditingController();
    var strategy = PayoffStrategy.avalanche;

    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          PayoffResult? result;
          final amt = Decimal.tryParse(budget.text.trim());
          if (amt != null && amt > Decimal.zero) {
            result = ref
                .read(liabilityActionsProvider)
                .simulate(liabilities, amt, strategy);
          }
          return AlertDialog(
            title: InfoHint.titled(
              const Text('Debt payoff plan'),
              'liabilities.payoffSimulator',
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: budget,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Monthly payment (₹)',
                    prefixText: '₹ ',
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: AppSpacing.sm),
                SegmentedButton<PayoffStrategy>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(
                      value: PayoffStrategy.avalanche,
                      label: Text('Avalanche'),
                    ),
                    ButtonSegment(
                      value: PayoffStrategy.snowball,
                      label: Text('Snowball'),
                    ),
                  ],
                  selected: {strategy},
                  onSelectionChanged: (s) => setState(() => strategy = s.first),
                ),
                const SizedBox(height: AppSpacing.md),
                if (result != null)
                  result.feasible
                      ? Text(
                          'Debt-free in ${result.monthsToDebtFree} months.\n'
                          'Total interest: ${Money.format(result.totalInterest)}',
                          textAlign: TextAlign.center,
                        )
                      : Text(
                          'That payment is too low to cover interest. Increase it.',
                          style: TextStyle(color: context.colors.expense),
                        ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// "What this costs you": the monthly and extra cost of a loan, the EMI total
/// before and after, and a warning when it would push this month into
/// savings. Mirrors the web panel on the Liabilities page.
class _LoanImpactPanel extends ConsumerWidget {
  const _LoanImpactPanel({required this.draft});
  final Liability draft;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(liabilityListProvider).valueOrNull ?? const [];
    final state = ref.watch(transactionListProvider);
    final txns = state is TransactionData ? state.transactions : const <Txn>[];
    final rules = ref.watch(recurringListProvider).valueOrNull ?? const [];
    final impact = LiabilityDues.newLoanImpact(all, draft);
    if (impact.monthly <= Decimal.zero) return const SizedBox.shrink();

    final others = all.where((l) => l.id != draft.id).toList();
    final before = SavingsGuard.drawdown(txns, rules, liabilities: others);
    final after =
        SavingsGuard.drawdown(txns, rules, liabilities: [...others, draft]);
    final tips = before.status == DrawdownStatus.ok &&
        after.status != DrawdownStatus.ok;
    final covered = LiabilityDues.coveredByRecurring(draft, rules);

    final text = Theme.of(context).textTheme;
    final months = impact.months;
    final extra = impact.extraCost;
    return Container(
      key: const ValueKey('loan-impact'),
      margin: const EdgeInsets.only(top: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InfoHint.titled(
            Text('What this costs you', style: text.titleSmall),
            'liabilities.impact',
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${Money.format(impact.monthly)} a month'
            '${months != null && months > 0 ? ' for $months month${months == 1 ? '' : 's'}' : ''}'
            '${extra == null ? '' : extra > Decimal.zero ? ' · costs ${Money.format(extra)} more than the price' : ' · no extra cost'}',
          ),
          Text(
            'EMIs a month: ${Money.format(impact.emisAfter)}, up from ${Money.format(impact.emisBefore)}',
            style: text.bodySmall,
          ),
          if (tips)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Text(
                'This would push this month into your savings.',
                key: const ValueKey('loan-impact-warning'),
                style: TextStyle(
                    color: context.colors.warn, fontWeight: FontWeight.w600),
              ),
            ),
          if (covered)
            Text(
              'A recurring rule already covers this, so it is not counted twice.',
              style: text.bodySmall,
            ),
        ],
      ),
    );
  }
}
