/// Tax-harvesting hints: what selling now, or a little later, would do to the
/// year's capital-gains bill. Ideas only, never advice. Mirrors
/// `packages/domain-ts/src/taxHarvest.ts`; both suites run
/// `test/fixtures/tax_harvest_cases.json`. See the TS twin for the rules.
library;

import 'package:decimal/decimal.dart';

class HarvestRule {
  const HarvestRule({
    required this.stcgRate,
    required this.ltcgRate,
    required this.ltcgThresholdMonths,
    required this.ltcgExemption,
  });

  final double? stcgRate; // null: slab
  final double? ltcgRate;
  final int ltcgThresholdMonths;
  final Decimal ltcgExemption;
}

class HarvestPosition {
  const HarvestPosition({
    required this.id,
    required this.label,
    required this.assetType,
    required this.bought,
    required this.invested,
    required this.current,
  });

  final String id;
  final String label;
  final String assetType;

  /// YYYY-MM-DD.
  final String bought;
  final Decimal invested;
  final Decimal current;
}

enum HarvestTerm { shortTerm, longTerm }

class HarvestLoss {
  const HarvestLoss(this.id, this.label, this.term, this.loss);
  final String id;
  final String label;
  final HarvestTerm term;
  final Decimal loss;
}

class HarvestExempt {
  const HarvestExempt(
    this.allowance,
    this.longTermGain,
    this.bookable,
    this.ids,
  );
  final Decimal allowance;
  final Decimal longTermGain;
  final Decimal bookable;
  final List<String> ids;
}

class HarvestSoon {
  const HarvestSoon(
    this.id,
    this.label,
    this.days,
    this.gain,
    this.taxNow,
    this.taxLater,
  );
  final String id;
  final String label;
  final int days;
  final Decimal gain;

  /// Null where the short- or long-term rate is the holder's slab.
  final Decimal? taxNow;
  final Decimal? taxLater;
}

class HarvestHints {
  const HarvestHints({
    required this.losses,
    required this.shortTermLoss,
    required this.longTermLoss,
    required this.exempt,
    required this.soon,
  });
  final List<HarvestLoss> losses;
  final Decimal shortTermLoss;
  final Decimal longTermLoss;
  final List<HarvestExempt> exempt;
  final List<HarvestSoon> soon;

  bool get isEmpty => losses.isEmpty && exempt.isEmpty && soon.isEmpty;
}

const _noSetOff = {'crypto', 'cash', 'fd', 'ppf_epf', 'ssy', 'nps'};
final _ymdRe = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

typedef _Ymd = (int, int, int);

_Ymd? _ymd(String s) {
  final m = _ymdRe.firstMatch(s);
  if (m == null) return null;
  final y = int.parse(m[1]!), mo = int.parse(m[2]!), d = int.parse(m[3]!);
  return mo >= 1 && mo <= 12 && d >= 1 && d <= 31 ? (y, mo, d) : null;
}

int _monthsBetween(_Ymd a, _Ymd b) {
  var m = (b.$1 - a.$1) * 12 + (b.$2 - a.$2);
  if (b.$3 < a.$3) m -= 1;
  return m < 0 ? 0 : m;
}

int _dayNo(_Ymd d) =>
    DateTime.utc(d.$1, d.$2, d.$3).millisecondsSinceEpoch ~/ 86400000;

_Ymd _fromDayNo(int n) {
  final t = DateTime.fromMillisecondsSinceEpoch(n * 86400000, isUtc: true);
  return (t.year, t.month, t.day);
}

_Ymd _longTermFrom(_Ymd bought, int months) {
  final total = bought.$1 * 12 + (bought.$2 - 1) + months;
  final y = total ~/ 12;
  final mo = total % 12 + 1;
  final last = DateTime.utc(y, mo + 1, 0).day;
  var n = _dayNo((y, mo, bought.$3 < last ? bought.$3 : last));
  while (_monthsBetween(bought, _fromDayNo(n)) < months) {
    n++;
  }
  return _fromDayNo(n);
}

Decimal? _pct(Decimal amount, double? rate) {
  if (rate == null) return null;
  final r = Decimal.parse(rate.toString());
  return (amount * r / Decimal.fromInt(100))
      .toDecimal(scaleOnInfinitePrecision: 10)
      .round(scale: 2);
}

HarvestHints harvestHints(
  List<HarvestPosition> positions,
  String asOf,
  Map<String, HarvestRule> rules, {
  int horizonDays = 60,
}) {
  final today = _ymd(asOf);
  final losses = <HarvestLoss>[];
  final soon = <HarvestSoon>[];
  final pools = <Decimal, ({Decimal gain, List<String> ids})>{};
  var st = Decimal.zero;
  var lt = Decimal.zero;

  for (final p in positions) {
    final rule = rules[p.assetType];
    final bought = _ymd(p.bought);
    if (rule == null ||
        today == null ||
        bought == null ||
        _noSetOff.contains(p.assetType)) {
      continue;
    }
    final gain = p.current - p.invested;
    final term = _monthsBetween(bought, today) >= rule.ltcgThresholdMonths
        ? HarvestTerm.longTerm
        : HarvestTerm.shortTerm;

    if (gain < Decimal.zero) {
      final loss = -gain;
      losses.add(HarvestLoss(p.id, p.label, term, loss));
      if (term == HarvestTerm.shortTerm) {
        st += loss;
      } else {
        lt += loss;
      }
      continue;
    }
    if (gain == Decimal.zero) continue;

    if (term == HarvestTerm.longTerm && rule.ltcgExemption > Decimal.zero) {
      final pool = pools[rule.ltcgExemption];
      pools[rule.ltcgExemption] = (
        gain: (pool?.gain ?? Decimal.zero) + gain,
        ids: [...?pool?.ids, p.id],
      );
    }
    if (term == HarvestTerm.shortTerm) {
      final days =
          _dayNo(_longTermFrom(bought, rule.ltcgThresholdMonths)) -
          _dayNo(today);
      if (days > 0 && days <= horizonDays) {
        soon.add(
          HarvestSoon(
            p.id,
            p.label,
            days,
            gain,
            _pct(gain, rule.stcgRate),
            _pct(gain, rule.ltcgRate),
          ),
        );
      }
    }
  }

  losses.sort((a, b) {
    final c = b.loss.compareTo(a.loss);
    return c != 0 ? c : a.id.compareTo(b.id);
  });
  soon.sort((a, b) {
    final c = a.days.compareTo(b.days);
    return c != 0 ? c : a.id.compareTo(b.id);
  });
  final keys = pools.keys.toList()..sort((a, b) => b.compareTo(a));
  return HarvestHints(
    losses: losses,
    shortTermLoss: st,
    longTermLoss: lt,
    exempt: [
      for (final k in keys)
        HarvestExempt(
          k,
          pools[k]!.gain,
          pools[k]!.gain < k ? pools[k]!.gain : k,
          [...pools[k]!.ids]..sort(),
        ),
    ],
    soon: soon,
  );
}
