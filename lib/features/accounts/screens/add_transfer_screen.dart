import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:khazana_domain/entities/transfer.dart';

import '../../../core/di/data_providers.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../presentation/data_gate.dart';
import '../../transactions/screens/add_transaction_screen.dart'
    show AccountPicker;
import '../providers/transfer_providers.dart';
import '../services/ledger_writer.dart';

/// Moves money between two of your own accounts: cash from an ATM, a card bill
/// paid from the bank, savings into the emergency fund. The phone twin of the
/// web's Transfer mode on the Add page.
///
/// A transfer is not spending or income, so nothing here asks for a category;
/// only the two account balances move.
class AddTransferScreen extends ConsumerStatefulWidget {
  const AddTransferScreen({super.key, this.editing});

  /// The transfer being corrected; null when recording a new one.
  final Transfer? editing;

  @override
  ConsumerState<AddTransferScreen> createState() => _AddTransferScreenState();
}

class _AddTransferScreenState extends ConsumerState<AddTransferScreen> {
  late final TextEditingController _amount;
  late final TextEditingController _note;
  String? _from; // null = Cash, as in AccountPicker
  String? _to;
  late DateTime _date;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.editing;
    final cash = LedgerWriter.cashId(ref.read(currentVaultIdProvider));
    _amount = TextEditingController(text: e?.amount.toString() ?? '');
    _note = TextEditingController(text: e?.note ?? '');
    _from = e == null || e.fromAccountId == cash ? null : e.fromAccountId;
    _to = e == null || e.toAccountId == cash ? null : e.toAccountId;
    _date = e?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  String _idOf(String? picked) =>
      picked ?? LedgerWriter.cashId(ref.read(currentVaultIdProvider));

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 366)),
    );
    if (picked != null) {
      setState(
        () => _date = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _date.hour,
          _date.minute,
        ),
      );
    }
  }

  Future<void> _save() async {
    final amount = Decimal.tryParse(_amount.text.replaceAll(',', '').trim());
    if (amount == null) {
      setState(() => _error = 'Enter an amount above zero.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(transferActionsProvider)
          .save(
            amount: amount,
            fromAccountId: _idOf(_from),
            toAccountId: _idOf(_to),
            date: _date,
            note: _note.text,
            editing: widget.editing,
          );
      if (mounted) context.pop();
    } on TransferInvalid catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete transfer?'),
        content: const Text(
          'This removes it and moves both account balances back.',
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
    await ref.read(transferActionsProvider).delete(widget.editing!.id);
    if (mounted) context.pop();
  }

  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  @override
  Widget build(BuildContext context) {
    final editing = widget.editing != null;
    final text = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(editing ? 'Edit Transfer' : 'Transfer'),
        actions: [
          if (editing)
            IconButton(
              tooltip: 'Delete transfer',
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
        ],
      ),
      body: SafeArea(
        child: DataGate(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Text(
                'Moves money between two of your own accounts. It changes '
                'both balances and is not counted as spending or income.',
                style: text.bodyMedium?.copyWith(color: muted),
              ),
              const SizedBox(height: AppSpacing.lg),
              TextField(
                key: const ValueKey('transfer-amount'),
                controller: _amount,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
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
              AccountPicker(
                key: const ValueKey('transfer-from'),
                label: 'From',
                value: _from,
                onChanged: (v) => setState(() => _from = v),
              ),
              const SizedBox(height: AppSpacing.md),
              AccountPicker(
                key: const ValueKey('transfer-to'),
                label: 'To',
                value: _to,
                onChanged: (v) => setState(() => _to = v),
              ),
              const SizedBox(height: AppSpacing.md),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.event_outlined),
                title: const Text('Date'),
                subtitle: Text(
                  '${_date.day} ${_months[_date.month - 1]} ${_date.year}',
                ),
                onTap: _pickDate,
              ),
              TextField(
                controller: _note,
                decoration: const InputDecoration(labelText: 'Note (optional)'),
              ),
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.md),
                Text(
                  _error!,
                  style: text.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              FilledButton(
                key: const ValueKey('transfer-save'),
                onPressed: _saving ? null : _save,
                child: Text(editing ? 'Save changes' : 'Save transfer'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
