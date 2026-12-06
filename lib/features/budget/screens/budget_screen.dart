import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:khazana/core/theme/app_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/help/info_hint.dart';
import '../../../core/theme/app_tokens.dart';
import 'package:khazana_domain/entities/budget.dart';
import 'package:khazana_domain/entities/category.dart';
import 'package:khazana_domain/entities/transaction.dart';
import 'package:khazana_domain/services/savings_guard.dart';
import '../../../core/di/data_providers.dart';
import '../../transactions/providers/transaction_providers.dart';
import '../../../presentation/data_gate.dart';
import '../../transactions/providers/category_providers.dart';
import '../providers/budget_providers.dart';
import '../widgets/budget_tile.dart';

class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: const DataGate(child: _BudgetBody()));
  }
}

class _BudgetBody extends ConsumerWidget {
  const _BudgetBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(budgetProgressProvider);
    final categories = ref.watch(categoryListProvider).valueOrNull ?? const [];
    final byId = {for (final c in categories) c.id: c};

    return Column(
      children: [
        Expanded(
          child: progress.isEmpty
              ? const _EmptyBudgets()
              : ListView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: InfoHint.titled(
                        Text(
                          'Envelopes',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        'budget.envelopes',
                      ),
                    ),
                    for (final p in progress)
                      BudgetTile(
                        progress: p,
                        categoryName:
                            byId[p.budget.categoryId]?.name ?? 'Category',
                        onTap: () => _showAdd(
                          context,
                          ref,
                          categories,
                          existing: p.budget,
                        ),
                        onDelete: () =>
                            ref.read(budgetActionsProvider).delete(p.budget.id),
                      ),
                  ],
                ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 0),
          child: SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              key: const ValueKey('budget-wants'),
              onPressed: categories.isEmpty
                  ? null
                  : () => showModalBottomSheet<void>(
                        context: context,
                        isScrollControlled: true,
                        showDragHandle: true,
                        builder: (_) => const CategoryKindSheet(),
                      ),
              icon: const Icon(Icons.tune),
              label: const Text('What counts as a want'),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _show503020(context, ref),
                  icon: const Icon(Icons.auto_awesome),
                  label: const Text('50/30/20'),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: FilledButton.icon(
                  onPressed: categories.isEmpty
                      ? null
                      : () => _showAdd(context, ref, categories),
                  icon: const Icon(Icons.add),
                  label: const Text('Add budget'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _showAdd(
    BuildContext context,
    WidgetRef ref,
    List<Category> categories, {
    Budget? existing,
  }) async {
    // Passing [existing] opens the same form prefilled; saving keeps its id.
    final editing = existing != null;
    final amount = TextEditingController(
      text: existing?.amountLimit.toString() ?? '',
    );
    String? categoryId = existing?.categoryId ?? categories.first.id;
    var rollover = existing?.rolloverEnabled ?? false;
    int threshold = existing?.alertThresholdPct ?? 90;

    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: InfoHint.titled(
            Text(editing ? 'Edit monthly budget' : 'New monthly budget'),
            'budget.newBudget',
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                dropdownColor: AppTheme.menuSurface(context),
                initialValue: categoryId,
                decoration: const InputDecoration(labelText: 'Category'),
                items: [
                  for (final c in categories)
                    DropdownMenuItem(value: c.id, child: Text(c.name)),
                ],
                // A budget belongs to its category; changing it is a new budget.
                onChanged: editing
                    ? null
                    : (v) => setState(() => categoryId = v),
              ),
              TextField(
                controller: amount,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Monthly limit (₹)',
                  prefixText: '₹ ',
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Roll over unused'),
                value: rollover,
                onChanged: (v) => setState(() => rollover = v),
              ),
              DropdownButtonFormField<int>(
                dropdownColor: AppTheme.menuSurface(context),
                initialValue: threshold,
                decoration: const InputDecoration(labelText: 'Alert at'),
                items: const [
                  DropdownMenuItem(value: 70, child: Text('70%')),
                  DropdownMenuItem(value: 80, child: Text('80%')),
                  DropdownMenuItem(value: 90, child: Text('90%')),
                  DropdownMenuItem(value: 100, child: Text('100%')),
                ],
                onChanged: (v) => setState(() => threshold = v ?? 90),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final limit = Decimal.tryParse(amount.text.trim());
                if (limit == null ||
                    limit <= Decimal.zero ||
                    categoryId == null) {
                  return;
                }
                final actions = ref.read(budgetActionsProvider);
                if (existing != null) {
                  actions.update(
                    Budget(
                      id: existing.id,
                      vaultId: existing.vaultId,
                      categoryId: existing.categoryId,
                      amountLimit: limit,
                      periodType: existing.periodType,
                      rolloverEnabled: rollover,
                      alertThresholdPct: threshold,
                    ),
                  );
                } else {
                  actions.add(
                    categoryId: categoryId!,
                    limit: limit,
                    rollover: rollover,
                    alertThresholdPct: threshold,
                  );
                }
                Navigator.pop(context);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _show503020(BuildContext context, WidgetRef ref) async {
    final income = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: InfoHint.titled(
          const Text('50/30/20 quick start'),
          'budget.guidance',
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Splits your monthly income into Needs 50%, Wants 30%, Savings 20%.',
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: income,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Monthly income (₹)',
                prefixText: '₹ ',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final amt = Decimal.tryParse(income.text.trim());
              if (amt == null || amt <= Decimal.zero) return;
              final calc = ref.read(budgetCalculatorProvider);
              final split = calc.fiftyThirtyTwenty(amt);
              final cats =
                  ref.read(categoryListProvider).valueOrNull ?? const [];
              // Map the split onto representative seed categories.
              final actions = ref.read(budgetActionsProvider);
              String? idFor(String name) =>
                  cats.where((c) => c.name == name).firstOrNull?.id;
              final needs = idFor('Rent') ?? idFor('Food');
              final wants = idFor('Entertainment') ?? idFor('Shopping');
              final savings = idFor('Investment');
              if (needs != null) {
                actions.add(categoryId: needs, limit: split.needs);
              }
              if (wants != null) {
                actions.add(categoryId: wants, limit: split.wants);
              }
              if (savings != null) {
                actions.add(categoryId: savings, limit: split.savings);
              }
              Navigator.pop(context);
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }
}

class _EmptyBudgets extends StatelessWidget {
  const _EmptyBudgets();
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.pie_chart_outline, size: 64),
          const SizedBox(height: AppSpacing.md),
          Text(
            'No budgets yet',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          const Text('Add one or use the 50/30/20 quick start.'),
        ],
      ),
    );
  }
}

/// Need / want / save per category. Mirrors "What counts as a want" on the
/// web Budget page; a choice is stored on the category and sticks.
class CategoryKindSheet extends ConsumerWidget {
  const CategoryKindSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoryListProvider).valueOrNull ?? const [];
    final budgets = ref.watch(budgetListProvider).valueOrNull ?? const [];
    final state = ref.watch(transactionListProvider);
    final txns = state is TransactionData ? state.transactions : const <Txn>[];

    // A category only ever used for income (Salary) is not spending.
    final spentIn = {for (final t in txns) if (t.type == TxnType.expense) t.categoryId};
    final earnedIn = {for (final t in txns) if (t.type == TxnType.income) t.categoryId};
    final shown = [
      for (final c in categories)
        if (!(earnedIn.contains(c.id) && !spentIn.contains(c.id))) c,
    ]..sort((a, b) => a.name.compareTo(b.name));
    final limited = {for (final b in budgets) b.categoryId};
    final text = Theme.of(context).textTheme;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.8),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
          children: [
            InfoHint.titled(
              Text('What counts as a want', style: text.titleMedium),
              'budget.wants',
            ),
            const SizedBox(height: AppSpacing.md),
            for (final c in shown)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.name, style: text.bodyLarge),
                          if (categoryKind(c.name, stored: c.kind) ==
                                  CategoryKind.want &&
                              !limited.contains(c.id))
                            Text('No limit yet',
                                style: text.labelSmall?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant)),
                        ],
                      ),
                    ),
                    SegmentedButton<CategoryKind>(
                      key: ValueKey('kind-${c.id}'),
                      showSelectedIcon: false,
                      emptySelectionAllowed: true,
                      style: const ButtonStyle(
                          visualDensity: VisualDensity.compact),
                      segments: const [
                        ButtonSegment(value: CategoryKind.need, label: Text('Need')),
                        ButtonSegment(value: CategoryKind.want, label: Text('Want')),
                        ButtonSegment(value: CategoryKind.save, label: Text('Save')),
                      ],
                      selected: {?categoryKind(c.name, stored: c.kind)},
                      onSelectionChanged: (s) {
                        if (s.isEmpty) return;
                        ref
                            .read(categoryRepositoryProvider)
                            .save(c.copyWith(kind: s.first.key));
                      },
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
