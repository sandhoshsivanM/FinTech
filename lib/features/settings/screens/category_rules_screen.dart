import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khazana_domain/entities/category_rule.dart';
import 'package:khazana_domain/entities/transaction.dart';
import 'package:khazana_domain/services/category_rules.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../presentation/data_gate.dart';
import '../../transactions/providers/category_providers.dart';
import '../../transactions/providers/category_rule_providers.dart';
import '../../transactions/providers/transaction_providers.dart';

/// Category rules: "anything that says Swiggy is Food". Twin of the web's
/// Rules page. A rule files new captures, imports and quick entries; past
/// entries move only when the user asks, with the count shown first.
class CategoryRulesScreen extends StatelessWidget {
  const CategoryRulesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Category rules')),
      body: const DataGate(child: _Body()),
    );
  }
}

class _Body extends ConsumerStatefulWidget {
  const _Body();

  @override
  ConsumerState<_Body> createState() => _BodyState();
}

class _BodyState extends ConsumerState<_Body> {
  final _pattern = TextEditingController();
  String? _categoryId;
  TxnType? _appliesTo;
  String? _note;
  bool _busy = false;

  @override
  void dispose() {
    _pattern.dispose();
    super.dispose();
  }

  List<Txn> get _txns {
    final s = ref.read(transactionListProvider);
    return s is TransactionData ? s.transactions : const [];
  }

  Future<void> _add() async {
    final categoryId = _categoryId;
    if (categoryId == null) return;
    setState(() => _busy = true);
    final problem = await ref
        .read(categoryRuleActionsProvider)
        .add(
          pattern: _pattern.text,
          categoryId: categoryId,
          appliesTo: _appliesTo,
        );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _note = problem ?? 'Saved. New entries that mention it file themselves.';
      if (problem == null) _pattern.clear();
    });
  }

  Future<void> _applyToPast(
    CategoryRule rule,
    List<Txn> hits,
    String to,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Re-file ${hits.length} past '
          '${hits.length == 1 ? 'entry' : 'entries'}?',
        ),
        content: Text(
          'They move to $to. Budgets and reports change to match. Each entry '
          'can still be edited one by one afterwards.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('rule-refile-confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Re-file'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _busy = true);
    final n = await ref
        .read(categoryRuleActionsProvider)
        .applyToPast(rule, hits);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _note = 'Re-filed $n under $to.';
    });
  }

  Future<void> _delete(CategoryRule rule) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete the rule for “${rule.pattern}”?'),
        content: const Text('Entries already filed by it stay where they are.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true) await ref.read(categoryRuleActionsProvider).delete(rule.id);
  }

  @override
  Widget build(BuildContext context) {
    final rules = ref.watch(categoryRulesProvider).valueOrNull ?? const [];
    final cats = ref.watch(categoryListProvider).valueOrNull ?? const [];
    ref.watch(transactionListProvider);
    final txns = _txns;
    final names = {for (final c in cats) c.id: c.name};
    final sorted = [...cats]..sort((a, b) => a.name.compareTo(b.name));
    final text = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    final clean = cleanPattern(_pattern.text);
    final draftHits = clean == null
        ? 0
        : txns
              .where(
                (t) =>
                    matchRule(
                      [
                        CategoryRule(
                          id: '_',
                          vaultId: '_',
                          pattern: clean,
                          categoryId: '_',
                          appliesTo: _appliesTo,
                          createdAt: 0,
                        ),
                      ],
                      merchant: t.merchant,
                      note: t.note,
                      type: t.type,
                    ) !=
                    null,
              )
              .length;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        Text('New rule', style: text.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        TextField(
          key: const Key('rule-pattern'),
          controller: _pattern,
          maxLength: kMaxRulePattern * 2,
          decoration: const InputDecoration(
            labelText: 'When the merchant or note says',
            hintText: 'e.g. swiggy',
            counterText: '',
          ),
          onChanged: (_) => setState(() => _note = null),
        ),
        const SizedBox(height: AppSpacing.sm),
        DropdownButtonFormField<String>(
          key: const Key('rule-category'),
          initialValue: _categoryId,
          dropdownColor: AppTheme.menuSurface(context),
          decoration: const InputDecoration(labelText: 'File it under'),
          items: [
            for (final c in sorted)
              DropdownMenuItem(value: c.id, child: Text(c.name)),
          ],
          onChanged: (v) => setState(() => _categoryId = v),
        ),
        const SizedBox(height: AppSpacing.sm),
        DropdownButtonFormField<TxnType?>(
          initialValue: _appliesTo,
          dropdownColor: AppTheme.menuSurface(context),
          decoration: const InputDecoration(labelText: 'For'),
          items: const [
            DropdownMenuItem(value: null, child: Text('Spending and income')),
            DropdownMenuItem(
              value: TxnType.expense,
              child: Text('Spending only'),
            ),
            DropdownMenuItem(value: TxnType.income, child: Text('Income only')),
          ],
          onChanged: (v) => setState(() => _appliesTo = v),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          clean == null
              ? 'Whole words only: “ola” files Ola Cabs but not Coca Cola. '
                    'When two rules match, the longer one wins.'
              : 'Matches the whole words “$clean” · $draftHits past '
                    '${draftHits == 1 ? 'entry says' : 'entries say'} it.',
          style: text.bodySmall?.copyWith(color: muted),
        ),
        const SizedBox(height: AppSpacing.sm),
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton.icon(
            key: const Key('rule-add'),
            onPressed: _busy || clean == null || _categoryId == null
                ? null
                : _add,
            icon: const Icon(Icons.add),
            label: const Text('Add rule'),
          ),
        ),
        if (_note != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(_note!, style: text.bodyMedium),
        ],
        const SizedBox(height: AppSpacing.xl),
        Text('Your rules (${rules.length})', style: text.titleMedium),
        if (rules.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Text(
              'No rules yet. Add one above, and new entries that mention it '
              'file themselves.',
              style: text.bodyMedium?.copyWith(color: muted),
            ),
          ),
        for (final r in rules)
          Builder(
            builder: (context) {
              final to = names[r.categoryId];
              final hits = to == null
                  ? const <Txn>[]
                  : retroMatches(rules, r, txns);
              final scope = switch (r.appliesTo) {
                TxnType.expense => 'Spending only',
                TxnType.income => 'Income only',
                null => 'Spending and income',
              };
              return ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  '“${r.pattern}” goes to ${to ?? 'a deleted category'}',
                ),
                subtitle: Text(
                  to == null
                      ? '$scope · Not used until it points at a category '
                            'that exists'
                      : scope,
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (hits.isNotEmpty)
                      TextButton(
                        key: Key('rule-refile-${r.id}'),
                        onPressed: _busy
                            ? null
                            : () => _applyToPast(r, hits, to!),
                        child: Text('Re-file ${hits.length}'),
                      ),
                    IconButton(
                      tooltip: 'Delete the rule for ${r.pattern}',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _delete(r),
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }
}
