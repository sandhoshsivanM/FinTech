import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:khazana_domain/entities/account.dart';
import 'package:khazana_domain/entities/transfer.dart';

import '../../../core/di/data_providers.dart';
import '../../../core/help/info_hint.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/money_format.dart';
import '../../../presentation/data_gate.dart';
import '../../../presentation/empty_state.dart';
import '../../../presentation/glass_card.dart';
import '../../../presentation/stat_tile.dart';
import '../../accounts/providers/account_providers.dart';
import '../../accounts/providers/transfer_providers.dart';
import '../../reports/providers/dashboard_providers.dart';
import '../split_providers.dart';
import '../widgets/people_cards.dart';
import '../widgets/person_picker.dart';
import 'loan_screen.dart';
import 'split_screen.dart';

AppBar lendingBar(Widget title, {List<Widget>? actions}) => AppBar(
  backgroundColor: Colors.transparent,
  elevation: 0,
  scrolledUnderElevation: 0,
  title: title,
  actions: actions,
);

/// Everyone you lend to, and the total still to get back.
class PeopleScreen extends ConsumerWidget {
  const PeopleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: lendingBar(
        InfoHint.titled(
          const Text('People who owe you'),
          'accounts.receivable',
        ),
      ),
      body: const SafeArea(child: DataGate(child: _PeopleBody())),
    );
  }
}

class _PeopleBody extends ConsumerWidget {
  const _PeopleBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final people = ref.watch(peopleProvider);
    if (people == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final actions = Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        FilledButton.icon(
          key: const ValueKey('split-a-bill'),
          onPressed: () => context.push(Routes.splitBill),
          icon: const Icon(Icons.call_split_rounded),
          label: const Text('Split a bill'),
        ),
        OutlinedButton.icon(
          key: const ValueKey('lend'),
          onPressed: () => context.push(Routes.loan),
          icon: const Icon(Icons.handshake_outlined),
          label: const Text('Lend'),
        ),
        TextButton.icon(
          onPressed: () => showAddPerson(context, ref),
          icon: const Icon(Icons.person_add_alt_outlined),
          label: const Text('Add person'),
        ),
      ],
    );
    if (people.isEmpty) {
      return SingleChildScrollView(
        child: EmptyState(
          icon: Icons.handshake_outlined,
          title: 'Nobody owes you anything',
          message:
              'Paid a bill for friends, or lent someone money? Record it here '
              'and Khazana keeps track of what is still to come back. It is '
              'not counted as your spending.',
          action: actions,
        ),
      );
    }
    final total = ref.watch(toGetBackProvider);
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.xl,
      ),
      children: [
        StatTile(
          label: 'To get back',
          value: Money.format(total),
          semanticValue: Money.toWords(total),
          ghost: ref.watch(ghostModeProvider),
          icon: Icons.handshake_outlined,
          emphasise: true,
        ),
        const SizedBox(height: AppSpacing.md),
        actions,
        const SizedBox(height: AppSpacing.md),
        GlassCard(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: Column(children: [for (final p in people) PersonRow(p)]),
          ),
        ),
      ],
    );
  }
}

/// One person: what they owe, and everything that led there.
class PersonScreen extends ConsumerWidget {
  const PersonScreen({required this.personId, super.key});
  final String personId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accounts =
        ref.watch(accountListProvider).valueOrNull ?? const <Account>[];
    final person = accounts.where((a) => a.id == personId).firstOrNull;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: lendingBar(
        Text(person?.name ?? 'Person'),
        actions: [
          if (person != null)
            PopupMenuButton<String>(
              key: const ValueKey('person-menu'),
              onSelected: (v) => v == 'rename'
                  ? _rename(context, ref, person)
                  : _remove(context, ref, person),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'rename', child: Text('Rename')),
                PopupMenuItem(value: 'remove', child: Text('Remove')),
              ],
            ),
        ],
      ),
      body: SafeArea(
        child: DataGate(
          child: person == null
              ? const Center(child: Text('This person is no longer here.'))
              : _PersonBody(person),
        ),
      ),
    );
  }

  Future<void> _rename(BuildContext context, WidgetRef ref, Account a) async {
    final name = await showPersonName(
      context,
      title: 'Rename',
      action: 'Save',
      initial: a.name,
    );
    if (name != null) {
      await ref.read(accountRepositoryProvider).save(a.copyWith(name: name));
    }
  }

  /// Someone with history is hidden, not deleted, and only once settled:
  /// removing them earlier would quietly drop money that is still yours.
  Future<void> _remove(BuildContext context, WidgetRef ref, Account a) async {
    final postings = ref.read(postingListProvider).valueOrNull ?? const [];
    final balance =
        ref.read(accountLedgerProvider).accountBalances([a], postings)[a.id] ??
        Decimal.zero;
    if (balance != Decimal.zero) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('${a.name} is not settled yet'),
          content: const Text(
            'Record what they paid back first, or delete the entries that were '
            'a mistake. Then you can remove them.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }
    final used = postings.any((p) => p.accountId == a.id);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Remove ${a.name}?'),
        content: Text(
          used
              ? 'They are settled, so they leave this list. Past entries stay '
                    'as they are, and adding the same name brings them back.'
              : 'Nothing has been recorded with them yet.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final repo = ref.read(accountRepositoryProvider);
    used
        ? await repo.save(a.copyWith(archived: true))
        : await repo.delete(a.id);
    if (context.mounted) context.pop();
  }
}

class _PersonBody extends ConsumerWidget {
  const _PersonBody(this.person);
  final Account person;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final postings = ref.watch(postingListProvider).valueOrNull ?? const [];
    final balance =
        ref.watch(accountLedgerProvider).accountBalances([
          person,
        ], postings)[person.id] ??
        Decimal.zero;
    final entries = [
      for (final t
          in ref.watch(transferListProvider).valueOrNull ?? const <Transfer>[])
        if (t.fromAccountId == person.id || t.toAccountId == person.id) t,
    ];
    final bills = {
      for (final b
          in ref.watch(splitBillListProvider).valueOrNull ??
              const <SplitBill>[])
        b.id: b,
    };
    final ghost = ref.watch(ghostModeProvider);
    String money(Decimal v) => ghost ? '••••' : Money.format(v);

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.xl,
      ),
      children: [
        StatTile(
          label: owedLine(balance),
          value: Money.format(balance.abs()),
          semanticValue: Money.toWords(balance.abs()),
          ghost: ghost,
          emphasise: true,
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            if (balance > Decimal.zero)
              FilledButton.icon(
                key: const ValueKey('got-back'),
                onPressed: () =>
                    context.push('${Routes.loan}?id=${person.id}&back=1'),
                icon: const Icon(Icons.south_west_rounded),
                label: const Text('Got back'),
              ),
            OutlinedButton.icon(
              onPressed: () => context.push('${Routes.loan}?id=${person.id}'),
              icon: const Icon(Icons.handshake_outlined),
              label: const Text('Lend'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        if (entries.isEmpty)
          Text(
            'Nothing recorded yet.',
            style: Theme.of(context).textTheme.bodyMedium,
          )
        else
          GlassCard(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            child: Material(
              type: MaterialType.transparency,
              child: Column(
                children: [
                  for (final t in entries)
                    _EntryRow(
                      transfer: t,
                      bill: bills[t.splitBillId],
                      paidBack: t.fromAccountId == person.id,
                      money: money,
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _EntryRow extends StatelessWidget {
  const _EntryRow({
    required this.transfer,
    required this.bill,
    required this.paidBack,
    required this.money,
  });
  final Transfer transfer;
  final SplitBill? bill;
  final bool paidBack;
  final String Function(Decimal) money;

  @override
  Widget build(BuildContext context) {
    final b = bill;
    final date = DateFormat('d MMM yyyy').format(transfer.date);
    return LedgerLine(
      title: b != null
          ? b.title
          : paidBack
          ? 'Paid back'
          : 'Lent',
      subtitle: [
        date,
        if (b != null)
          'share of ${money(b.amount)}'
        else if (transfer.note?.isNotEmpty == true)
          transfer.note!,
      ].join(' · '),
      amount: '${paidBack ? '−' : '+'}${money(transfer.amount)}',
      onTap: () => openMoneyWithPeople(context, transfer, b),
    );
  }
}

/// Opens the form a person's entry was made with: the whole bill for a share,
/// the loan form otherwise.
void openMoneyWithPeople(BuildContext context, Transfer t, SplitBill? bill) =>
    bill != null
    ? context.push(Routes.splitBill, extra: SplitArgs(editing: bill))
    : context.push(Routes.loan, extra: LoanArgs(editing: t));
