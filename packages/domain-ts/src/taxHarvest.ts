// Tax-harvesting hints: what selling now, or a little later, would do to the
// year's capital-gains bill. Ideas only, never advice: every figure is an
// estimate under the rule set passed in, and the screens say so.
//
// Mirrors packages/khazana_domain/lib/services/tax_harvest.dart; both suites
// run test/fixtures/tax_harvest_cases.json.
//
// Three hints, under Indian rules:
//  - Losses that could be booked. A short-term loss offsets any capital gain;
//    a long-term loss offsets only long-term gains. Unused losses carry forward
//    eight years when the return is filed on time.
//  - Long-term gains that fall inside the year's exemption (₹1.25 L on listed
//    equity): selling and buying back books them tax-free and resets the cost.
//  - Gains about to turn long-term: waiting a few days moves them to the lower
//    long-term rate.
//
// Dates are calendar days (YYYY-MM-DD), so no time zone can move a holding
// across the long-term line.
import Decimal from 'decimal.js';
import { D, ZERO } from './money';

export interface HarvestRule {
  stcgRate: number | null; // null: slab
  ltcgRate: number | null;
  ltcgThresholdMonths: number;
  /** The yearly long-term exemption this asset draws on; '0' for none. */
  ltcgExemption: string;
}

export interface HarvestPosition {
  id: string;
  label: string;
  assetType: string;
  /** YYYY-MM-DD. */
  bought: string;
  invested: string;
  current: string;
}

export type Term = 'short_term' | 'long_term';

export interface HarvestHints {
  losses: { id: string; label: string; term: Term; loss: string }[];
  shortTermLoss: string;
  longTermLoss: string;
  /** One entry per exemption allowance that some position draws on. */
  exempt: { allowance: string; longTermGain: string; bookable: string; ids: string[] }[];
  /** Short-term gains that turn long-term within the horizon. */
  soon: { id: string; label: string; days: number; gain: string; taxNow: string | null; taxLater: string | null }[];
}

/** Assets whose losses cannot be set off, or that have no capital gain at all. */
const NO_SET_OFF = new Set(['crypto', 'cash', 'fd', 'ppf_epf', 'ssy', 'nps']);

type Ymd = [number, number, number];

function ymd(s: string): Ymd | null {
  const m = /^(\d{4})-(\d{2})-(\d{2})$/.exec(s);
  if (!m) return null;
  const [y, mo, d] = [Number(m[1]), Number(m[2]), Number(m[3])];
  return mo >= 1 && mo <= 12 && d >= 1 && d <= 31 ? [y, mo, d] : null;
}

/** Whole months held; the same rule as tax.ts and TaxRuleEngine. */
function monthsBetween(a: Ymd, b: Ymd): number {
  let m = (b[0] - a[0]) * 12 + (b[1] - a[1]);
  if (b[2] < a[2]) m -= 1;
  return Math.max(0, m);
}

const dayNo = (d: Ymd) => Date.UTC(d[0], d[1] - 1, d[2]) / 86_400_000;
function fromDayNo(n: number): Ymd {
  const t = new Date(n * 86_400_000);
  return [t.getUTCFullYear(), t.getUTCMonth() + 1, t.getUTCDate()];
}

/** The first day the holding counts as long term. */
function longTermFrom(bought: Ymd, months: number): Ymd {
  const total = bought[0] * 12 + (bought[1] - 1) + months;
  const y = Math.floor(total / 12);
  const mo = (total % 12) + 1;
  const last = new Date(Date.UTC(y, mo, 0)).getUTCDate();
  let n = dayNo([y, mo, Math.min(bought[2], last)]);
  while (monthsBetween(bought, fromDayNo(n)) < months) n++;
  return fromDayNo(n);
}

const pct = (amount: Decimal, rate: number | null) =>
  rate === null ? null : amount.times(D(rate)).div(100).toDecimalPlaces(2).toFixed(2);
const cmp = (x: string, y: string) => (x < y ? -1 : x > y ? 1 : 0);

export function harvestHints(
  positions: HarvestPosition[],
  asOf: string,
  rules: Record<string, HarvestRule>,
  horizonDays = 60,
): HarvestHints {
  const today = ymd(asOf);
  const losses: HarvestHints['losses'] = [];
  const soon: HarvestHints['soon'] = [];
  const pools = new Map<string, { gain: Decimal; ids: string[] }>();
  let st = ZERO;
  let lt = ZERO;

  for (const p of positions) {
    const rule = rules[p.assetType];
    const bought = ymd(p.bought);
    if (!rule || !today || !bought || NO_SET_OFF.has(p.assetType)) continue;
    const gain = D(p.current).minus(D(p.invested));
    const term: Term = monthsBetween(bought, today) >= rule.ltcgThresholdMonths ? 'long_term' : 'short_term';

    if (gain.lt(0)) {
      const loss = gain.neg();
      losses.push({ id: p.id, label: p.label, term, loss: loss.toFixed(2) });
      if (term === 'short_term') st = st.plus(loss); else lt = lt.plus(loss);
      continue;
    }
    if (gain.isZero()) continue;

    if (term === 'long_term' && D(rule.ltcgExemption).gt(0)) {
      const pool = pools.get(rule.ltcgExemption) ?? { gain: ZERO, ids: [] };
      pool.gain = pool.gain.plus(gain);
      pool.ids.push(p.id);
      pools.set(rule.ltcgExemption, pool);
    }
    if (term === 'short_term') {
      const days = dayNo(longTermFrom(bought, rule.ltcgThresholdMonths)) - dayNo(today);
      if (days > 0 && days <= horizonDays) {
        soon.push({ id: p.id, label: p.label, days, gain: gain.toFixed(2), taxNow: pct(gain, rule.stcgRate), taxLater: pct(gain, rule.ltcgRate) });
      }
    }
  }

  losses.sort((a, b) => D(b.loss).cmp(D(a.loss)) || cmp(a.id, b.id));
  soon.sort((a, b) => a.days - b.days || cmp(a.id, b.id));
  const exempt = [...pools.entries()]
    .sort((a, b) => D(b[0]).cmp(D(a[0])))
    .map(([allowance, { gain, ids }]) => ({
      allowance: D(allowance).toFixed(2),
      longTermGain: gain.toFixed(2),
      bookable: Decimal.min(gain, D(allowance)).toFixed(2),
      ids: [...ids].sort(cmp),
    }));
  return { losses, shortTermLoss: st.toFixed(2), longTermLoss: lt.toFixed(2), exempt, soon };
}
