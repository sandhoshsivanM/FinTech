// Group bill split with settle-up: who paid, who owes what, and the fewest
// payments that square everyone. The money core of Split; the screens sit on
// top once the prototype is approved.
//
// Mirrors packages/khazana_domain/lib/services/split.dart; both suites run
// test/fixtures/split_cases.json. The settle-up idea follows Spliit (MIT):
// net every member's balance, then pay the largest debt into the largest
// credit until one of them is clear.
//
// Money is exact to the paisa. When a bill does not divide evenly, the spare
// paise go one each to whoever was closest to the next paisa (for an equal
// split, in the order the bill lists people), so the shares always add up to
// the bill and the answer never depends on floating-point rounding.
import Decimal from 'decimal.js';
import { ZERO } from './money';

export type SplitRule =
  /** Everyone listed pays the same. */
  | { kind: 'equal'; among: string[] }
  /** Each listed member pays exactly this much; must add up to the bill. */
  | { kind: 'exact'; shares: SplitPart[] }
  /** Each listed member pays this percentage; must add up to 100. */
  | { kind: 'percent'; shares: SplitPart[] };

/** A list, not an object: JS puts number-like keys first, which would change who gets the spare paise. */
export interface SplitPart {
  member: string;
  value: string;
}

export interface SplitExpense {
  id: string;
  /** The member who paid the whole bill. */
  paidBy: string;
  amount: string;
  rule: SplitRule;
}

export interface SplitSettlement {
  id: string;
  /** Who paid back. */
  from: string;
  to: string;
  amount: string;
}

export interface Transfer {
  from: string;
  to: string;
  amount: string;
}

const money = (d: Decimal) => d.toFixed(2);

// Strict on purpose, and the same in both twins: plain digits with an optional
// fraction. No signs, exponents, commas or spaces; the screens clean input
// before it gets here, so anything else is a bug to refuse, not to guess at.
const PLAIN = /^\d{1,15}(\.\d{1,4})?$/;
const parse = (s: string): Decimal | null => (PLAIN.test(s) ? new Decimal(s) : null);

function positiveMoney(s: string): Decimal | null {
  const d = parse(s);
  return d && d.gt(0) && d.decimalPlaces() <= 2 ? d : null;
}

/**
 * Turns each member's exact share, in paise, into whole paise that add up to
 * the bill: everyone gets the floor, then the spare paise go one each to the
 * largest leftover fractions (the largest-remainder method), ties to the
 * member listed first.
 */
function apportion(totalPaise: Decimal, ids: string[], exact: Decimal[]): Record<string, string> {
  const floors = exact.map((x) => x.floor());
  let spare = totalPaise.minus(floors.reduce((s, x) => s.plus(x), ZERO)).toNumber();
  const byRemainder = ids
    .map((_, i) => i)
    .sort((a, b) => exact[b].minus(floors[b]).cmp(exact[a].minus(floors[a])) || a - b);
  for (const i of byRemainder) {
    if (spare <= 0) break;
    floors[i] = floors[i].plus(1);
    spare--;
  }
  return Object.fromEntries(ids.map((id, i) => [id, money(floors[i].div(100))]));
}

const distinctKnown = (ids: string[], known: Set<string>) =>
  ids.length > 0 && new Set(ids).size === ids.length && ids.every((m) => known.has(m));

/**
 * Each member's share of one bill, or null when the bill does not make sense:
 * an amount that is not positive whole paise, someone not in the group, a
 * member listed twice, or exact shares or percentages that do not add up.
 */
export function splitShares(expense: SplitExpense, members: string[]): Record<string, string> | null {
  const amount = positiveMoney(expense.amount);
  const known = new Set(members);
  if (!amount || !known.has(expense.paidBy)) return null;
  const r = expense.rule;
  const paise = amount.times(100);

  if (r.kind === 'equal') {
    if (!distinctKnown(r.among, known)) return null;
    // Everyone's leftover is the same, so the spare paise go in list order.
    const each = paise.divToInt(r.among.length);
    return apportion(paise, r.among, r.among.map(() => each));
  }

  const ids = r.shares.map((p) => p.member);
  if (!distinctKnown(ids, known)) return null;
  const values: Decimal[] = [];
  for (const p of r.shares) {
    const v = parse(p.value);
    if (!v) return null;
    values.push(v);
  }
  const total = values.reduce((s, x) => s.plus(x), ZERO);

  if (r.kind === 'exact') {
    if (!total.eq(amount) || values.some((v) => v.decimalPlaces() > 2)) return null;
    return Object.fromEntries(ids.map((id, i) => [id, money(values[i])]));
  }
  if (!total.eq(100)) return null;
  return apportion(paise, ids, values.map((p) => paise.times(p).div(100)));
}

export interface GroupBalances {
  /** Every member, in group order: positive is owed money, negative owes. */
  balances: { member: string; balance: string }[];
  /** Bills and repayments that were left out because they do not make sense. */
  invalid: string[];
}

export function groupBalances(
  members: string[],
  expenses: SplitExpense[],
  settlements: SplitSettlement[] = [],
): GroupBalances {
  const bal = new Map(members.map((m) => [m, ZERO]));
  const invalid: string[] = [];
  for (const e of expenses) {
    const shares = splitShares(e, members);
    if (!shares) { invalid.push(e.id); continue; }
    bal.set(e.paidBy, bal.get(e.paidBy)!.plus(new Decimal(e.amount)));
    for (const [m, s] of Object.entries(shares)) bal.set(m, bal.get(m)!.minus(new Decimal(s)));
  }
  for (const s of settlements) {
    const amount = positiveMoney(s.amount);
    if (!amount || s.from === s.to || !bal.has(s.from) || !bal.has(s.to)) { invalid.push(s.id); continue; }
    bal.set(s.from, bal.get(s.from)!.plus(amount));
    bal.set(s.to, bal.get(s.to)!.minus(amount));
  }
  return { balances: members.map((m) => ({ member: m, balance: money(bal.get(m)!) })), invalid };
}

/**
 * The payments that settle the group: the largest debt pays into the largest
 * credit until one side is cleared. Every payment clears at least one person,
 * so it never takes more than one payment fewer than the people with a
 * balance. (The true minimum is a much harder search; this greedy rule is the
 * one Splitwise-style apps use and is almost always the same.) Ties go to the
 * member listed first, so the answer never changes from run to run.
 */
export function settleUp(balances: GroupBalances['balances']): Transfer[] {
  const order = new Map(balances.map((b, i) => [b.member, i]));
  const debtors = balances.filter((b) => new Decimal(b.balance).lt(0)).map((b) => ({ m: b.member, left: new Decimal(b.balance).neg() }));
  const creditors = balances.filter((b) => new Decimal(b.balance).gt(0)).map((b) => ({ m: b.member, left: new Decimal(b.balance) }));
  const biggest = (xs: { m: string; left: Decimal }[]) =>
    xs.filter((x) => x.left.gt(0)).sort((a, b) => b.left.cmp(a.left) || order.get(a.m)! - order.get(b.m)!)[0];
  const out: Transfer[] = [];
  for (;;) {
    const d = biggest(debtors);
    const c = biggest(creditors);
    if (!d || !c) break;
    const pay = Decimal.min(d.left, c.left);
    out.push({ from: d.m, to: c.m, amount: money(pay) });
    d.left = d.left.minus(pay);
    c.left = c.left.minus(pay);
  }
  return out;
}

/** What one member's share of the bills came to: their real spending. */
export function shareTotal(member: string, members: string[], expenses: SplitExpense[]): string {
  let total = ZERO;
  for (const e of expenses) {
    const s = splitShares(e, members)?.[member];
    if (s) total = total.plus(new Decimal(s));
  }
  return money(total);
}
