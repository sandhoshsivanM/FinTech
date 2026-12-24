import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:khazana_domain/services/portfolio_analytics.dart';
import 'package:khazana_domain/services/tax_harvest.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/semantic_colors.dart';
import '../../../core/utils/money_format.dart';
import '../../../presentation/glass_card.dart';
import '../providers/investment_providers.dart';

/// Tax-harvesting ideas, the twin of the web Tax centre's card: losses that
/// could be booked, the year's tax-free long-term equity gains, and gains
/// about to turn long term. Fed open lots, so each lot keeps its own date.
class HarvestIdeasCard extends ConsumerWidget {
  const HarvestIdeasCard({required this.snap, this.now, super.key});

  final PortfolioSnapshot snap;

  /// Fixed in tests; the device clock otherwise.
  final DateTime? now;

  static String _ymd(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final engine = ref.watch(taxRuleEngineProvider).valueOrNull;
    if (engine == null) return const SizedBox.shrink();
    final rules = {
      for (final e in engine.rules.rules.entries)
        e.key: HarvestRule(
          stcgRate: e.value.stcgRate,
          ltcgRate: e.value.ltcgRate,
          ltcgThresholdMonths: e.value.ltcgThresholdMonths,
          ltcgExemption: e.value.ltcgExemptionInr,
        ),
    };
    final dateFmt = DateFormat('d MMM y');
    final positions = [
      for (final p in snap.positions)
        if (p.price != null)
          for (final l in p.lots)
            HarvestPosition(
              id: l.tradeId,
              label: p.lots.length > 1
                  ? '${p.instrument.name} (${dateFmt.format(l.tradeDate)})'
                  : p.instrument.name,
              assetType: p.instrument.kind.key,
              bought: _ymd(l.tradeDate),
              invested: l.costBasis,
              current: l.quantity * p.price!,
            ),
    ];
    final h = harvestHints(positions, _ymd(now ?? DateTime.now()), rules);

    final text = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final bold = text.bodyMedium?.copyWith(fontWeight: FontWeight.w600);
    final soft = text.bodyMedium?.copyWith(color: muted);

    Widget row(String left, String right, {Color? color}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              left,
              style: soft,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(right, style: text.bodyMedium?.copyWith(color: color)),
        ],
      ),
    );

    final st = h.shortTermLoss, lt = h.longTermLoss;
    final lossParts = [
      if (st > Decimal.zero) '${Money.format(st)} short-term',
      if (lt > Decimal.zero) '${Money.format(lt)} long-term',
    ];

    return GlassCard(
      key: const Key('harvest-ideas'),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Harvesting ideas', style: text.titleMedium),
          Text(
            'What selling now, or a little later, would do to this year’s bill',
            style: text.bodySmall?.copyWith(color: muted),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (h.isEmpty)
            Text(
              'Nothing to suggest today: no losses to book, no tax-free gains '
              'waiting and nothing about to turn long term.',
              style: soft,
            ),
          for (final e in h.exempt) ...[
            Text(
              'Book up to ${Money.format(e.bookable)} of long-term gains '
              'tax-free.',
              style: bold,
            ),
            Text(
              'The year’s ${Money.format(e.allowance)} exemption covers '
              'long-term equity gains. Selling and buying back resets your '
              'cost. Count long-term gains already booked this year first.',
              style: soft,
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          if (h.losses.isNotEmpty) ...[
            Text(
              '${lossParts.join(' and ')} losses could be booked.',
              style: bold,
            ),
            Text(
              'A short-term loss offsets any capital gain; a long-term loss '
              'only long-term gains. Unused losses carry forward eight years '
              'if you file on time.',
              style: soft,
            ),
            for (final l in h.losses.take(5))
              row(
                '${l.label} · '
                    '${l.term == HarvestTerm.shortTerm ? 'short' : 'long'} term',
                '−${Money.format(l.loss)}',
                color: context.colors.expense,
              ),
            if (h.losses.length > 5)
              Text('and ${h.losses.length - 5} more', style: soft),
            const SizedBox(height: AppSpacing.sm),
          ],
          if (h.soon.isNotEmpty) ...[
            Text(
              'Waiting could lower the tax on ${h.soon.length} '
              'lot${h.soon.length == 1 ? '' : 's'}.',
              style: bold,
            ),
            for (final s in h.soon)
              row(
                '${s.label} · long term in ${s.days} '
                    'day${s.days == 1 ? '' : 's'}',
                '${s.taxNow == null ? 'slab now' : '${Money.format(s.taxNow!)} now'}'
                    ' · '
                    '${s.taxLater == null ? 'slab later' : '${Money.format(s.taxLater!)} later'}',
              ),
            const SizedBox(height: AppSpacing.sm),
          ],
          Text(
            'Ideas, not advice: estimates before surcharge and cess, ignoring '
            'gains already booked this year. Check with a tax adviser before '
            'you sell.',
            style: text.bodySmall?.copyWith(color: muted),
          ),
        ],
      ),
    );
  }
}
