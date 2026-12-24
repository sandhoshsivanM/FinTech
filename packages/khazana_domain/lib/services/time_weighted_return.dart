/// Time-weighted return: how the investments themselves performed, with the
/// timing and size of money put in or taken out removed. XIRR answers "what
/// did my money earn"; TWR answers "how good were the picks".
///
/// Mirrors `packages/domain-ts/src/twr.ts`; both suites run
/// `test/fixtures/twr_cases.json`.
///
/// Method: chain the sub-period returns between consecutive valuations. Money
/// moved inside a period is taken as moved at its end, so a period's growth is
/// (end value − net flow) / start value.
library;

import 'dart:math' as math;

class Valuation {
  const Valuation(this.date, this.value);

  /// Epoch ms.
  final int date;
  final double value;
}

class TwrFlow {
  const TwrFlow(this.date, this.amount);

  /// Epoch ms.
  final int date;

  /// Money in (a buy) positive, money out (a sale's proceeds) negative.
  final double amount;
}

class TwrResult {
  const TwrResult({
    required this.total,
    required this.annualised,
    required this.from,
    required this.to,
    required this.periods,
  });

  /// Return over the whole span, as a fraction: 0.12 is 12%.
  final double total;

  /// Per-year rate, or null when the span is under a year.
  final double? annualised;
  final int from;
  final int to;
  final int periods;
}

const _day = 86400000;

TwrResult _result(double growth, int from, int to, int periods) {
  final days = (to - from) / _day;
  return TwrResult(
    total: growth - 1,
    annualised: days >= 365 ? math.pow(growth, 365 / days) - 1 : null,
    from: from,
    to: to,
    periods: periods,
  );
}

/// Null when there is nothing to measure, or when the figures do not line up
/// (a period whose value fell below the money taken out of it), which means a
/// flow was not recorded. A wrong return is worse than none.
TwrResult? timeWeightedReturn(List<Valuation> values, List<TwrFlow> flows) {
  final vs = values.where((v) => v.value.isFinite).toList()
    ..sort((a, b) => a.date.compareTo(b.date));
  final fs = flows.where((f) => f.amount.isFinite).toList();
  var growth = 1.0;
  var periods = 0;
  int? from;
  var to = 0;
  for (var i = 1; i < vs.length; i++) {
    final a = vs[i - 1];
    final b = vs[i];
    if (a.value <= 0 || b.date <= a.date) continue;
    var flow = 0.0;
    for (final f in fs) {
      if (f.date > a.date && f.date <= b.date) flow += f.amount;
    }
    final factor = (b.value - flow) / a.value;
    if (!(factor > 0)) return null;
    growth *= factor;
    periods++;
    from ??= a.date;
    to = b.date;
  }
  if (from == null) return null;
  return _result(growth, from, to, periods);
}

/// A daily snapshot as TWR reads it. [invested] is null for snapshots taken
/// before the invested amount was recorded.
class InvestedSnapshot {
  const InvestedSnapshot(this.date, this.value, this.invested);
  final int date;
  final double value;
  final double? invested;
}

/// Flows read from the invested amount each snapshot records, for when the
/// individual trades are not on record. See the TS twin for the trade-off.
({List<List<Valuation>> values, List<TwrFlow> flows}) flowsFromInvested(
  List<InvestedSnapshot> snaps,
) {
  final sorted = [...snaps]..sort((a, b) => a.date.compareTo(b.date));
  final runs = <List<Valuation>>[];
  final flows = <TwrFlow>[];
  var run = <Valuation>[];
  double? prev;
  for (final s in sorted) {
    final inv = s.invested;
    if (inv == null || !inv.isFinite) {
      if (run.isNotEmpty) runs.add(run);
      run = [];
      prev = null;
      continue;
    }
    if (prev != null && inv != prev) flows.add(TwrFlow(s.date, inv - prev));
    run.add(Valuation(s.date, s.value));
    prev = inv;
  }
  if (run.isNotEmpty) runs.add(run);
  return (values: runs, flows: flows);
}

/// Chains several runs of valuations into one return.
TwrResult? chainedReturn(List<List<Valuation>> runs, List<TwrFlow> flows) {
  var growth = 1.0;
  var periods = 0;
  int? from;
  var to = 0;
  for (final run in runs) {
    final r = timeWeightedReturn(run, flows);
    if (r == null) {
      if (run.where((v) => v.value > 0).length >= 2) return null;
      continue;
    }
    growth *= 1 + r.total;
    periods += r.periods;
    from ??= r.from;
    to = r.to;
  }
  if (from == null) return null;
  return _result(growth, from, to, periods);
}
