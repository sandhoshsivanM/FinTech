import '../../../core/help/info_hint.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/semantic_colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/di/data_providers.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/money_format.dart';
import 'package:khazana_domain/entities/account.dart';
import 'package:khazana_domain/entities/liability.dart';
import '../../../presentation/data_gate.dart';
import '../../../presentation/empty_state.dart';
import '../../../presentation/glass_card.dart';
import '../../../presentation/stat_tile.dart';
import '../../liabilities/providers/liability_providers.dart';
import '../providers/account_providers.dart';
import '../../home/home_providers.dart' show WalletKind;
import '../../home/widgets/card_look_sheet.dart';
import '../../lending/widgets/people_cards.dart';
import '../services/ledger_writer.dart';

/// Where the money actually sits: bank accounts, cash and card/loan balances.
///
/// The chart of accounts, its postings and the balance maths have all shipped
/// since schema v3 — every transaction already writes balanced postings against
/// these accounts. Nothing rendered them. So the app knew your bank balance and
/// had no screen that would say it, and "net worth" arrived as one number with
/// no way to see which account it came from.
class AccountsScreen extends StatelessWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: const DataGate(child: _Body()),
      floatingActionButton: const _AddAccountButton(),
    );
  }
}

const _uuid = Uuid();

/// Adds a bank or cash account with the balance it holds today.
///
/// Until this existed the only accounts in the app were the ones LedgerWriter
/// created implicitly — a single "Cash" account named after nothing — so a
/// screen that showed balances had nothing a person could put on it. An opening
/// balance is enough on its own: [AccountLedger.accountBalances] seeds each
/// account from it and every later transaction moves it from there, so a new
/// account is correct from the moment it is saved without needing its history
/// re-entered.
class _AddAccountButton extends ConsumerWidget {
  const _AddAccountButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FloatingActionButton.extended(
      onPressed: () => _showAddAccount(context, ref),
      icon: const Icon(Icons.add),
      label: const Text('Add account'),
    );
  }
}

Future<void> _showAddAccount(BuildContext context, WidgetRef ref) async {
  final name = TextEditingController();
  final balance = TextEditingController();
  var group = _Group.bank;
  var error = false;

  await showDialog<void>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        // With the keyboard up the dialog has about half the screen; without
        // this the fields overflowed it by 126 px and Balance sat under the
        // buttons.
        scrollable: true,
        title: InfoHint.titled(const Text('Add account'), 'accounts.form'),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: name,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  hintText: 'HDFC Savings',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              // Chips rather than a dropdown: two options, and the dropdown
              // menu on this platform paints over its own field.
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  for (final g in _Group.values)
                    ChoiceChip(
                      label: Text(g.label),
                      selected: g == group,
                      onSelected: (_) => setState(() => group = g),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: balance,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: 'Balance today',
                  prefixText: '₹ ',
                  errorText: error ? 'Enter a number, or leave it blank' : null,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Khazana never connects to your bank. Enter what the account '
                'holds now and every transaction you record moves it from '
                'there.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final label = name.text.trim();
              if (label.isEmpty) return;
              final raw = balance.text.trim().replaceAll(',', '');
              // An unparseable balance is rejected rather than silently treated
              // as zero: an account that quietly opens at nothing is worse than
              // one that refuses to be created.
              final opening = raw.isEmpty
                  ? Decimal.zero
                  : Decimal.tryParse(raw);
              if (opening == null) {
                setState(() => error = true);
                return;
              }
              final vaultId = ref.read(currentVaultIdProvider);
              await ref
                  .read(accountRepositoryProvider)
                  .save(
                    Account(
                      id: 'acct-${_uuid.v4()}',
                      vaultId: vaultId,
                      name: label,
                      type: AccountType.asset,
                      subtype: group.subtype,
                      openingBalance: opening.abs(),
                    ),
                  );
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    ),
  );
}

/// Only the account subtypes that hold money.
///
/// Income and expense accounts are deliberately absent too. They are real
/// accounts in the double-entry sense, but their "balance" is a flow total for
/// all time, not something you hold — listing one beside a bank balance would
/// invite adding the two together, which is meaningless.
///
/// Cards and loans are deliberately absent: they are not rows in the chart of
/// accounts at all but live in their own `liabilities` table, with an APR and
/// an EMI that an account row has nowhere to put. Listing `credit_card` and
/// `loan` subtypes here produced two groups that could never populate, which is
/// worse than not showing them — an empty "Credit cards" heading reads as
/// "you have none".
enum _Group {
  bank('Bank', 'bank', Icons.account_balance_outlined, 'accounts.bank'),
  cash('Cash & wallets', 'cash', Icons.payments_outlined, 'accounts.cash');

  const _Group(this.label, this.subtype, this.icon, this.help);
  final String help;
  final String label;
  final String subtype;
  final IconData icon;
}

class _Body extends ConsumerWidget {
  const _Body();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accounts = ref.watch(accountListProvider).valueOrNull;
    final postings = ref.watch(postingListProvider).valueOrNull;
    final liabilities =
        ref.watch(liabilityListProvider).valueOrNull ?? const [];

    // Distinguish "still loading" from "nothing here": an empty state shown
    // over a stream that has not emitted yet tells the user they have no
    // accounts when they may have twelve.
    if (accounts == null || postings == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final balances = ref
        .watch(accountLedgerProvider)
        .accountBalances(accounts, postings);

    final live = accounts.where((a) => !a.archived).toList();
    final grouped = <_Group, List<Account>>{};
    for (final g in _Group.values) {
      final inGroup = live.where((a) => a.subtype == g.subtype).toList()
        ..sort((a, b) => a.name.compareTo(b.name));
      if (inGroup.isNotEmpty) grouped[g] = inGroup;
    }

    if (grouped.isEmpty &&
        liabilities.isEmpty &&
        !live.any((a) => a.isPerson)) {
      return EmptyState(
        icon: Icons.account_balance_outlined,
        title: 'No accounts yet',
        message:
            'Add the accounts your money sits in and Khazana keeps their '
            'balances in step with every transaction you record. Importing a '
            'bank statement fills one in too.',
        action: FilledButton.icon(
          onPressed: () => _showAddAccount(context, ref),
          icon: const Icon(Icons.add),
          label: const Text('Add your first account'),
        ),
      );
    }

    var liquid = Decimal.zero;
    for (final entry in grouped.entries) {
      for (final a in entry.value) {
        liquid += _display(a, balances[a.id] ?? Decimal.zero);
      }
    }
    var owed = Decimal.zero;
    for (final l in liabilities) {
      owed += l.principal;
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.xl,
      ),
      children: [
        Row(
          children: [
            Expanded(
              child: StatTile(
                label: 'Cash on hand',
                term: 'cash',
                value: Money.format(liquid),
                icon: Icons.account_balance_wallet_outlined,
                emphasise: true,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: StatTile(
                label: 'Owed on cards & loans',
                term: 'liabilities',
                value: Money.format(owed),
                icon: Icons.credit_card_outlined,
                valueColor: owed > Decimal.zero ? context.colors.expense : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        for (final entry in grouped.entries) ...[
          _GroupCard(
            group: entry.key,
            accounts: entry.value,
            balances: balances,
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (liabilities.isNotEmpty) ...[
          _LiabilityCard(liabilities: liabilities),
          const SizedBox(height: AppSpacing.sm),
        ],
        const PeopleCard(),
        const SizedBox(height: AppSpacing.sm),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Balances are derived from the postings behind every transaction, so '
          'they move only when your ledger does. Khazana never connects to a '
          'bank.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        // Clearance for the FAB.
        const SizedBox(height: 88),
      ],
    );
  }

  /// Balance as a person would say it.
  ///
  /// [AccountLedger.accountBalances] returns debit-signed figures, where a
  /// credit card you owe ₹45,000 on reads −45,000. That sign is correct
  /// bookkeeping and wrong English: nobody says their card balance is minus
  /// forty-five thousand. Liabilities are flipped to the amount owed, and the
  /// label carries the direction instead.
  static Decimal _display(Account a, Decimal debitSigned) =>
      a.type == AccountType.liability ? -debitSigned : debitSigned;
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({
    required this.group,
    required this.accounts,
    required this.balances,
  });

  final _Group group;
  final List<Account> accounts;
  final Map<String, Decimal> balances;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    var total = Decimal.zero;
    for (final a in accounts) {
      total += _Body._display(a, balances[a.id] ?? Decimal.zero);
    }

    return GlassCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: context.colors.info.withValues(alpha: 0.14),
                ),
                child: Icon(group.icon, size: 16, color: context.colors.info),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: InfoHint.titled(
                  Text(
                    group.label,
                    style: text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  group.help,
                ),
              ),
              Text(
                Money.format(total),
                style: text.titleSmall?.copyWith(fontWeight: FontWeight.w500),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final a in accounts)
            _AccountRow(
              account: a,
              balance: _Body._display(a, balances[a.id] ?? Decimal.zero),
              groupTotal: total,
            ),
        ],
      ),
    );
  }
}

/// Tap an account: edit it, or remove it. Mirrors the web Accounts page — an
/// account with ledger entries is archived rather than deleted, because
/// deleting it would orphan those entries and change every balance they touch.
Future<void> _showAccountActions(BuildContext context, WidgetRef ref, Account a) async {
  final action = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.edit_outlined),
            title: const Text('Edit account'),
            onTap: () => Navigator.pop(context, 'edit'),
          ),
          ListTile(
            key: const Key('card-look'),
            leading: const Icon(Icons.style_outlined),
            title: const Text('Card look'),
            subtitle: const Text('Bank, design and colour of its card'),
            onTap: () => Navigator.pop(context, 'look'),
          ),
          ListTile(
            leading: Icon(Icons.delete_outline, color: Theme.of(context).colorScheme.error),
            title: Text('Delete account', style: TextStyle(color: Theme.of(context).colorScheme.error)),
            onTap: () => Navigator.pop(context, 'delete'),
          ),
        ],
      ),
    ),
  );
  if (!context.mounted || action == null) return;
  if (action == 'edit') return _showEditAccount(context, ref, a);
  if (action == 'look') {
    return showCardLookSheet(
      context,
      accountId: a.id,
      name: a.name,
      kind: a.subtype == 'cash' ? WalletKind.cash : WalletKind.bank,
    );
  }
  await _removeAccount(context, ref, a);
}

Future<void> _removeAccount(BuildContext context, WidgetRef ref, Account a) async {
  final repo = ref.read(accountRepositoryProvider);
  if (a.id == LedgerWriter.cashId(ref.read(currentVaultIdProvider))) {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cash stays'),
        content: const Text(
          'Cash is where entries without an account land, so it cannot be '
          'removed. Its balance only moves when you record cash spending.',
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
      ),
    );
    return;
  }
  final postings = ref.read(postingListProvider).valueOrNull ?? const [];
  final used = postings.where((p) => p.accountId == a.id).length;
  final archive = used > 0;
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(archive ? 'Archive ${a.name}?' : 'Delete ${a.name}?'),
      content: Text(archive
          ? '$used ledger entr${used == 1 ? 'y' : 'ies'} use this account, so deleting it '
              'would rewrite your history. Archiving hides it from lists and pickers '
              'but keeps past transactions correct.'
          : 'Nothing has been recorded against this account yet, so it can be '
              'removed cleanly.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(archive ? 'Archive' : 'Delete'),
        ),
      ],
    ),
  );
  if (ok != true) return;
  if (archive) {
    await repo.save(a.copyWith(archived: true));
  } else {
    await repo.delete(a.id);
  }
}

Future<void> _showEditAccount(BuildContext context, WidgetRef ref, Account a) async {
  final name = TextEditingController(text: a.name);
  final balance = TextEditingController(text: a.openingBalance.toString());
  var error = false;
  await showDialog<void>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: const Text('Edit account'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: balance,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Opening balance',
                prefixText: '₹ ',
                helperText: 'What it held before your first recorded transaction',
                errorText: error ? 'Enter a number' : null,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              final label = name.text.trim();
              final opening = Decimal.tryParse(balance.text.trim().replaceAll(',', ''));
              if (label.isEmpty || opening == null) {
                setState(() => error = opening == null);
                return;
              }
              await ref
                  .read(accountRepositoryProvider)
                  .save(a.copyWith(name: label, openingBalance: opening.abs()));
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    ),
  );
}

class _AccountRow extends ConsumerWidget {
  const _AccountRow({
    required this.account,
    required this.balance,
    required this.groupTotal,
  });

  final Account account;
  final Decimal balance;
  final Decimal groupTotal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Share of the group, so a list of balances reads as a distribution rather
    // than as numbers to be compared digit by digit. Guarded: a group summing
    // to zero (or to a net credit) has no meaningful share to draw.
    final share = groupTotal > Decimal.zero && balance > Decimal.zero
        ? (balance / groupTotal).toDouble().clamp(0.0, 1.0)
        : 0.0;

    // Dark card finish by account type, like the home wallet.
    final finish = switch (account.subtype) {
      'bank' => const [Color(0xFF1E3A2F), Color(0xFF0A120E)],
      'cash' => const [Color(0xFF3A2F1C), Color(0xFF120E08)],
      _ => const [Color(0xFF262B36), Color(0xFF0E1015)],
    };
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _showAccountActions(context, ref, account),
        child: Ink(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: finish,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    account.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Text(
                  Money.format(balance),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w300,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: SizedBox(
                height: 4,
                child: Stack(
                  children: [
                    const Positioned.fill(
                      child: ColoredBox(color: Color(0x26FFFFFF)),
                    ),
                    FractionallySizedBox(
                      widthFactor: share,
                      child: const ColoredBox(color: Color(0xD9FFFFFF)),
                    ),
                  ],
                ),
              ),
            ),
            if (account.currency != 'INR')
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  account.currency,
                  style: const TextStyle(
                    color: Color(0x99FFFFFF),
                    fontSize: 11,
                  ),
                ),
              ),
          ],
        ),
        ),
        ),
      ),
    );
  }
}

/// What you owe, read from the liabilities table rather than from the chart of
/// accounts, so the figure here and the one on the Liabilities screen cannot
/// drift apart.
class _LiabilityCard extends StatelessWidget {
  const _LiabilityCard({required this.liabilities});

  final List<Liability> liabilities;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    var total = Decimal.zero;
    for (final l in liabilities) {
      total += l.principal;
    }
    final sorted = [...liabilities]
      ..sort((a, b) => b.principal.compareTo(a.principal));

    return GlassCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: context.colors.expense.withValues(alpha: 0.14),
                ),
                child: Icon(
                  Icons.credit_card_outlined,
                  size: 16,
                  color: context.colors.expense,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: InfoHint.titled(
                  Text(
                    'Cards & loans',
                    style: text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  'liabilities',
                ),
              ),
              Text(
                Money.format(total),
                style: text.titleSmall?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: context.colors.expense,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final l in sorted)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.name, style: text.bodyMedium),
                        Text(
                          '${l.kind == LiabilityKind.creditCard ? 'Credit card' : 'Loan'}'
                          ' · ${l.aprPct}% APR',
                          style: text.bodySmall?.copyWith(color: muted),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    Money.format(l.principal),
                    style: text.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: context.colors.expense,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
