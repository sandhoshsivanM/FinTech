import 'package:decimal/decimal.dart';
import 'package:flutter/foundation.dart' show mapEquals;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:khazana_domain/entities/account.dart';
import 'package:khazana_domain/entities/category.dart';
import 'package:khazana_domain/entities/transaction.dart';
import 'package:khazana_domain/services/split.dart';

import '../../../core/di/data_providers.dart';
import '../../../core/help/info_hint.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/money_format.dart';
import '../../../presentation/data_gate.dart';
import '../../accounts/providers/account_providers.dart';
import '../../accounts/services/ledger_writer.dart';
import '../../budget/providers/budget_providers.dart';
import '../../transactions/providers/category_providers.dart';
import '../../transactions/screens/add_transaction_screen.dart'
    show AccountPicker;
import '../split_providers.dart';
import '../widgets/person_picker.dart';
import 'loan_screen.dart' show LendingDate, LendingError;
import 'people_screen.dart' show lendingBar;

/// What the split form opens on: a bill to correct, or an expense already in
/// the ledger that was shared.
class SplitArgs {
  const SplitArgs({this.editing, this.from});
  final SplitBill? editing;
  final Txn? from;
}

/// You, among the people on a bill. Never an account id (those are `acct-…`).
const _me = 'me';

/// A bill you paid in full, divided between you and friends.
class SplitScreen extends ConsumerStatefulWidget {
  const SplitScreen({this.args = const SplitArgs(), super.key});
  final SplitArgs args;

  @override
  ConsumerState<SplitScreen> createState() => _SplitScreenState();
}

class _SplitScreenState extends ConsumerState<SplitScreen> {
  final _title = TextEditingController();
  final _amount = TextEditingController();
  final _exact = <String, TextEditingController>{};

  /// Who is on the bill, in the order they were picked; [_me] when you are.
  final _on = <String>[_me];
  bool _equal = true;
  String? _account;
  String? _category;
  DateTime _date = DateTime.now();
  String? _error;
  bool _saving = false;
  late bool _loading = widget.args.editing != null;

  @override
  void initState() {
    super.initState();
    final from = widget.args.from;
    if (from != null) {
      _title.text = from.merchant ?? from.note ?? '';
      _amount.text = from.amount.toString();
      _account = _picked(from.accountId);
      _category = from.categoryId;
      _date = from.date;
    }
    if (widget.args.editing != null) _load(widget.args.editing!);
  }

  String? _picked(String? id) =>
      id == LedgerWriter.cashId(ref.read(currentVaultIdProvider)) ? null : id;

  Future<void> _load(SplitBill b) async {
    final db = await ref.read(appDatabaseProvider.future);
    final shares = await db.splitBillDao.sharesOf(b.id);
    final mine = await ref
        .read(transactionRepositoryProvider)
        .getById(b.txnId);
    if (!mounted) return;
    setState(() {
      _title.text = b.title;
      _amount.text = b.amount.toString();
      _account = _picked(b.accountId);
      _category = mine?.categoryId;
      _date = b.date;
      _on
        ..clear()
        ..addAll([if (mine != null) _me, for (final s in shares) s.toAccountId]);
      final saved = {
        if (mine != null) _me: mine.amount,
        for (final s in shares) s.toAccountId: s.amount,
      };
      _equal = mapEquals(_equalShares(), saved);
      for (final e in saved.entries) {
        _field(e.key).text = e.value.toString();
      }
      _loading = false;
    });
  }

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    for (final c in _exact.values) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController _field(String id) =>
      _exact.putIfAbsent(id, TextEditingController.new);

  static Decimal? _parse(String raw) =>
      Decimal.tryParse(raw.replaceAll(',', '').trim());

  Map<String, Decimal>? _equalShares() {
    final amount = _parse(_amount.text);
    if (amount == null || _on.isEmpty) return null;
    final shares = splitShares(
      SplitExpense(
        id: '',
        paidBy: _me,
        amount: amount.toString(),
        rule: EqualSplit(_on),
      ),
      [_me, ..._on.where((id) => id != _me)],
    );
    return shares?.map((k, v) => MapEntry(k, Decimal.parse(v)));
  }

  Map<String, Decimal> _shares() => _equal
      ? _equalShares() ?? const {}
      : {for (final id in _on) id: _parse(_field(id).text) ?? Decimal.zero};

  void _toggle(String id, bool on) => setState(() {
    on ? _on.add(id) : _on.remove(id);
    _error = null;
  });

  void _setEqual(bool equal) => setState(() {
    // Start the amounts from the equal split, so only the odd one out needs
    // typing.
    if (!equal) {
      for (final e in (_equalShares() ?? const <String, Decimal>{}).entries) {
        if (_field(e.key).text.isEmpty) _field(e.key).text = e.value.toString();
      }
    }
    _equal = equal;
    _error = null;
  });

  Future<void> _addPerson() async {
    final id = await showAddPerson(context, ref);
    if (id != null && mounted && !_on.contains(id)) _toggle(id, true);
  }

  Future<void> _save() async {
    final shares = _shares();
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(splitActionsProvider)
          .save(
            title: _title.text,
            amount: _parse(_amount.text) ?? Decimal.zero,
            date: _date,
            accountId: accountOrCash(ref, _account),
            myShare: shares[_me] ?? Decimal.zero,
            shares: {
              for (final e in shares.entries)
                if (e.key != _me) e.key: e.value,
            },
            categoryId: _category,
            editing: widget.args.editing,
            from: widget.args.from,
          );
      // Your share is spending, so it can cross a budget like any expense.
      await ref.read(budgetActionsProvider).checkAndNotify();
      if (mounted) context.pop();
    } on SplitInvalid catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this bill?'),
        content: const Text(
          'This removes your share and what your friends owe for it. Money '
          'they already paid back stays recorded.',
        ),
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
    if (ok != true) return;
    final b = widget.args.editing!;
    await ref.read(splitActionsProvider).delete(b.id, b.txnId);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.args.editing != null;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: lendingBar(
        InfoHint.titled(
          Text(editing ? 'Edit split' : 'Split a bill'),
          'lending.split',
        ),
        actions: [
          if (editing)
            IconButton(
              tooltip: 'Delete bill',
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
        ],
      ),
      body: SafeArea(
        child: DataGate(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : Builder(builder: _form),
        ),
      ),
    );
  }

  Widget _form(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final accounts =
        ref.watch(accountListProvider).valueOrNull ?? const <Account>[];
    final categories = [
      ...ref.watch(categoryListProvider).valueOrNull ?? const <Category>[],
    ]..sort((a, b) => a.name.compareTo(b.name));
    final people = [
      for (final a in accounts)
        if (a.isPerson && (!a.archived || _on.contains(a.id))) a,
    ]..sort((a, b) => a.name.compareTo(b.name));
    String name(String id) => id == _me
        ? 'You'
        : people.where((a) => a.id == id).firstOrNull?.name ?? 'Person';
    final shares = _shares();
    const gap = SizedBox(height: AppSpacing.md);

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Text(
          'A bill you paid in full. Your share counts as spending, and the '
          'rest is money to get back.',
          style: text.bodyMedium?.copyWith(color: muted),
        ),
        const SizedBox(height: AppSpacing.lg),
        TextField(
          key: const ValueKey('split-amount'),
          controller: _amount,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
          ],
          style: text.headlineSmall,
          decoration: const InputDecoration(
            labelText: 'Total you paid',
            prefixText: '₹ ',
          ),
          onChanged: (_) => setState(() {}),
        ),
        gap,
        TextField(
          key: const ValueKey('split-title'),
          controller: _title,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'What for',
            hintText: 'Dinner at Saravana Bhavan',
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text('Who shared it', style: text.titleSmall),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          children: [
            FilterChip(
              label: const Text('You'),
              selected: _on.contains(_me),
              onSelected: (v) => _toggle(_me, v),
            ),
            for (final a in people)
              FilterChip(
                key: ValueKey('split-with-${a.id}'),
                label: Text(a.name),
                selected: _on.contains(a.id),
                onSelected: (v) => _toggle(a.id, v),
              ),
            ActionChip(
              key: const ValueKey('split-add-person'),
              avatar: const Icon(Icons.person_add_alt_outlined, size: 18),
              label: const Text('Add person'),
              onPressed: _addPerson,
            ),
          ],
        ),
        gap,
        SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: true, label: Text('Equally')),
            ButtonSegment(value: false, label: Text('By amount')),
          ],
          selected: {_equal},
          onSelectionChanged: (s) => _setEqual(s.first),
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final id in _on)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    name(id),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (_equal)
                  Text(
                    Money.format(shares[id] ?? Decimal.zero),
                    key: ValueKey('split-share-$id'),
                    style: text.titleSmall,
                  )
                else
                  SizedBox(
                    width: 140,
                    child: Semantics(
                      label: '${name(id)} pays',
                      child: TextField(
                      key: ValueKey('split-exact-$id'),
                      controller: _field(id),
                      textAlign: TextAlign.end,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                      ],
                      decoration: InputDecoration(
                        isDense: true,
                        prefixText: '₹ ',
                      ),
                      onChanged: (_) => setState(() {}),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        if (!_equal) _Remaining(amount: _parse(_amount.text), shares: shares),
        gap,
        AccountPicker(
          key: const ValueKey('split-account'),
          label: 'Paid from',
          value: _account,
          onChanged: (v) => setState(() => _account = v),
        ),
        if (_on.contains(_me)) ...[
          gap,
          DropdownButtonFormField<String>(
            key: ValueKey('split-category-${categories.length}'),
            dropdownColor: AppTheme.menuSurface(context),
            initialValue: categories.any((c) => c.id == _category)
                ? _category
                : null,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Category of your share',
              prefixIcon: Icon(Icons.category_outlined),
            ),
            items: [
              for (final c in categories)
                DropdownMenuItem(
                  value: c.id,
                  child: Text(c.name, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (v) => setState(() => _category = v),
          ),
        ],
        gap,
        LendingDate(_date, (d) => setState(() => _date = d)),
        if (_error != null) LendingError(_error!),
        const SizedBox(height: AppSpacing.lg),
        FilledButton(
          key: const ValueKey('split-save'),
          onPressed: _saving ? null : _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}

/// How far the typed amounts are from the bill.
class _Remaining extends StatelessWidget {
  const _Remaining({required this.amount, required this.shares});
  final Decimal? amount;
  final Map<String, Decimal> shares;

  @override
  Widget build(BuildContext context) {
    final total = amount;
    if (total == null) return const SizedBox.shrink();
    final left = total - shares.values.fold(Decimal.zero, (s, v) => s + v);
    return Align(
      alignment: Alignment.centerRight,
      child: Text(
        left == Decimal.zero
            ? 'Adds up to the bill'
            : left > Decimal.zero
            ? '${Money.format(left)} left to share'
            : '${Money.format(-left)} too much',
        key: const ValueKey('split-remaining'),
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: left == Decimal.zero
              ? Theme.of(context).colorScheme.onSurfaceVariant
              : Theme.of(context).colorScheme.error,
        ),
      ),
    );
  }
}
