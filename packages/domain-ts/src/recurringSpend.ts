/**
 * Repeating spending found in the ledger: subscriptions, memberships, a
 * monthly gym fee, a yearly app renewal. Mirrors
 * packages/khazana_domain/lib/services/recurring_spend.dart.
 *
 * Nothing is stored. The Recurring page offers each find to the user, who
 * either schedules it or says it is not a regular payment.
 *
 * How a find is made:
 * - Expenses are grouped by payee, using the same name cleaning as
 *   recurringIncome, so "NETFLIX DEC26" and "Netflix Jan27" group together.
 * - Within a payee, amounts are put into bands of ±10%. A Prime renewal and
 *   a dozen Amazon orders of other sizes then do not hide each other.
 * - A band is monthly when it has at least 3 entries and every gap is a month
 *   (25–35 days), or two months (55–65) where one month was missed. It is
 *   yearly when it has at least 2 entries and every gap is 350–380 days.
 * - It must still be running: the last entry is no older than 45 days for a
 *   monthly payment or 400 days for a yearly one. A cancelled plan is not
 *   offered.
 * - A payee that already has a recurring expense is left out.
 */
import Decimal from 'decimal.js';
import { D } from './money';
import { payerKey } from './recurringIncome';
import type { RecurringRule, Txn } from './types';

export type SpendFrequency = 'monthly' | 'yearly';

export interface RecurringSpend {
  /** The cleaned payee name the entries were grouped by. */
  payerKey: string;
  /** The payee as written on the latest entry, for display. */
  merchant: string;
  frequency: SpendFrequency;
  /** The median amount of the matching entries. */
  typicalAmount: Decimal;
  /** What it costs in a year: 12 × or 1 × the typical amount. */
  yearlyCost: Decimal;
  /** Category and account of the latest entry, so scheduling needs no typing. */
  categoryId: string;
  accountId: string | null;
  /** Epoch ms of the latest entry, and of the next one expected. */
  lastDate: number;
  nextDate: number;
  txnIds: Set<string>;
}

const MONTHLY_MIN = 3;
const YEARLY_MIN = 2;
const BAND = new Decimal('1.1');

const isMonthlyGap = (d: number) => (d >= 25 && d <= 35) || (d >= 55 && d <= 65);
const isYearlyGap = (d: number) => d >= 350 && d <= 380;

/** Whole calendar days, counted in UTC so a DST change cannot shift it. */
function daysBetween(a: number, b: number): number {
  const da = new Date(a);
  const db = new Date(b);
  return Math.round(
    (Date.UTC(db.getFullYear(), db.getMonth(), db.getDate())
      - Date.UTC(da.getFullYear(), da.getMonth(), da.getDate())) / 86_400_000,
  );
}

/** The lower middle value, so the result is always one of the inputs. */
function median(values: Decimal[]): Decimal {
  const sorted = [...values].sort((a, b) => a.comparedTo(b));
  return sorted[Math.floor((sorted.length - 1) / 2)];
}

/** `months` later on the same day, or the month's last day when it is shorter. */
function addMonths(at: number, months: number): number {
  const d = new Date(at);
  const first = new Date(d.getFullYear(), d.getMonth() + months, 1, d.getHours(), d.getMinutes());
  const last = new Date(first.getFullYear(), first.getMonth() + 1, 0).getDate();
  first.setDate(Math.min(d.getDate(), last));
  return first.getTime();
}

/** Splits entries into amount bands: each band's largest is within 10% of its smallest. */
function bands(group: Txn[]): Txn[][] {
  const sorted = [...group].sort((a, b) => D(a.amount).comparedTo(D(b.amount)) || a.date - b.date);
  const out: Txn[][] = [];
  let floor: Decimal | null = null;
  for (const t of sorted) {
    const amt = D(t.amount);
    if (floor === null || amt.gt(floor.mul(BAND))) {
      out.push([t]);
      floor = amt;
    } else {
      out[out.length - 1].push(t);
    }
  }
  return out;
}

function frequencyOf(entries: Txn[]): SpendFrequency | null {
  const gaps: number[] = [];
  for (let i = 1; i < entries.length; i++) gaps.push(daysBetween(entries[i - 1].date, entries[i].date));
  if (entries.length >= MONTHLY_MIN && gaps.every(isMonthlyGap)) return 'monthly';
  if (entries.length >= YEARLY_MIN && gaps.every(isYearlyGap)) return 'yearly';
  return null;
}

/**
 * Finds repeating expenses in `txns`, the most costly per year first.
 * `now` is epoch ms; `rules` are the recurring entries already scheduled.
 */
export function detectRecurringSpend(
  txns: Iterable<Txn>,
  rules: Iterable<RecurringRule>,
  now: number,
): RecurringSpend[] {
  const scheduled = new Set<string>();
  for (const r of rules) {
    if (r.type !== 'expense') continue;
    const key = payerKey(r.merchant);
    if (key) scheduled.add(key);
  }

  const byPayer = new Map<string, Txn[]>();
  for (const t of txns) {
    if (t.type !== 'expense') continue;
    const key = payerKey(t.merchant);
    if (!key || scheduled.has(key)) continue;
    const group = byPayer.get(key);
    if (group) group.push(t);
    else byPayer.set(key, [t]);
  }

  const out: RecurringSpend[] = [];
  for (const [key, group] of byPayer) {
    if (group.length < YEARLY_MIN) continue;
    for (const band of bands(group)) {
      const entries = [...band].sort((a, b) => a.date - b.date);
      const frequency = frequencyOf(entries);
      if (!frequency) continue;
      const latest = entries[entries.length - 1];
      const age = daysBetween(latest.date, now);
      if (age > (frequency === 'monthly' ? 45 : 400)) continue;
      const typical = median(entries.map((t) => D(t.amount)));
      out.push({
        payerKey: key,
        merchant: latest.merchant ?? key,
        frequency,
        typicalAmount: typical,
        yearlyCost: frequency === 'monthly' ? typical.mul(12) : typical,
        categoryId: latest.categoryId,
        accountId: latest.accountId ?? null,
        lastDate: latest.date,
        nextDate: addMonths(latest.date, frequency === 'monthly' ? 1 : 12),
        txnIds: new Set(entries.map((t) => t.id)),
      });
    }
  }
  return out.sort((a, b) => b.yearlyCost.comparedTo(a.yearlyCost) || a.payerKey.localeCompare(b.payerKey));
}

/** The recurring entry a find becomes when the user schedules it. */
export function ruleFieldsFromSpend(
  s: RecurringSpend,
): Pick<RecurringRule, 'amount' | 'type' | 'categoryId' | 'merchant' | 'frequency' | 'nextRun' | 'accountId'> {
  return {
    amount: s.typicalAmount.toString(),
    type: 'expense',
    categoryId: s.categoryId,
    merchant: s.merchant,
    frequency: s.frequency,
    nextRun: s.nextDate,
    accountId: s.accountId,
  };
}
