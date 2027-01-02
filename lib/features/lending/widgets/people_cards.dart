import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/help/info_hint.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/semantic_colors.dart';
import '../../../core/utils/money_format.dart';
import '../../../presentation/glass_card.dart';
import '../../home/home_palette.dart';
import '../../reports/providers/dashboard_providers.dart';
import '../split_providers.dart';

/// "Ravi, Priya and 2 more".
String namesLine(List<PersonBalance> people) {
  final names = [for (final p in people.take(2)) p.account.name];
  final more = people.length - names.length;
  if (more > 0) return '${names.join(', ')} and $more more';
  return names.join(' and ');
}

/// What one person owes, in words: what is left, settled, or paid too much
/// (possible only when a bill is reduced after they paid).
String owedLine(Decimal balance) => balance > Decimal.zero
    ? 'To get back'
    : balance < Decimal.zero
    ? 'Paid you extra'
    : 'All settled';

/// A person's row: who, what it means, and how much.
class PersonRow extends ConsumerWidget {
  const PersonRow(this.person, {super.key});
  final PersonBalance person;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ghost = ref.watch(ghostModeProvider);
    final scheme = Theme.of(context).colorScheme;
    final a = person.account;
    return LedgerLine(
      key: ValueKey('person-${a.id}'),
      leading: CircleAvatar(
        backgroundColor: scheme.surfaceContainerHighest,
        foregroundColor: scheme.onSurface,
        // The name beside it says the same, larger.
        child: Text(
          a.name.characters.first.toUpperCase(),
          textScaler: TextScaler.noScaling,
        ),
      ),
      title: a.name,
      subtitle: owedLine(person.balance),
      amount: ghost ? '••••' : Money.format(person.balance.abs()),
      faint: person.balance == Decimal.zero,
      onTap: () => context.push('${Routes.person}?id=${a.id}'),
    );
  }
}

/// A tappable line with an amount at its end. The amount shrinks to fit its
/// share of the row, so neither it nor the name is pushed off at large text
/// sizes (a ListTile fails to lay out there).
class LedgerLine extends StatelessWidget {
  const LedgerLine({
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.onTap,
    this.leading,
    this.faint = false,
    super.key,
  });

  final Widget? leading;
  final String title;
  final String subtitle;
  final String amount;
  final bool faint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Row(
          children: [
            if (leading != null) ...[
              ExcludeSemantics(child: leading),
              const SizedBox(width: AppSpacing.md),
            ],
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodyLarge,
                  ),
                  Text(subtitle, style: text.bodySmall?.copyWith(color: muted)),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              flex: 2,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  amount,
                  style: text.titleSmall?.copyWith(
                    color: faint ? muted : null,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The Accounts screen's way in: what people owe you, apart from the cash you
/// hold. Always shown, so lending can be found before anyone owes anything.
class PeopleCard extends ConsumerWidget {
  const PeopleCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final people = ref.watch(peopleProvider) ?? const <PersonBalance>[];
    final owing = [
      for (final p in people)
        if (p.balance > Decimal.zero) p,
    ];
    final ghost = ref.watch(ghostModeProvider);
    final text = Theme.of(context).textTheme;
    return GlassCard(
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
                child: Icon(
                  Icons.handshake_outlined,
                  size: 16,
                  color: context.colors.info,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                flex: 3,
                child: InfoHint.titled(
                  Text(
                    'People who owe you',
                    style: text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  'accounts.receivable',
                ),
              ),
              Expanded(
                flex: 2,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    ghost ? '••••' : Money.format(ref.watch(toGetBackProvider)),
                    style: text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            owing.isEmpty
                ? 'Lent someone money, or paid a bill for friends? Record it '
                      'here so it is not counted as your spending.'
                : namesLine(owing),
            style: text.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton(
            key: const ValueKey('open-people'),
            onPressed: () => context.push(Routes.people),
            child: Text(
              people.isEmpty ? 'Lend or split a bill' : 'See everyone',
            ),
          ),
        ],
      ),
    );
  }
}

/// Home's reminder of what is still to come back. Nothing at all when nobody
/// owes anything.
class ToGetBackCard extends ConsumerWidget {
  const ToGetBackCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final owing = [
      for (final p in ref.watch(peopleProvider) ?? const <PersonBalance>[])
        if (p.balance > Decimal.zero) p,
    ];
    if (owing.isEmpty) return const SizedBox.shrink();
    final ghost = ref.watch(ghostModeProvider);
    final total = ref.watch(toGetBackProvider);
    final text = Theme.of(context).textTheme;
    final p = HomePalette.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Semantics(
        button: true,
        label: ghost
            ? 'To get back, hidden'
            : 'To get back, ${Money.toWords(total)}, from ${namesLine(owing)}',
        excludeSemantics: true,
        child: GestureDetector(
          key: const ValueKey('home-to-get-back'),
          behavior: HitTestBehavior.opaque,
          onTap: () => context.go(Routes.people),
          child: HomeGroup(
            child: Row(
              children: [
                Icon(Icons.handshake_outlined, color: p.ink),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('To get back', style: text.titleMedium),
                      Text(
                        namesLine(owing),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodySmall?.copyWith(color: p.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      ghost ? '••••' : Money.format(total),
                      style: text.titleLarge,
                    ),
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: p.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
