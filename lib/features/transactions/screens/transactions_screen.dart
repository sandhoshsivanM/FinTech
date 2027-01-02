import '../../../core/help/info_hint.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:khazana/core/theme/app_theme.dart';

import '../../../core/theme/semantic_colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/money_format.dart';
import '../../../core/di/data_providers.dart';
import 'package:khazana_domain/entities/account.dart';
import 'package:khazana_domain/entities/category.dart';
import 'package:khazana_domain/entities/transaction.dart';
import 'package:khazana_domain/entities/transfer.dart';
import '../../../presentation/data_gate.dart';
import '../../lending/screens/people_screen.dart' show openMoneyWithPeople;
import '../../lending/screens/split_screen.dart' show SplitArgs;
import '../../lending/split_providers.dart';
import '../../accounts/providers/account_providers.dart';
import '../../accounts/providers/transfer_providers.dart';
import '../../accounts/services/ledger_writer.dart';
import '../providers/category_providers.dart';
import '../providers/recurring_income_providers.dart';
import '../providers/transaction_providers.dart';
import '../widgets/budget_strip.dart';
import '../widgets/review_queue_banner.dart';
import '../widgets/transaction_tile.dart';

class TransactionsScreen extends StatelessWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: const DataGate(child: _TransactionList()),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go(Routes.addTransaction),
        icon: const Icon(Icons.add),
        label: const Text('Add'),
        tooltip: 'Add transaction',
      ),
    );
  }
}

/// One row of the ledger: either a day header or a transaction.
///
/// Flattened into a single list rather than nested per-day widgets so the whole
/// thing stays a `ListView.builder` — a vault with a few thousand transactions
/// should not build every row to scroll the first screen.
sealed class _Row {
  const _Row();
}

class _DayHeader extends _Row {
  const _DayHeader(this.date, this.net);
  final DateTime date;

  /// Income minus expense for the day. Shown because a date alone answers
  /// nothing, and the running shape of a week is the reason to group at all.
  final Decimal net;
}

class _TxnRow extends _Row {
  const _TxnRow(this.txn);
  final Txn txn;
}

/// A transfer between two of your own accounts. Listed with the day's
/// entries but left out of the day's net: moving money is not earning or
/// spending it.
class _TransferRow extends _Row {
  const _TransferRow(this.transfer);
  final Transfer transfer;
}

List<_Row> _groupByDay(List<Txn> txns, [List<Transfer> transfers = const []]) {
  final sorted = <(DateTime, _Row)>[
    for (final t in txns) (t.date, _TxnRow(t)),
    for (final t in transfers) (t.date, _TransferRow(t)),
  ]..sort((a, b) => b.$1.compareTo(a.$1));
  final rows = <_Row>[];
  DateTime? currentDay;
  var dayStart = 0;

  DateTime dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

  void closeDay() {
    if (currentDay == null) return;
    var net = Decimal.zero;
    for (var i = dayStart; i < rows.length; i++) {
      final r = rows[i];
      if (r is _TxnRow) {
        net += r.txn.type == TxnType.income ? r.txn.amount : -r.txn.amount;
      }
    }
    rows[dayStart - 1] = _DayHeader(currentDay, net);
  }

  for (final (date, row) in sorted) {
    final day = dayOf(date);
    if (currentDay == null || day != currentDay) {
      closeDay();
      currentDay = day;
      // Placeholder; the net is only known once the day's rows are in.
      rows.add(_DayHeader(day, Decimal.zero));
      dayStart = rows.length;
    }
    rows.add(row);
  }
  closeDay();
  return rows;
}

/// Which transactions the ledger shows. Null fields mean "all".
class TxnFilter {
  const TxnFilter({this.type, this.categoryId, this.accountId});
  final TxnType? type;
  final String? categoryId;
  final String? accountId;

  bool get active => type != null || categoryId != null || accountId != null;

  /// [cashId] is the default cash account: entries with no account of their
  /// own live there, so filtering on Cash must include them.
  bool matches(Txn t, String cashId) {
    if (type != null && t.type != type) return false;
    if (categoryId != null && t.categoryId != categoryId) return false;
    if (accountId != null && (t.accountId ?? cashId) != accountId) {
      return false;
    }
    return true;
  }

  /// A transfer has no type or category, so it shows only when neither is
  /// filtered; an account filter keeps it when either side is that account.
  bool matchesTransfer(Transfer t) {
    if (type != null || categoryId != null) return false;
    if (accountId != null &&
        t.fromAccountId != accountId &&
        t.toAccountId != accountId) {
      return false;
    }
    return true;
  }
}

final txnFilterProvider = StateProvider.autoDispose<TxnFilter>(
  (ref) => const TxnFilter(),
);

class _FilterBar extends ConsumerWidget {
  const _FilterBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final f = ref.watch(txnFilterProvider);
    final categories = [
      ...(ref.watch(categoryListProvider).valueOrNull ?? const <Category>[]),
    ]..sort((a, b) => a.name.compareTo(b.name));
    final accounts = [
      ...(ref.watch(accountListProvider).valueOrNull ?? const <Account>[])
          .where((a) =>
              !a.archived &&
              (a.subtype == 'bank' ||
                  a.subtype == 'cash' ||
                  a.subtype == 'credit_card')),
    ]..sort((a, b) => a.name.compareTo(b.name));
    void set(TxnFilter n) => ref.read(txnFilterProvider.notifier).state = n;

    Widget dropdown(String label, String? value,
        List<DropdownMenuItem<String?>> items, void Function(String?) on) {
      return Expanded(
        child: DropdownButtonFormField<String?>(
          dropdownColor: AppTheme.menuSurface(context),
          key: ValueKey('$label-$value'),
          initialValue: value,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: label,
            isDense: true,
            border: const OutlineInputBorder(),
          ),
          items: [DropdownMenuItem<String?>(value: null, child: const Text('All')), ...items],
          onChanged: on,
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.md, AppSpacing.sm, AppSpacing.md, 0),
      child: Column(
        children: [
          SegmentedButton<TxnType?>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: null, label: Text('All')),
              ButtonSegment(value: TxnType.income, label: Text('Income')),
              ButtonSegment(value: TxnType.expense, label: Text('Expense')),
            ],
            selected: {f.type},
            onSelectionChanged: (s) => set(TxnFilter(
                type: s.first,
                categoryId: f.categoryId,
                accountId: f.accountId)),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              dropdown(
                'Category',
                categories.any((c) => c.id == f.categoryId) ? f.categoryId : null,
                [
                  for (final c in categories)
                    DropdownMenuItem<String?>(value: c.id, child: Text(c.name)),
                ],
                (v) => set(TxnFilter(
                    type: f.type, categoryId: v, accountId: f.accountId)),
              ),
              const SizedBox(width: AppSpacing.sm),
              dropdown(
                'Account',
                accounts.any((a) => a.id == f.accountId) ? f.accountId : null,
                [
                  for (final a in accounts)
                    DropdownMenuItem<String?>(value: a.id, child: Text(a.name)),
                ],
                (v) => set(TxnFilter(
                    type: f.type, categoryId: f.categoryId, accountId: v)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TransactionList extends ConsumerWidget {
  const _TransactionList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(transactionListProvider);
    final categories = ref.watch(categoryListProvider).valueOrNull ?? const [];
    final byId = {for (final c in categories) c.id: c};
    final filter = ref.watch(txnFilterProvider);
    final cashId = LedgerWriter.cashId(ref.watch(currentVaultIdProvider));
    final transfers =
        ref.watch(transferListProvider).valueOrNull ?? const <Transfer>[];

    return switch (state) {
      TransactionLoading() => const Center(child: CircularProgressIndicator()),
      TransactionError(:final message) => Center(child: Text(message)),
      TransactionData(:final transactions) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(
              left: AppSpacing.lg,
              right: AppSpacing.md,
            ),
            // Wraps the button under the title when large text needs the room.
            child: SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  InfoHint.titled(
                    Text(
                      'Cash flow',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    'transactions.page',
                  ),
                  OutlinedButton.icon(
                    key: const ValueKey('split-a-bill'),
                    onPressed: () => context.push(Routes.splitBill),
                    icon: const Icon(Icons.call_split_rounded),
                    label: const Text('Split a bill'),
                  ),
                ],
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              0,
            ),
            child: Column(children: [ReviewQueueBanner(), BudgetStrip()]),
          ),
          if (transactions.isNotEmpty || transfers.isNotEmpty)
            const _FilterBar(),
          Expanded(
            child: transactions.isEmpty && transfers.isEmpty
                ? const _EmptyState()
                : _filtered(transactions, filter, cashId).isEmpty &&
                        _filteredTransfers(transfers, filter).isEmpty
                    ? const _NoMatches()
                    : _Ledger(
                        rows: _groupByDay(
                          _filtered(transactions, filter, cashId),
                          _filteredTransfers(transfers, filter),
                        ),
                        categories: byId),
          ),
        ],
      ),
    };
  }
}

List<Txn> _filtered(List<Txn> all, TxnFilter f, String cashId) =>
    f.active ? [for (final t in all) if (f.matches(t, cashId)) t] : all;

List<Transfer> _filteredTransfers(List<Transfer> all, TxnFilter f) =>
    f.active ? [for (final t in all) if (f.matchesTransfer(t)) t] : all;

class _NoMatches extends ConsumerWidget {
  const _NoMatches();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('No transactions match these filters.'),
          TextButton(
            onPressed: () =>
                ref.read(txnFilterProvider.notifier).state = const TxnFilter(),
            child: const Text('Clear filters'),
          ),
        ],
      ),
    );
  }
}

class _Ledger extends ConsumerWidget {
  const _Ledger({required this.rows, required this.categories});

  final List<_Row> rows;
  final Map<String, Category> categories;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recurring = ref.watch(recurringIncomeByIdProvider);
    final bills = ref.watch(splitBillListProvider).valueOrNull ?? const [];
    return ListView.builder(
      padding: const EdgeInsets.only(top: AppSpacing.sm, bottom: 128),
      itemCount: rows.length,
      itemBuilder: (context, i) {
        final row = rows[i];
        return switch (row) {
          _DayHeader() => _DayHeaderTile(header: row),
          _TxnRow(:final txn) => TransactionTile(
            txn: txn,
            category: categories[txn.categoryId],
            onDelete: () =>
                ref.read(transactionListProvider.notifier).remove(txn.id),
            onTap: () => openTransaction(context, txn, bills),
            deleteNote: bills.any((b) => b.txnId == txn.id)
                ? splitDeleteNote
                : null,
            recurring: recurring[txn.id],
          ),
          _TransferRow(:final transfer) => _TransferTile(
            transfer: transfer,
            bill: bills
                .where((b) => b.id == transfer.splitBillId)
                .firstOrNull,
          ),
        };
      },
    );
  }
}

class _DayHeaderTile extends StatelessWidget {
  const _DayHeaderTile({required this.header});
  final _DayHeader header;

  static String _label(DateTime day) {
    final today = DateTime.now();
    final start = DateTime(today.year, today.month, today.day);
    final diff = start.difference(day).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    // Within the week, the weekday is easier to place than a date.
    if (diff < 7) return DateFormat('EEEE').format(day);
    return DateFormat('d MMM yyyy').format(day);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final positive = header.net > Decimal.zero;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              _label(header.date),
              style: text.labelLarge?.copyWith(
                fontWeight: FontWeight.w500,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          Text(
            '${positive ? '+' : ''}${Money.format(header.net)}',
            style: text.labelMedium?.copyWith(
              color: positive ? context.colors.income : scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.receipt_long_outlined, size: 64),
            const SizedBox(height: AppSpacing.md),
            Text(
              'No transactions yet',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Tap Add to log your first one — or paste a line like '
              '"spent 450 on groceries" and it will be parsed for you.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Opens a transaction for editing: the whole bill when it is your share of a
/// split one, so its parts cannot drift apart.
void openTransaction(BuildContext context, Txn txn, List<SplitBill> bills) {
  final bill = bills.where((b) => b.txnId == txn.id).firstOrNull;
  bill == null
      ? context.push(Routes.editTransaction, extra: txn)
      : context.push(Routes.splitBill, extra: SplitArgs(editing: bill));
}

const splitDeleteNote =
    'This is your share of a split bill. Deleting it removes the whole bill, '
    'including what your friends owe for it.';

/// Shared date formatter for transaction rows.
String formatTxnDate(DateTime d) => DateFormat('d MMM yyyy').format(d);

/// Resolve a category name for display (used by tiles/tests).
String categoryName(Category? c) => c?.name ?? 'Uncategorized';

/// Sign helper.
bool isIncome(Txn t) => t.type == TxnType.income;

/// A transfer in the ledger: "HDFC Savings to Cash", in neutral ink because no
/// money was earned or spent. Tap to correct or delete it.
class _TransferTile extends ConsumerWidget {
  const _TransferTile({required this.transfer, this.bill});

  final Transfer transfer;

  /// The split bill this is a friend's share of, if it is one.
  final SplitBill? bill;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accounts =
        ref.watch(accountListProvider).valueOrNull ?? const <Account>[];
    final cashId = LedgerWriter.cashId(ref.watch(currentVaultIdProvider));
    String name(String id) => id == cashId
        ? 'Cash'
        : accounts.where((a) => a.id == id).firstOrNull?.name ?? 'Account';
    final scheme = Theme.of(context).colorScheme;
    final from = name(transfer.fromAccountId);
    final to = name(transfer.toAccountId);
    bool person(String id) => accounts.any((a) => a.id == id && a.isPerson);
    final lent = person(transfer.toAccountId);
    final back = person(transfer.fromAccountId);
    final title = bill != null
        ? "$to's share"
        : lent
        ? 'Lent to $to'
        : back
        ? 'Got back from $from'
        : '$from to $to';
    final sub = [
      if (transfer.note?.isNotEmpty == true) transfer.note!,
      bill != null
          ? 'Split bill'
          : lent || back
          ? (lent ? from : to)
          : 'Transfer',
      formatTxnDate(transfer.date),
    ].join(' · ');

    return Semantics(
      button: true,
      label: lent || back
          ? '$title, ${Money.toWords(transfer.amount)}, $sub'
          : 'Transfer, ${Money.toWords(transfer.amount)}, from $from to $to, '
                '${formatTxnDate(transfer.date)}',
      excludeSemantics: true,
      child: InkWell(
        onTap: () => lent || back
            ? openMoneyWithPeople(context, transfer, bill)
            : context.push(Routes.editTransfer, extra: transfer),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                    lent || back
                        ? Icons.handshake_outlined
                        : Icons.swap_horiz_rounded,
                    size: 20, color: scheme.onSurface),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 14.5, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      sub,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 12, color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                Money.format(transfer.amount),
                style: TextStyle(
                  color: scheme.onSurface,
                  fontWeight: FontWeight.w600,
                  fontSize: 14.5,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
