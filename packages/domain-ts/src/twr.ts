// Time-weighted return: how the investments themselves performed, with the
// timing and size of the money put in or taken out removed. XIRR answers "what
// did my money earn"; TWR answers "how good were the picks". A big top-up just
// before a fall drags XIRR down but not TWR.
//
// Mirrors packages/khazana_domain/lib/services/time_weighted_return.dart; both
// suites run test/fixtures/twr_cases.json.
//
// Method: chain the sub-period returns between consecutive valuations. Money
// moved inside a period is taken as moved at its end, so a period's growth is
// (end value − net flow) / start value. That is exact when a valuation is taken
// on every flow day, and a close approximation for daily snapshots.

export interface Valuation {
  /** Epoch ms. */
  date: number;
  /** Portfolio value, ≥ 0. */
  value: number;
}

export interface Flow {
  /** Epoch ms. */
  date: number;
  /** Money in (a buy) is positive, money out (a sale's proceeds) negative. */
  amount: number;
}

export interface TwrResult {
  /** Return over the whole span, as a fraction: 0.12 is 12%. */
  total: number;
  /** Per-year rate, or null when the span is under a year (it would mislead). */
  annualised: number | null;
  from: number;
  to: number;
  /** Sub-periods chained. */
  periods: number;
}

const DAY = 86_400_000;

/**
 * Null when there is nothing to measure: fewer than two valuations, no period
 * that starts above zero, or figures that do not line up (a period whose value
 * fell below the money taken out of it), which means a flow was not recorded.
 * A wrong return is worse than none.
 */
export function timeWeightedReturn(values: Valuation[], flows: Flow[]): TwrResult | null {
  const vs = values
    .filter((v) => Number.isFinite(v.value) && Number.isFinite(v.date))
    .sort((a, b) => a.date - b.date);
  const fs = flows.filter((f) => Number.isFinite(f.amount) && Number.isFinite(f.date));
  let growth = 1;
  let periods = 0;
  let from: number | null = null;
  let to = 0;
  for (let i = 1; i < vs.length; i++) {
    const a = vs[i - 1];
    const b = vs[i];
    if (a.value <= 0 || b.date <= a.date) continue;
    const flow = fs.reduce((s, f) => (f.date > a.date && f.date <= b.date ? s + f.amount : s), 0);
    const factor = (b.value - flow) / a.value;
    if (!(factor > 0)) return null;
    growth *= factor;
    periods++;
    from ??= a.date;
    to = b.date;
  }
  if (from === null) return null;
  const days = (to - from) / DAY;
  return {
    total: growth - 1,
    annualised: days >= 365 ? growth ** (365 / days) - 1 : null,
    from,
    to,
    periods,
  };
}

/**
 * Flows read from the invested amount each valuation records, for when the
 * individual buys and sales are not on record: the change in invested amount
 * between two snapshots is the money moved. A sale counts at its cost, not its
 * proceeds, so its gain shows up as a dip in that one period; an
 * approximation, said so where the figure is shown.
 *
 * Valuations without an invested amount break the chain there: no flow can be
 * read across them, so those periods are dropped rather than guessed.
 */
export function flowsFromInvested(
  snaps: { date: number; value: number; invested: number | null }[],
): { values: Valuation[][]; flows: Flow[] } {
  const sorted = [...snaps].sort((a, b) => a.date - b.date);
  const runs: Valuation[][] = [];
  const flows: Flow[] = [];
  let run: Valuation[] = [];
  let prev: number | null = null;
  for (const s of sorted) {
    if (s.invested === null || !Number.isFinite(s.invested)) {
      if (run.length) runs.push(run);
      run = [];
      prev = null;
      continue;
    }
    if (prev !== null && s.invested !== prev) flows.push({ date: s.date, amount: s.invested - prev });
    run.push({ date: s.date, value: s.value });
    prev = s.invested;
  }
  if (run.length) runs.push(run);
  return { values: runs, flows };
}

/** Chains several runs of valuations (see `flowsFromInvested`) into one return. */
export function chainedReturn(runs: Valuation[][], flows: Flow[]): TwrResult | null {
  let growth = 1;
  let periods = 0;
  let from: number | null = null;
  let to = 0;
  for (const run of runs) {
    const r = timeWeightedReturn(run, flows);
    if (r === null) {
      // A run that cannot be measured because it is too short is skipped; one
      // whose figures do not line up poisons the whole answer.
      if (run.filter((v) => v.value > 0).length >= 2) return null;
      continue;
    }
    growth *= 1 + r.total;
    periods += r.periods;
    from ??= r.from;
    to = r.to;
  }
  if (from === null) return null;
  const days = (to - from) / DAY;
  return { total: growth - 1, annualised: days >= 365 ? growth ** (365 / days) - 1 : null, from, to, periods };
}
