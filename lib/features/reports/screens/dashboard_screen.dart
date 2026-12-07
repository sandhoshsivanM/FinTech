import '../../../core/help/info_hint.dart';
import '../../../presentation/striped_bar.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import '../../../presentation/zentra_kit.dart';

import '../../../core/theme/semantic_colors.dart';

import '../../../design_system/components/khazana_cards.dart';
import '../../../design_system/tokens/khazana_colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/money_format.dart';
import '../../../presentation/charts/donut_chart.dart';
import 'package:khazana_domain/entities/goal.dart';
import '../../goals/providers/goal_providers.dart';
import '../../../presentation/asset_group_colors.dart';
import 'package:khazana_domain/entities/asset_group.dart';
import '../../budget/providers/budget_providers.dart';
import 'package:khazana_domain/entities/investment_totals.dart';
import 'package:khazana_domain/entities/net_worth_snapshot.dart';
import 'package:khazana_domain/entities/recurring_rule.dart';
import 'package:khazana_domain/entities/transaction.dart';
import 'package:khazana_domain/services/financial_health.dart';
import 'package:khazana_domain/services/narrative_engine.dart';
import 'package:khazana_domain/services/net_worth_calculator.dart';
import 'package:khazana_domain/services/savings_guard.dart';
import 'package:khazana_domain/services/monthly_cash_flow.dart';
import '../../../presentation/charts/area_chart.dart';
import '../../../presentation/charts/bar_chart.dart';
import '../../../presentation/charts/gauge_chart.dart';
import '../../../presentation/data_gate.dart';
import '../../../presentation/glass_card.dart';
import '../../../presentation/onboarding_banner.dart';
import '../../../presentation/stat_tile.dart';
import '../../../presentation/tour_overlay.dart';
import '../../investments/providers/portfolio_providers.dart';
import '../../liabilities/providers/liability_providers.dart';
import '../../transactions/providers/category_providers.dart';
import '../../transactions/providers/recurring_providers.dart';
import '../../transactions/providers/transaction_providers.dart';
import '../providers/dashboard_providers.dart';
import '../../home/home_section.dart';
import '../../../presentation/app_shell.dart' show isDesktopPlatform;

// ---------------------------------------------------------------------------
// Screen root
// ---------------------------------------------------------------------------

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Transparent so the global AppBackground gradient shows through.
      backgroundColor: Colors.transparent,
      body: const SafeArea(child: DataGate(child: _DashboardBody())),
    );
  }
}

// ---------------------------------------------------------------------------
// Body — error / loading guards then the full scrollable layout
// ---------------------------------------------------------------------------

class _DashboardBody extends ConsumerStatefulWidget {
  const _DashboardBody();

  @override
  ConsumerState<_DashboardBody> createState() => _DashboardBodyState();
}

class _DashboardBodyState extends ConsumerState<_DashboardBody> {
  @override
  Widget build(BuildContext context) {
    // Materialize any due recurring transactions once the DB is ready (PRD §14).
    ref.watch(recurringProcessorProvider);
    // Capture today's net-worth snapshot for real trend history.
    ref.watch(snapshotCaptureProvider);

    final txnState = ref.watch(transactionListProvider);
    if (txnState is TransactionError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, color: context.colors.expense),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Could not load data: ${txnState.message}',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    final data = ref.watch(netWorthProvider);
    final window = ref.watch(selectedWindowProvider);

    if (data == null) {
      // Cold open: show the last stored snapshot rather than a spinner, and
      // label it. A number marked "as of yesterday" is useful; the same number
      // presented as live is the dishonesty this whole change removes.
      final cached = ref.watch(cachedNetWorthProvider);
      if (cached == null) {
        return const Center(child: CircularProgressIndicator());
      }
      return _ColdOpenPlaceholder(snapshot: cached);
    }

    final rest = <Widget>[
      // 2. Net-worth hero card.
      _NetWorthHeroCard(data: data),
      const SizedBox(height: AppSpacing.md),

      // 3. 2x2 stat tiles.
      _StatTilesGrid(summary: data.summary),
      const SizedBox(height: AppSpacing.md),

      // 4. Health score, then the single insight. Both sit above the trend
      //    chart: they answer "how am I doing" in one glance, which is what
      //    the first screenful is for. The trend is the second look.
      const _FinancialHealthCard(),
      const SizedBox(height: AppSpacing.md),

      const _InsightsCard(),
      const SizedBox(height: AppSpacing.md),

      // 4b. Window selector + net-worth trend, full width. The trend is the
      //     one series whose shape needs the whole width to be readable.
      _WindowSelector(
        selected: window,
        onChanged: (w) => ref.read(selectedWindowProvider.notifier).state = w,
      ),
      const SizedBox(height: AppSpacing.sm),
      _TrendChart(series: ref.watch(dashboardTrendProvider)),
      const SizedBox(height: AppSpacing.md),

      // 4c. The grid. Every widget here is a CHART — a donut, a dial, a ring,
      //     a bar series — because a dashboard's job is to be read at a
      //     glance, and a ranked list of amounts has to be read line by line.
      //     Two columns on a wide window so several are visible at once,
      //     which is the difference between a dashboard and a long scroll.
      const _Masonry(
        children: [
          _CashFlowCard(),
          _TopSpendCard(),
          _BudgetPulseCard(),
          _SavingsGuardCard(),
          _AllocationMiniCard(),
          _GoalsCard(),
          _UpcomingBillsSection(),
        ],
      ),

      // 5. (Removed) A `Wrap` of ten ActionChips used to sit here, because
      //    the five tab slots could not reach the rest of the app. It wrapped
      //    3-3-3-1 with a ragged right edge and an orphaned last chip, gave
      //    every destination identical visual weight, and cost half the first
      //    screen. The More tab now carries all of it, grouped under the same
      //    headings the web sidebar uses.

      // 6. (Moved) Recent transactions now lead the page, inside
      //    HomeSheetContent as "Latest transactions".
    ];

    // One scrolling column on every platform: the Zentra home is a flat page
    // of cards on the canvas, not a header with a sheet over it.
    final canvas = Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkCanvas
        : AppColors.lightCanvas;
    final list = ListView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        isDesktopPlatform ? 96 : 120,
      ),
      children: [
        const TourLauncher(),
        const OnboardingBanner(),
        const SizedBox(height: AppSpacing.sm),
        const HomeHeader(),
        const HomeSheetContent(),
        ...rest,
      ],
    );
    // The pinned header is opaque; a short fade under it stops content being
    // sliced mid-glyph as it scrolls beneath.
    return Stack(
      children: [
        Positioned.fill(child: list),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 18,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [canvas, canvas.withValues(alpha: 0)],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// What the Dashboard shows for the moment before the live figures resolve.
class _ColdOpenPlaceholder extends ConsumerWidget {
  const _ColdOpenPlaceholder({required this.snapshot});
  final NetWorthSnapshot snapshot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ghost = ref.watch(ghostModeProvider);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final days = DateTime.now().difference(snapshot.date).inDays;

    return ListView(
      // Bottom pad clears the navigation bar. With a symmetric vertical pad the
      // final card ran underneath it and looked clipped.
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        96,
      ),
      children: [
        const _GreetingHeader(),
        const SizedBox(height: AppSpacing.md),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Net worth',
                style: text.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                ghost ? '••••••' : Money.format(snapshot.netWorth),
                style: text.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  SizedBox(
                    width: 12,
                    height: 12,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    days <= 0
                        ? 'As of earlier today · updating'
                        : 'As of ${days == 1 ? 'yesterday' : '$days days ago'} · updating',
                    style: text.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Quick links to features not on the bottom nav.
// ---------------------------------------------------------------------------

// ---------------------------------------------------------------------------
// 1. Greeting header
// ---------------------------------------------------------------------------

class _GreetingHeader extends StatelessWidget {
  const _GreetingHeader();

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              Text(
                _greeting(),
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: AppColors.lightOnSurface,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
            ],
          ),
        ),
        // Profile / notification icon button (min 48dp touch target).
        SizedBox(
          width: AppSpacing.minTouchTarget,
          height: AppSpacing.minTouchTarget,
          child: Tooltip(
            message: 'Settings',
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadii.pill),
              onTap: () => context.go(Routes.settings),
              child: Center(
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: context.colors.accent.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: context.colors.accent.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Icon(
                    Icons.person_outline,
                    color: context.colors.accent,
                    size: 20,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 2. Net-worth hero card
// ---------------------------------------------------------------------------

class _NetWorthHeroCard extends ConsumerWidget {
  const _NetWorthHeroCard({required this.data});
  final DashboardData data;

  /// Month-over-month change = income − expense for the current window.
  String _changeLabel(DashboardData data) {
    final net = data.summary.net;
    final income = data.summary.income;
    final sign = net >= Decimal.zero ? '+' : '';
    if (income == Decimal.zero) {
      return '$sign${Money.format(net)} this period';
    }
    // Savings rate as a percentage proxy for MoM change readability.
    final pct = (net.toDouble() / income.toDouble() * 100).toStringAsFixed(1);
    return '$sign${Money.format(net)} ($pct%) this period';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ghost = ref.watch(ghostModeProvider);
    // What you own minus what you owe. `data.total` is cash flow alone and was
    // being shown here under the words "NET WORTH" — see [trueNetWorthProvider].
    final netWorth = ref.watch(trueNetWorthProvider);

    final changeLabel = _changeLabel(data);
    final netPositive = data.summary.net >= Decimal.zero;

    return Semantics(
      label: ghost
          ? 'Net worth hidden. Tap eye icon to reveal.'
          : netWorth == null
          ? 'Net worth still loading'
          : 'Total net worth ${Money.toWords(netWorth)}',
      child: SizedBox(
        width: double.infinity,
        child: GlassCard(
          child: ExcludeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Label row + ghost-mode toggle.
                Row(
                  children: [
                    Icon(
                      Icons.account_balance_wallet_outlined,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      size: 16,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      'Net worth',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const InfoHint('dashboard.netWorth'),
                    const Spacer(),
                    // Eye toggle — ghost mode.
                    SizedBox(
                      width: AppSpacing.minTouchTarget,
                      height: AppSpacing.minTouchTarget,
                      child: Semantics(
                        button: true,
                        label: ghost ? 'Show amounts' : 'Hide amounts',
                        child: ExcludeSemantics(
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            visualDensity: VisualDensity.compact,
                            icon: Icon(
                              ghost
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                              size: 20,
                            ),
                            tooltip: ghost ? 'Show amounts' : 'Hide amounts',
                            onPressed: () =>
                                ref.read(ghostModeProvider.notifier).toggle(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),

                // Big value. An em-dash while the portfolio and liabilities load:
                // showing the cash figure first and correcting it a frame later
                // reads as money appearing, not as a screen finishing loading.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    ghost
                        ? '••••••'
                        : netWorth == null
                        ? '—'
                        : Money.format(netWorth),
                    style: const TextStyle(
                      fontSize: 38,
                      fontWeight: FontWeight.w300,
                      letterSpacing: -1,
                      height: 1.0,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'What you own minus what you owe',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 11.5,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),

                // Change line.
                Row(
                  children: [
                    Icon(
                      netPositive
                          ? Icons.arrow_upward_rounded
                          : Icons.arrow_downward_rounded,
                      color: netPositive
                          ? context.colors.income
                          : context.colors.expense,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        ghost ? '••••••' : changeLabel,
                        style: TextStyle(
                          color: netPositive
                              ? context.colors.income
                              : context.colors.expense,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 3. 2x2 stat tiles grid
// ---------------------------------------------------------------------------

class _StatTilesGrid extends ConsumerWidget {
  const _StatTilesGrid({required this.summary});
  final WindowSummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ghost = ref.watch(ghostModeProvider);

    // Investments — from the one place the portfolio is valued, so this tile
    // and the Investments screen cannot disagree.
    final totals = ref.watch(investmentTotalsProvider);
    final investments = totals.whenData((t) => t.marketValue);

    // Liabilities — sum of principals.
    final liabilitiesAsync = ref.watch(liabilityListProvider);
    final liabilities = liabilitiesAsync.whenData(
      (list) => list.fold<Decimal>(Decimal.zero, (s, l) => s + l.principal),
    );

    // Net cash = lifetime cash flow (income − expense across all txns).
    // For the window summary this is summary.net (or we use the whole-vault
    // total from netWorthProvider, but summary is passed in here).
    // We compute net cash (window) directly from summary.
    final netCash = summary.income - summary.expense;

    // Monthly savings rate as a plain double (avoids Rational arithmetic).
    final savingsRate = summary.income == Decimal.zero
        ? 0.0
        : (summary.income - summary.expense).toDouble() /
              summary.income.toDouble() *
              100.0;

    final rate = savingsRate.clamp(-999.0, 999.0);
    final rateColor = rate >= 0
        ? context.colors.income
        : context.colors.expense;

    return Column(
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: StatTile(
                  label: 'Net Cash',
                  term: 'cash',
                  value: Money.format(netCash),
                  semanticValue: Money.toWords(netCash),
                  icon: Icons.account_balance_wallet_outlined,
                  iconColor: context.colors.info,
                  ghost: ghost,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _AsyncMoneyTile(
                  label: 'Investments',
                  term: 'investments',
                  amount: investments,
                  icon: Icons.trending_up_rounded,
                  iconColor: context.colors.income,
                  ghost: ghost,
                  // How current this number is. Mutual-fund NAVs lag a day and
                  // manually entered prices can be weeks old; a portfolio value
                  // with no date implies a precision it does not have.
                  footer: _pricingFooter(totals.valueOrNull),
                  onTap: () => context.go(Routes.investments),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _AsyncMoneyTile(
                  label: 'Liabilities',
                  term: 'liabilities',
                  amount: liabilities,
                  icon: Icons.credit_card_outlined,
                  iconColor: context.colors.expense,
                  ghost: ghost,
                  onTap: () => context.go(Routes.liabilities),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: StatTile(
                  label: 'Savings Rate',
                  term: 'savingsRate',
                  value: '${rate.toStringAsFixed(1)}%',
                  semanticValue: '${rate.toStringAsFixed(1)} percent',
                  icon: Icons.savings_outlined,
                  iconColor: rateColor,
                  valueColor: rateColor,
                  ghost: ghost,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// How current the portfolio value is, or null when there is nothing to date.
String? _pricingFooter(InvestmentTotals? t) {
  if (t == null || t.isEmpty) return null;
  if (t.unpricedCount > 0) {
    final n = t.unpricedCount;
    return '$n holding${n == 1 ? '' : 's'} at cost';
  }
  final at = t.lastPricedAt;
  if (at == null) return 'No prices recorded';
  final days = DateTime.now().difference(at).inDays;
  if (days <= 0) return 'Priced today';
  if (days == 1) return 'Priced yesterday';
  return 'Priced $days days ago';
}

class _AsyncMoneyTile extends StatelessWidget {
  const _AsyncMoneyTile({
    required this.label,
    required this.amount,
    required this.icon,
    required this.iconColor,
    required this.ghost,
    this.term,
    this.footer,
    this.onTap,
  });

  final String label;
  final String? term;
  final AsyncValue<Decimal> amount;
  final IconData icon;
  final Color iconColor;
  final bool ghost;
  final String? footer;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    // Loading and error both render zero rather than a spinner: these tiles sit
    // in a fixed 2x2 grid, and swapping a spinner in and out reflows the whole
    // grid on every stream tick.
    final value = amount.valueOrNull ?? Decimal.zero;
    return StatTile(
      label: label,
      term: term,
      value: Money.format(value),
      semanticValue: Money.toWords(value),
      icon: icon,
      iconColor: iconColor,
      ghost: ghost,
      footer: footer,
      onTap: onTap,
    );
  }
}

// ---------------------------------------------------------------------------
// 4. Window selector
// ---------------------------------------------------------------------------

class _WindowSelector extends StatelessWidget {
  const _WindowSelector({required this.selected, required this.onChanged});
  final TimeWindow selected;
  final ValueChanged<TimeWindow> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<TimeWindow>(
      showSelectedIcon: false,
      segments: [
        for (final w in TimeWindow.values)
          ButtonSegment(value: w, label: Text(w.label)),
      ],
      selected: {selected},
      onSelectionChanged: (s) => onChanged(s.first),
    );
  }
}

// ---------------------------------------------------------------------------
// Trend chart (preserved from original, wrapped in GlassCard)
// ---------------------------------------------------------------------------

class _TrendChart extends StatelessWidget {
  const _TrendChart({required this.series});
  final List<NetWorthPoint> series;

  @override
  Widget build(BuildContext context) {
    // Downsample to ~60 points. Beyond that the extra vertices are sub-pixel
    // and cost paint time for nothing.
    final raw = series.map((p) => p.value.toDouble()).toList();
    final step = raw.isEmpty
        ? 1
        : (raw.length / 60).ceil().clamp(1, raw.length);
    final pts = <double>[for (var i = 0; i < raw.length; i += step) raw[i]];
    if (pts.isNotEmpty && pts.last != raw.last) pts.add(raw.last);

    return GlassCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: AreaChart(
        values: pts,
        height: 150,
        formatValue: (v) => Money.format(Decimal.parse(v.toStringAsFixed(2))),
        emptyLabel: 'Your net worth trend will appear here',
        semanticLabel: series.isEmpty
            ? null
            : 'Net worth trend over the selected period, '
                  'ending at ${Money.toWords(series.last.value)}',
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 6. Upcoming bills section
// ---------------------------------------------------------------------------

class _UpcomingBillsSection extends ConsumerWidget {
  const _UpcomingBillsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ghost = ref.watch(ghostModeProvider);
    final recurringAsync = ref.watch(recurringListProvider);

    final rules = recurringAsync.valueOrNull ?? <RecurringRule>[];
    // Sort by nextRun ascending, take soonest 4.
    final sorted = [...rules]..sort((a, b) => a.nextRun.compareTo(b.nextRun));
    final slice = sorted.take(4).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(
          title: 'Upcoming Bills',
          help: 'dashboard.upcomingBills',
          actionLabel: 'See all',
          onAction: () => context.go(Routes.recurring),
        ),
        const SizedBox(height: AppSpacing.sm),
        GlassCard(
          padding: EdgeInsets.zero,
          child: slice.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(AppSpacing.lg),
                  child: Center(
                    child: Text(
                      'No upcoming bills',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                )
              : Column(
                  children: [
                    for (var i = 0; i < slice.length; i++) ...[
                      _BillRow(rule: slice[i], ghost: ghost),
                      if (i < slice.length - 1)
                        const Divider(height: 1, indent: 60, endIndent: 16),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}

class _BillRow extends StatelessWidget {
  const _BillRow({required this.rule, required this.ghost});
  final RecurringRule rule;
  final bool ghost;

  static String _formatDate(DateTime d) {
    const months = [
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
    return '${d.day} ${months[d.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    final isIncome = rule.type == TxnType.income;
    final color = isIncome ? context.colors.income : context.colors.expense;
    final name = rule.merchant ?? (isIncome ? 'Income' : 'Bill');
    final dueStr = _formatDate(rule.nextRun);

    // Days until due.
    final daysUntil = rule.nextRun.difference(DateTime.now()).inDays;
    final dueLabel = daysUntil == 0
        ? 'Today'
        : daysUntil == 1
        ? 'Tomorrow'
        : 'Due $dueStr';

    return Semantics(
      label: ghost
          ? '$name due $dueStr, amount hidden'
          : '$name due $dueStr, ${Money.toWords(rule.amount)}',
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: 10,
          ),
          child: Row(
            children: [
              // Icon badge.
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isIncome
                      ? Icons.payments_outlined
                      : Icons.receipt_long_outlined,
                  color: color,
                  size: 18,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              // Name + due date.
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      dueLabel,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: daysUntil <= 2
                            ? context.colors.budgetWarn
                            : Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              // Amount.
              Text(
                ghost ? '••••••' : Money.format(rule.amount),
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w500,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared section header helper
// ---------------------------------------------------------------------------

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onAction,
    this.help,
  });

  final String? help;
  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: help == null
              ? Text(
                  title,
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w500),
                )
              : InfoHint.titled(
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  help!,
                ),
        ),
        // 48dp minimum touch target.
        SizedBox(
          height: AppSpacing.minTouchTarget,
          child: TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              minimumSize: const Size(0, AppSpacing.minTouchTarget),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              actionLabel,
              style: TextStyle(
                color: context.colors.info,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Financial health score
// ---------------------------------------------------------------------------

class _FinancialHealthCard extends ConsumerWidget {
  const _FinancialHealthCard();

  static Color _band(SemanticColors c, double frac) => frac >= 0.7
      ? c.income
      : frac >= 0.4
      ? c.budgetWarn
      : c.expense;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final h = ref.watch(financialHealthProvider);
    if (h == null) return const SizedBox.shrink();
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.color?.withValues(alpha: 0.65);
    final score = h.score;

    return GlassCard(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.card),
        onTap: () => context.go(Routes.score),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: InfoHint.titled(
                    Text(
                      'Financial Health',
                      style: text.titleMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    'dashboard.financialHealth',
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: Theme.of(context).colorScheme.outline,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Smaller than the Score screen's: net worth is this screen's
                // hero, and two competing hero figures read as neither.
                ScoreRing(
                  value: score?.toDouble(),
                  size: 120,
                  label: h.grade ?? 'Not yet scored',
                  weakBelow: 40,
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    children: [
                      for (final c in h.categories)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: _CategoryBar(category: c, muted: muted),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            if (h.isPartial) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Based on ${h.trackedCategoryCount} of '
                '${h.categories.length} areas.',
                style: text.labelSmall?.copyWith(color: muted),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            Text(
              h.summary,
              style: text.bodySmall?.copyWith(
                color: muted,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One category row: a filled bar with points, or a grey bar labelled
/// "Not yet tracked" and carrying no number at all.
///
/// The absence of a number is the point. An untracked category rendered as
/// "0/25" tells the user they scored nothing, when what actually happened is
/// that the app has nothing to score.
class _CategoryBar extends StatelessWidget {
  const _CategoryBar({required this.category, required this.muted});

  final HealthCategory category;
  final Color? muted;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final fraction = category.fraction;
    final tracked = fraction != null;

    return Semantics(
      label: tracked
          ? '${category.label} '
                '${category.score!.round()} of ${category.weight.toInt()}'
          : '${category.label} not yet tracked',
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(category.label, style: text.labelMedium)),
                Text(
                  tracked
                      ? '${category.score!.round()}/${category.weight.toInt()}'
                      : 'Not yet tracked',
                  style: text.labelSmall?.copyWith(color: muted),
                ),
              ],
            ),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadii.pill),
              child: StripedBar(
                value: fraction ?? 0,
                height: 5,
                color: tracked
                    ? _FinancialHealthCard._band(context.colors, fraction)
                    : Colors.transparent,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              category.detail,
              style: text.labelSmall?.copyWith(color: muted),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Smart insights (local, rule-based)
// ---------------------------------------------------------------------------

/// The Dashboard's single narrative sentence.
///
/// One card, one sentence. The plan is explicit about this, and the reason is
/// that a list of five observations is read as none: the value of an honest
/// insight comes from it being the only thing in the box.
class _InsightsCard extends ConsumerWidget {
  const _InsightsCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final narratives = ref.watch(narrativeProvider);
    // Nothing to say means no card. An "everything looks steady" placeholder is
    // filler, and filler teaches people this box never says anything.
    if (narratives.isEmpty) return const SizedBox.shrink();

    final ghost = ref.watch(ghostModeProvider);
    final narrative = narratives.first;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    final tint = switch (narrative.tone) {
      NarrativeTone.positive => context.colors.income,
      NarrativeTone.caution => context.colors.budgetWarn,
      NarrativeTone.neutral => context.colors.info,
    };

    return GlassCard(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.card),
        onTap: () => context.go(Routes.score),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.auto_awesome, size: 18, color: tint),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: InfoHint.titled(
                    Text(
                      'Insight',
                      style: text.titleMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    'dashboard.insights',
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: scheme.outline,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              // Ghost mode masks the whole sentence rather than the figures
              // inside it: "You saved ••••• of ••••" still leaks the shape of
              // someone's month to a shoulder-surfer.
              ghost ? 'Hidden in ghost mode' : narrative.text,
              style: text.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              kNarrativeDisclaimer,
              style: text.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

/// Income against spending, month by month.
///
/// The dashboard already carried a savings-rate tile, which is the same
/// information reduced to one number for one window — and one number cannot
/// answer the question people actually bring to a dashboard, which is not "what
/// did I spend" but "is that more than usual". Six bars answer it without being
/// read.
class _CashFlowCard extends ConsumerStatefulWidget {
  const _CashFlowCard();

  static const _months = 6;

  @override
  ConsumerState<_CashFlowCard> createState() => _CashFlowCardState();
}

/// The card steps its own six-month window. It was fixed to "the last six
/// months from today", so there was no way to look at an earlier stretch.
class _CashFlowCardState extends ConsumerState<_CashFlowCard> {
  static const _months = _CashFlowCard._months;

  /// Months back from now; 0 is the window ending this month.
  int _back = 0;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(transactionListProvider);
    final text = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    // Nothing at all while loading, rather than an empty chart: six flat bars
    // are a claim about six months, and during load there is no such claim to
    // make.
    if (state is! TransactionData) return const SizedBox.shrink();
    final txns = state.transactions;

    final now = DateTime.now();
    final end = DateTime(now.year, now.month - _back);
    final flows = MonthlyCashFlow.lastMonths(txns, months: _months, now: end);
    final withYear = MonthlyCashFlow.spansYears(flows) || _back > 0;
    final hasAny = flows.any(
      (f) => f.income > Decimal.zero || f.expense > Decimal.zero,
    );

    final saved = flows.fold(Decimal.zero, (s, f) => s + f.net);
    final months = flows.where((f) => f.income > Decimal.zero).length;

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: InfoHint.titled(
                  Text(
                    'Cash flow',
                    style: text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  'dashboard.cashFlow',
                ),
              ),
              _LegendDot(color: context.colors.income, label: 'In'),
              const SizedBox(width: AppSpacing.sm),
              _LegendDot(color: context.colors.expense, label: 'Out'),
              const SizedBox(width: AppSpacing.xs),
              IconButton(
                tooltip: 'Earlier months',
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.chevron_left, size: 20),
                onPressed: () => setState(() => _back += 1),
              ),
              IconButton(
                tooltip: 'Later months',
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.chevron_right, size: 20),
                onPressed: _back == 0 ? null : () => setState(() => _back -= 1),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            hasAny
                ? _back > 0
                      ? '${flows.first.label(withYear: true)} – ${flows.last.label(withYear: true)}: kept ${Money.format(saved)}.'
                      : months == 0
                      ? 'The last $_months months.'
                      : 'Kept ${Money.format(saved)} over the last $_months months.'
                : _back > 0
                ? 'Nothing recorded in these months.'
                : 'Record a few transactions and your months will appear here.',
            style: text.bodySmall?.copyWith(color: muted),
          ),
          const SizedBox(height: AppSpacing.sm),
          BarChart(
            groups: [
              for (final f in flows)
                BarGroup(
                  label: f.label(withYear: withYear),
                  bars: [
                    Bar(
                      label: 'In',
                      value: f.income.toDouble(),
                      color: context.colors.income,
                    ),
                    Bar(
                      label: 'Out',
                      value: f.expense.toDouble(),
                      color: context.colors.expense,
                    ),
                  ],
                ),
            ],
            height: 150,
            formatValue: (v) =>
                Money.format(Decimal.parse(v.toStringAsFixed(2))),
            formatAxis: Money.compact,
            semanticLabel:
                'Monthly income and spending for the last '
                '$_months months',
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// This month's spending as a donut.
///
/// Was a list of categories with a bar each — which is a table wearing a chart
/// costume. A donut answers "what is the shape of my spending" in one look,
/// which a ranked list cannot: a list tells you the order, and the order was
/// never the question.
class _TopSpendCard extends ConsumerWidget {
  const _TopSpendCard();

  /// Beyond six slices a donut becomes a colour wheel nobody can map back to a
  /// legend, so the tail is folded into one honest "Other".
  static const _maxSlices = 6;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(transactionListProvider);
    final categories = ref.watch(categoryListProvider).valueOrNull ?? const [];

    if (state is! TransactionData) return const SizedBox.shrink();

    final now = DateTime.now();
    final names = {for (final c in categories) c.id: c.name};
    final byCategory = <String, Decimal>{};
    for (final t in state.transactions) {
      if (t.type != TxnType.expense) continue;
      if (t.date.year != now.year || t.date.month != now.month) continue;
      byCategory[t.categoryId] =
          (byCategory[t.categoryId] ?? Decimal.zero) + t.amount;
    }

    final rows = byCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final total = rows.fold(Decimal.zero, (s, e) => s + e.value);

    if (rows.isEmpty) {
      return _DashCard(
        title: 'Where it went',
        help: 'dashboard.whereItWent',
        subtitle: 'This month.',
        onTap: () => context.go(Routes.reports),
        child: SizedBox(
          height: 120,
          child: Center(
            child: Text(
              'Nothing spent yet this month.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      );
    }

    // Every category, largest first. DonutChart folds the tail into "Other"
    // and owns expanding it again, so folding here would only turn that row
    // into a dead end.
    final segments = <DonutSegment>[
      for (var i = 0; i < rows.length; i++)
        DonutSegment(
          names[rows[i].key] ?? 'Uncategorised',
          rows[i].value.toDouble(),
          _sliceColors[i % _sliceColors.length],
        ),
    ];

    return _DashCard(
      title: 'Where it went',
      help: 'dashboard.whereItWent',
      subtitle: 'This month · ${Money.format(total)}',
      onTap: () => context.go(Routes.reports),
      child: DonutChart(
        segments: segments,
        size: 140,
        strokeWidth: 20,
        maxSlices: _maxSlices,
        otherLabel: 'Other',
        centerText: Money.compact(total.toDouble()),
        centerSub: 'spent',
        formatValue: (v) => Money.format(Decimal.parse(v.toStringAsFixed(2))),
      ),
    );
  }
}

/// Categorical slice colours.
///
/// Not the asset-group palette: that one is checked for separation in ITS
/// adjacency order, and borrowing it here would put those guarantees on a
/// different set of neighbours where they have not been verified.
/// Category slices draw from the ONE shared series.
///
/// This used to be a private purple-led list, and `portfolio_analytics.dart`
/// had a second, different one — so the same app showed three unrelated chart
/// palettes and none of them matched the web client. `KhazanaColors.series` is
/// the validated set: emerald leads, gold follows, worst adjacent pair ΔE 8.1
/// under protanopia. Its ORDER is the colourblind-safety mechanism.
const _sliceColors = KhazanaColors.series;

/// Budgets as a row of dials.
///
/// A dial reads as "how full is this" without being measured, which is the only
/// question a budget raises. The list of remaining amounts it replaces made the
/// reader compare numbers against limits in their head, one row at a time.
class _BudgetPulseCard extends ConsumerWidget {
  const _BudgetPulseCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = [...ref.watch(budgetProgressProvider)]
      ..sort((a, b) => b.fraction.compareTo(a.fraction));
    // Budget.categoryId is a uuid; the Budget screen resolves it the same way.
    // Printing the raw id would put a hex string where a category name belongs.
    final names = {
      for (final c in ref.watch(categoryListProvider).valueOrNull ?? const [])
        c.id: c.name,
    };
    final text = Theme.of(context).textTheme;
    final over = progress.where((p) => p.remaining < Decimal.zero).length;

    return _DashCard(
      title: 'Budgets',
      help: 'dashboard.budgets',
      subtitle: progress.isEmpty
          ? 'Set a budget and its dial shows here.'
          : over > 0
          ? '$over over the limit.'
          : 'All within limit.',
      onTap: () => context.go(Routes.budget),
      child: progress.isEmpty
          ? const SizedBox(height: 40)
          : Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.sm,
              children: [
                for (final p in progress.take(4))
                  SizedBox(
                    width: 92,
                    child: Column(
                      children: [
                        GaugeChart(
                          // Percentage used, so every dial is on the same
                          // scale regardless of the limit behind it — four
                          // dials with four different maxima cannot be
                          // compared at a glance, which is the whole point.
                          value: (p.fraction * 100).clamp(0, 100),
                          bands: budgetBands(context.colors),
                          size: 84,
                          strokeWidth: 9,
                          label: '${(p.fraction * 100).round()}%',
                        ),
                        Text(
                          names[p.budget.categoryId] ?? 'Uncategorised',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: text.bodySmall,
                        ),
                        Text(
                          p.remaining < Decimal.zero
                              ? '${Money.compact((-p.remaining).toDouble())} over'
                              : '${Money.compact(p.remaining.toDouble())} left',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.labelSmall?.copyWith(
                            color: p.remaining < Decimal.zero
                                ? context.colors.expense
                                : Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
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

/// "Are you spending your savings?" — this month's spending against this
/// month's income, counting recurring income still due. Mirrors the web
/// SavingsGuardCard.
class _SavingsGuardCard extends ConsumerWidget {
  const _SavingsGuardCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final g = ref.watch(savingsDrawdownProvider);
    final wants = ref.watch(wantsSpendProvider);
    final emisDue = ref.watch(emisDueThisMonthProvider);
    final colors = context.colors;
    final text = Theme.of(context).textTheme;

    final (IconData icon, Color tint, String headline, String detail) =
        switch (g.status) {
      DrawdownStatus.ok => (
          Icons.verified_user_outlined,
          colors.income,
          'On track',
          'This month\'s spending fits inside this month\'s income.',
        ),
      DrawdownStatus.atRisk => (
          Icons.shield_outlined,
          colors.warn,
          Money.format(g.projected),
          'At this pace, that much will come out of savings by month end.',
        ),
      DrawdownStatus.drawing => (
          Icons.warning_amber_rounded,
          colors.expense,
          Money.format(g.drawnSoFar),
          'Already spent beyond this month\'s income.',
        ),
    };

    return _DashCard(
      title: 'Savings this month',
      help: 'dashboard.savingsGuard',
      onTap: () => context.go(Routes.budget),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: tint, size: 22),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  headline,
                  key: ValueKey('savings-guard-${g.status.key}'),
                  style: text.titleLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            detail,
            style: text.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(child: Text('Spent on wants', style: text.bodySmall)),
              Text(Money.format(wants), style: text.bodyMedium),
            ],
          ),
          if (emisDue > Decimal.zero)
            Row(
              key: const ValueKey('savings-guard-emis'),
              children: [
                Expanded(
                    child: Text('EMIs still due this month',
                        style: text.bodySmall)),
                Text(Money.format(emisDue), style: text.bodyMedium),
              ],
            ),
        ],
      ),
    );
  }
}

/// Two balanced columns on a wide window, one on a narrow one.
///
/// The dashboard was a single-column `ListView`, so on a 1400px window every
/// card spanned the full width and you scrolled past them one at a time. That
/// is a scroll of banners, not a dashboard — a dashboard's whole claim is that
/// several things are true at once and you can see them at once.
///
/// Cards alternate left/right rather than being packed by measured height.
/// Height-balanced masonry needs a layout pass before it can place anything,
/// which means the order changes as data loads — cards moving between columns
/// while you read them is worse than a slightly uneven bottom edge.
class _Masonry extends StatelessWidget {
  const _Masonry({required this.children});

  final List<Widget> children;

  /// Below this the two columns would each be too narrow for a donut plus its
  /// legend, so the grid collapses to one.
  static const double _breakpoint = 860;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth < _breakpoint) {
          return Column(
            children: [
              for (final w in children)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: w,
                ),
            ],
          );
        }
        final left = <Widget>[];
        final right = <Widget>[];
        for (var i = 0; i < children.length; i++) {
          (i.isEven ? left : right).add(
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: children[i],
            ),
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Column(children: left)),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: Column(children: right)),
          ],
        );
      },
    );
  }
}

/// Goals as rings.
///
/// A full ring, unlike the 240° health gauge, because a goal genuinely is a
/// proportion of a whole — the amount saved out of the amount needed — and that
/// is exactly what a closed circle encodes.
class _GoalsCard extends ConsumerWidget {
  const _GoalsCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goals = ref.watch(goalListProvider).valueOrNull ?? const [];
    final text = Theme.of(context).textTheme;

    double pct(Goal g) => g.targetAmount <= Decimal.zero
        ? 0
        : (g.currentAmount / g.targetAmount).toDouble().clamp(0.0, 1.0);

    final open = goals.where((g) => !g.isAchieved).toList()
      ..sort((a, b) => pct(b).compareTo(pct(a)));

    return _DashCard(
      title: 'Goals',
      help: 'goals.page',
      subtitle: open.isEmpty
          ? 'Set a goal and its ring shows here.'
          : '${open.length} in progress.',
      onTap: () => context.go(Routes.goals),
      child: open.isEmpty
          ? const SizedBox(height: 40)
          : Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.sm,
              children: [
                for (final g in open.take(4))
                  SizedBox(
                    width: 92,
                    child: Column(
                      children: [
                        DonutChart(
                          segments: [
                            DonutSegment(
                              'Saved',
                              pct(g),
                              context.colors.income,
                            ),
                            DonutSegment(
                              'To go',
                              1 - pct(g),
                              Theme.of(
                                context,
                              ).colorScheme.surfaceContainerHighest,
                            ),
                          ],
                          size: 84,
                          strokeWidth: 9,
                          showLegend: false,
                          centerText: '${(pct(g) * 100).round()}%',
                        ),
                        Text(
                          g.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: text.bodySmall,
                        ),
                        Text(
                          Money.compact(g.currentAmount.toDouble()),
                          style: text.labelSmall?.copyWith(
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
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

/// What the portfolio is made of, without leaving the dashboard.
class _AllocationMiniCard extends ConsumerWidget {
  const _AllocationMiniCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totals = ref.watch(investmentTotalsProvider).valueOrNull;
    if (totals == null || totals.marketValue <= Decimal.zero) {
      return const SizedBox.shrink();
    }

    // Declaration order, never value-sorted. The palette is checked for
    // colourblind separation with the groups adjacent in THIS order;
    // re-sorting by size can put two near-identical hues side by side.
    final segments = <DonutSegment>[
      for (final g in AssetGroup.values)
        if ((totals.valueByGroup[g] ?? Decimal.zero) > Decimal.zero)
          DonutSegment(
            g.label,
            totals.valueByGroup[g]!.toDouble(),
            groupColor(g),
          ),
    ];

    return _DashCard(
      title: 'Allocation',
      help: 'dashboard.allocation',
      subtitle:
          '${totals.positionCount} holding'
          '${totals.positionCount == 1 ? '' : 's'}',
      onTap: () => context.go(Routes.investments),
      child: DonutChart(
        segments: segments,
        size: 140,
        strokeWidth: 20,
        centerText: Money.compact(totals.marketValue.toDouble()),
        centerSub: 'portfolio',
        formatValue: (v) => Money.format(Decimal.parse(v.toStringAsFixed(2))),
      ),
    );
  }
}

/// A card with a heading, a one-line explanation and a tap target.
///
/// Every dashboard widget is a summary of a screen that holds the full version,
/// so each one is a link. Repeating the chrome by hand was how the existing
/// cards drifted into three different heading weights.
class _DashCard extends StatelessWidget {
  const _DashCard({
    required this.title,
    required this.child,
    this.help,
    this.subtitle,
    this.onTap,
  });

  final String? help;
  final String title;
  final Widget child;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    // Delegates to the design-system card so the header/content hairline is the
    // same one the web client draws. This card used to separate its header from
    // its body with nothing but a SizedBox, so the two ran together and each
    // section read as one undifferentiated block. The web card has a full-bleed
    // 1px rule there, and that rule is what makes a dense dashboard scannable.
    return KSectionCard(
      title: title,
      help: help,
      subtitle: subtitle,
      onTap: onTap,
      child: child,
    );
  }
}
