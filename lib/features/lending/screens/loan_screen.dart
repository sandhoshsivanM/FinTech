import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:khazana_domain/entities/account.dart';
import 'package:khazana_domain/entities/transaction.dart';
import 'package:khazana_domain/entities/transfer.dart';

import '../../../core/di/data_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../presentation/data_gate.dart';
import '../../accounts/providers/account_providers.dart';
import '../../accounts/providers/transfer_providers.dart';
import '../../accounts/services/ledger_writer.dart';
import '../../transactions/screens/add_transaction_screen.dart'
    show AccountPicker;
import '../split_providers.dart';
import '../widgets/person_picker.dart';
import 'people_screen.dart' show lendingBar;

/// What the loan form opens on, beyond a blank one: an entry to correct, or a
/// transaction that was really money lent or paid back.
class LoanArgs {
  const LoanArgs({this.editing, this.from});
  final Transfer? editing;
  final Txn? from;
}

/// Money lent to a person, or money they paid back. Saved as a transfer
/// between your account and theirs, so neither direction is ever counted as
/// spending or income.
class LoanScreen extends ConsumerStatefulWidget {
  const LoanScreen({
    this.personId,
    this.back = false,
    this.args = const LoanArgs(),
    super.key,
  });

  final String? personId;

  /// True for "Got back", false for "Lend".
  final bool back;
  final LoanArgs args;

  @override
  ConsumerState<LoanScreen> createState() => _LoanScreenState();
}

class _LoanScreenState extends ConsumerState<LoanScreen> {
  final _amount = TextEditingController();
  final _note = TextEditingController();
  String? _person;
  String? _account; // null = Cash, as in AccountPicker
  late bool _back = widget.back;
  DateTime _date = DateTime.now();
  String? _error;
  bool _saving = false;
  bool _ready = false;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  /// Fills the form once the accounts have loaded: which side of an existing
  /// transfer is the person is only known from them.
  void _fill(List<Account> accounts) {
    if (_ready) return;
    _ready = true;
    final cash = LedgerWriter.cashId(ref.read(currentVaultIdProvider));
    _person = widget.personId;
    final t = widget.args.editing;
    final x = widget.args.from;
    if (t != null) {
      _back = accounts.any((a) => a.id == t.fromAccountId && a.isPerson);
      _person = _back ? t.fromAccountId : t.toAccountId;
      final mine = _back ? t.toAccountId : t.fromAccountId;
      _account = mine == cash ? null : mine;
      _amount.text = t.amount.toString();
      _note.text = t.note ?? '';
      _date = t.date;
    } else if (x != null) {
      _back = x.type == TxnType.income;
      _account = x.accountId == cash ? null : x.accountId;
      _amount.text = x.amount.toString();
      _note.text = x.note ?? x.merchant ?? '';
      _date = x.date;
    }
  }

  Future<void> _save() async {
    final amount = Decimal.tryParse(_amount.text.replaceAll(',', '').trim());
    final person = _person;
    if (amount == null || amount <= Decimal.zero || person == null) {
      setState(
        () => _error = person == null
            ? 'Pick who it was.'
            : 'Enter an amount above zero.',
      );
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final mine = accountOrCash(ref, _account);
    try {
      await ref
          .read(transferActionsProvider)
          .save(
            amount: amount,
            fromAccountId: _back ? person : mine,
            toAccountId: _back ? mine : person,
            date: _date,
            note: _note.text,
            editing: widget.args.editing,
            replacing: widget.args.from,
          );
      if (mounted) context.pop();
    } on TransferInvalid catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this entry?'),
        content: const Text(
          'This removes it and moves both balances back.',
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
    await ref
        .read(transferActionsProvider)
        .delete(widget.args.editing!.id);
    if (mounted) context.pop();
  }

  Future<void> _addPerson() async {
    final id = await showAddPerson(context, ref);
    if (id != null && mounted) setState(() => _person = id);
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.args.editing != null;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: lendingBar(
        Text(_back ? 'Got back' : 'Lend'),
        actions: [
          if (editing)
            IconButton(
              tooltip: 'Delete entry',
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
        ],
      ),
      body: SafeArea(
        child: DataGate(child: Builder(builder: (context) => _form(context))),
      ),
    );
  }

  Widget _form(BuildContext context) {
    final accounts = ref.watch(accountListProvider).valueOrNull;
    if (accounts == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final wasBack = _back;
    _fill(accounts);
    if (wasBack != _back) {
      // The title is built above this; let it catch up with the entry.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() {});
      });
    }
    final text = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final people = [
      for (final a in accounts)
        if (a.isPerson && (!a.archived || a.id == _person)) a,
    ]..sort((a, b) => a.name.compareTo(b.name));
    final known = people.any((a) => a.id == _person);

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Text(
          _back
              ? 'Money someone paid back. It lowers what they owe and is not '
                    'counted as income.'
              : 'Money you expect back. It is tracked as owed to you and is '
                    'not counted as spending.',
          style: text.bodyMedium?.copyWith(color: muted),
        ),
        const SizedBox(height: AppSpacing.lg),
        TextField(
          key: const ValueKey('loan-amount'),
          controller: _amount,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
          ],
          style: text.headlineSmall,
          decoration: const InputDecoration(
            labelText: 'Amount',
            prefixText: '₹ ',
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (people.isNotEmpty)
          DropdownButtonFormField<String>(
            key: ValueKey('loan-person-$_person-${people.length}'),
            dropdownColor: AppTheme.menuSurface(context),
            initialValue: known ? _person : null,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Who',
              prefixIcon: Icon(Icons.person_outline),
            ),
            items: [
              for (final a in people)
                DropdownMenuItem(
                  value: a.id,
                  child: Text(a.name, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (v) => setState(() => _person = v),
          ),
        // Somebody new has nothing to pay back.
        if (!_back)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              key: const ValueKey('loan-add-person'),
              onPressed: _addPerson,
              icon: const Icon(Icons.person_add_alt_outlined),
              label: const Text('Add person'),
            ),
          ),
        const SizedBox(height: AppSpacing.sm),
        AccountPicker(
          key: const ValueKey('loan-account'),
          label: _back ? 'Received into' : 'Paid from',
          value: _account,
          onChanged: (v) => setState(() => _account = v),
        ),
        const SizedBox(height: AppSpacing.md),
        LendingDate(_date, (d) => setState(() => _date = d)),
        TextField(
          controller: _note,
          decoration: const InputDecoration(labelText: 'Note (optional)'),
        ),
        if (_error != null) LendingError(_error!),
        const SizedBox(height: AppSpacing.lg),
        FilledButton(
          key: const ValueKey('loan-save'),
          onPressed: _saving ? null : _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}

/// The date row both lending forms use. Nothing is lent in the future.
class LendingDate extends StatelessWidget {
  const LendingDate(this.date, this.onChanged, {super.key});
  final DateTime date;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: const Icon(Icons.event_outlined),
    title: const Text('Date'),
    subtitle: Text(DateFormat('d MMM yyyy').format(date)),
    onTap: () async {
      final now = DateTime.now();
      final picked = await showDatePicker(
        context: context,
        initialDate: date,
        firstDate: DateTime(2000),
        lastDate: date.isAfter(now) ? date : now,
      );
      // Keep the time of day, so the entry stays near its bank alert.
      if (picked != null) {
        onChanged(
          DateTime(
            picked.year,
            picked.month,
            picked.day,
            date.hour,
            date.minute,
          ),
        );
      }
    },
  );
}

class LendingError extends StatelessWidget {
  const LendingError(this.message, {super.key});
  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.md),
    child: Semantics(
      liveRegion: true,
      child: Text(
        message,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: Theme.of(context).colorScheme.error,
        ),
      ),
    ),
  );
}
