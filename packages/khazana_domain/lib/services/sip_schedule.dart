import 'package:decimal/decimal.dart';

import '../entities/asset_group.dart';
import '../entities/sip.dart';

/// SIP schedule maths. Mirrors `packages/domain-ts/src/sip.ts`; both suites
/// assert against `test/fixtures/sip_cases.json`.

/// How far back an unanswered instalment still shows as due. Long enough that a
/// month missed while travelling still asks once; short enough that a plan
/// added today does not ask about last year.
const kSipLookbackDays = 35;

/// The step-up month. Indian salaries and SIP top-ups move with the financial
/// year, so the raise lands in April.
const kStepUpMonth = 4;

final _hundred = Decimal.fromInt(100);

int _daysInMonth(int year, int month) => DateTime.utc(year, month + 1, 0).day;

/// The due date in [year]/[month], clamped to the month's last day.
CalendarDate dueDateIn(SipPlan plan, int year, int month) => CalendarDate(
    year, month, plan.dayOfMonth.clamp(1, _daysInMonth(year, month)));

/// Every due date in [from]..[to] (inclusive) on or after the plan's start.
List<CalendarDate> occurrences(
    SipPlan plan, CalendarDate from, CalendarDate to) {
  final start = from < plan.startDate ? plan.startDate : from;
  final out = <CalendarDate>[];
  var y = start.year, m = start.month;
  while (true) {
    final d = dueDateIn(plan, y, m);
    if (d > to) break;
    if (d >= start) out.add(d);
    m++;
    if (m > 12) {
      m = 1;
      y++;
    }
  }
  return out;
}

/// Months between step-ups the screens offer.
const kStepUpEvery = [1, 3, 6, 12];

/// The first due date on or after the plan's start.
CalendarDate firstDue(SipPlan plan) {
  final s = plan.startDate;
  final d = dueDateIn(plan, s.year, s.month);
  if (!(d < s)) return d;
  return s.month == 12
      ? dueDateIn(plan, s.year + 1, 1)
      : dueDateIn(plan, s.year, s.month + 1);
}

/// Step-ups applied by [on].
///
/// Every N months: one on the instalment N, 2N, 3N… months after the first, so
/// a SIP started in December with a yearly step-up rises next December, as the
/// fund house does it. Legacy (no interval): one per April 1st after the start.
int stepUpsBy(SipPlan plan, CalendarDate on) {
  if (plan.stepUpPct <= 0) return 0;
  final every = plan.stepUpEvery;
  if (every != null && every > 0) {
    final a = firstDue(plan);
    var months = (on.year * 12 + on.month) - (a.year * 12 + a.month);
    if (on < dueDateIn(plan, on.year, on.month)) months--;
    return months <= 0 ? 0 : months ~/ every;
  }
  var n = 0;
  for (var y = plan.startDate.year; y <= on.year; y++) {
    final april = CalendarDate(y, kStepUpMonth, 1);
    if (april > plan.startDate && april <= on) n++;
  }
  return n;
}

/// The instalment on [on]: step-ups compounded, held at the cap, rounded to
/// the rupee.
Decimal amountOn(SipPlan plan, CalendarDate on) {
  final base = plan.amount;
  final rawCap = plan.stepUpCap;
  final cap = rawCap == null ? null : (rawCap > base ? rawCap : base);
  final steps = stepUpsBy(plan, on);
  var a = base;
  final factor = ((_hundred + Decimal.fromInt(plan.stepUpPct)) / _hundred)
      .toDecimal(scaleOnInfinitePrecision: 12);
  for (var i = 0; i < steps && !(cap != null && a >= cap); i++) {
    a = a * factor;
  }
  if (cap != null && a > cap) a = cap;
  return a.round();
}

/// "every 3 months", "each April": how a plan's step-up reads in a list.
String stepUpLabel(SipPlan plan) {
  if (plan.stepUpPct <= 0) return '';
  final when = switch (plan.stepUpEvery) {
    1 => 'every month',
    3 => 'every 3 months',
    6 => 'every 6 months',
    12 => 'every year',
    _ => 'each April',
  };
  return '+${plan.stepUpPct}% $when';
}

/// Due dates the user has not answered yet, oldest first.
List<CalendarDate> pendingDue(
  SipPlan plan,
  List<SipInstalment> instalments,
  CalendarDate today,
) {
  if (!plan.active) return const [];
  final answered = {
    for (final i in instalments)
      if (i.sipId == plan.id) i.dueDate,
  };
  return [
    for (final d
        in occurrences(plan, today.addDays(-kSipLookbackDays), today))
      if (!answered.contains(d)) d,
  ];
}

/// The first due date strictly after [today] (or the first one at all, for a
/// plan that has not started). Null for a paused plan.
CalendarDate? nextDue(SipPlan plan, CalendarDate today) {
  if (!plan.active) return null;
  final after = today < plan.startDate ? plan.startDate.addDays(-1) : today;
  return occurrences(plan, after.addDays(1), after.addDays(62)).first;
}

/// What the active plans cost per month at today's step-up level.
Decimal monthlyTotal(List<SipPlan> plans, CalendarDate today) {
  var t = Decimal.zero;
  for (final p in plans) {
    if (!p.active) continue;
    t += amountOn(p, today < p.startDate ? p.startDate : today);
  }
  return t;
}

/// The financial year (April–March) containing [d], as its first day.
CalendarDate fyStart(CalendarDate d) =>
    CalendarDate(d.month >= kStepUpMonth ? d.year : d.year - 1, kStepUpMonth, 1);

/// Money recorded through Mark done in the current financial year.
Decimal investedThisFy(List<SipInstalment> instalments, CalendarDate today) {
  final from = fyStart(today);
  var t = Decimal.zero;
  for (final i in instalments) {
    if (i.status == SipInstalmentStatus.done &&
        i.dueDate >= from &&
        i.dueDate <= today) {
      t += i.amount;
    }
  }
  return t;
}

/// Units bought: amount ÷ NAV, to 3 decimals as AMCs allot them.
Decimal unitsFor(Decimal amount, Decimal nav) {
  if (nav <= Decimal.zero) {
    throw ArgumentError.value(nav, 'nav', 'NAV must be positive');
  }
  return (amount / nav).toDecimal(scaleOnInfinitePrecision: 12).round(scale: 3);
}

/// Months of SIP needed to put [gap] rupees into a group, ignoring growth.
/// Null when there is no gap or no SIP.
int? monthsToClose(Decimal gap, Decimal monthly) {
  if (gap <= Decimal.zero || monthly <= Decimal.zero) return null;
  return (gap / monthly).ceil().toInt();
}

/// Where monthly SIP money goes, by group.
class SipMixRow {
  const SipMixRow(this.group, this.amount, this.sipPct, this.targetPct);
  final AssetGroup group;
  final Decimal amount;

  /// Share of the monthly SIP total, whole percent.
  final int sipPct;
  final int targetPct;
}

/// A group whose share of new SIP money exceeds its target by more than this
/// many points earns a warning. Wider than the holdings tolerance: SIPs are
/// lumpy (one ₹10k SIP among three is 33%), and a nag every month is noise.
const kSipMixWarnPoints = 10;

List<SipMixRow> sipMix(
  List<SipPlan> plans,
  Map<AssetGroup, int> targets,
  CalendarDate today,
) {
  final total = monthlyTotal(plans, today);
  if (total == Decimal.zero) return const [];
  final by = <AssetGroup, Decimal>{};
  for (final p in plans) {
    if (!p.active) continue;
    final g = AssetGroup.of(p.assetType);
    by[g] = (by[g] ?? Decimal.zero) +
        amountOn(p, today < p.startDate ? p.startDate : today);
  }
  return [
    for (final g in kAssetGroupOrder)
      if (by.containsKey(g))
        SipMixRow(
          g,
          by[g]!,
          (by[g]! * _hundred / total)
              .toDecimal(scaleOnInfinitePrecision: 12)
              .round()
              .toBigInt()
              .toInt(),
          targets[g] ?? 0,
        ),
  ];
}

/// The most over-fed group, or null when nothing clears [kSipMixWarnPoints].
/// Only meaningful once targets exist.
SipMixRow? sipMixWarning(List<SipMixRow> mix) {
  SipMixRow? worst;
  for (final r in mix) {
    final over = r.sipPct - r.targetPct;
    if (over > kSipMixWarnPoints &&
        (worst == null || over > worst.sipPct - worst.targetPct)) {
      worst = r;
    }
  }
  return worst;
}
