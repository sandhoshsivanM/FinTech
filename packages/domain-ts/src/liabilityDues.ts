// When debts fall due, and what a new one would cost. Pure; mirrored in Dart by
// packages/khazana_domain/lib/services/liability_dues.dart and held together by
// the shared fixture liability_dues_cases.json.
//
// A loan or pay-later EMI is money that leaves this month whether or not it was
// recorded yet, so the savings guard counts the ones still due. A credit card
// bill is not: every swipe was already counted as spending when it happened, and
// paying the bill only moves money between your own accounts. The card still
// gets a reminder, because paying it in full is what keeps it interest-free.
import Decimal from 'decimal.js';
import { D, ZERO } from './money';
import { emi } from './finance';
import type { DueEvent } from './notificationScheduler';
import type { Liability, LiabilityKind, RecurringRule } from './types';

export interface LiabilityDue {
  liabilityId: string;
  name: string;
  kind: LiabilityKind;
  amount: Decimal;
  /** Local noon on the due day, epoch ms. */
  dueAt: number;
}

/** Loans and pay-later loans: an EMI. Not a card bill. */
export const isInstalment = (l: Liability) => l.kind === 'loan' || l.kind === 'bnpl';

/**
 * What is paid each time it falls due.
 *
 * Card: the whole balance (pay in full). Loan: the stated EMI when there is one,
 * otherwise the EMI that clears the balance over the instalments left (or, for
 * an older record, its term). Zero when nothing says how long the loan runs.
 */
export function monthlyPayment(l: Liability): Decimal {
  const owed = D(l.principal);
  if (owed.lte(0)) return ZERO;
  if (l.kind === 'credit_card') return owed;
  if (l.emiAmount && D(l.emiAmount).gt(0)) return D(l.emiAmount);
  const n = l.instalmentsLeft ?? l.termMonths ?? 0;
  return n > 0 ? emi(owed, D(l.aprPct || '0'), n) : ZERO;
}

/** Local noon on `day` of the month `monthIndex` after January of `year`, clamped to the month's last day. */
function dueOn(year: number, monthIndex: number, day: number): number {
  const last = new Date(year, monthIndex + 1, 0).getDate();
  return new Date(year, monthIndex, Math.min(Math.max(1, day), last), 12).getTime();
}

/**
 * Every payment falling due in [from, to], oldest first.
 *
 * Needs a due day. A loan stops after `instalmentsLeft` payments counted from
 * `from`; with no count it repeats for the whole window. A card is due once a
 * month while it has a balance.
 */
export function liabilityDues(liabilities: Liability[], from: number, to: number): LiabilityDue[] {
  const out: LiabilityDue[] = [];
  for (const l of liabilities) {
    if (!l.dueDay) continue;
    const amount = monthlyPayment(l);
    if (amount.lte(0)) continue;
    let left = isInstalment(l) ? (l.instalmentsLeft ?? Infinity) : Infinity;
    const start = new Date(from);
    for (let m = 0; left > 0; m++) {
      const at = dueOn(start.getFullYear(), start.getMonth() + m, l.dueDay);
      if (at > to) break;
      if (at < from) continue;
      out.push({ liabilityId: l.id, name: l.name, kind: l.kind, amount, dueAt: at });
      left--;
    }
  }
  return out.sort((a, b) => a.dueAt - b.dueAt || a.liabilityId.localeCompare(b.liabilityId));
}

const norm = (s: string | null | undefined) => (s ?? '').trim().toLowerCase();

/**
 * True when an expense recurring rule already stands for this loan, so its EMI
 * must not be counted twice. Matched on name or lender against the rule's
 * merchant, either way round, ignoring case; three letters minimum so a stray
 * "EMI" does not match every loan.
 */
export function coveredByRecurring(l: Liability, recurring: RecurringRule[]): boolean {
  const keys = [norm(l.name), norm(l.lender)].filter((k) => k.length >= 3);
  return recurring.some((r) => {
    if (r.type !== 'expense') return false;
    const m = norm(r.merchant);
    return m.length >= 3 && keys.some((k) => m.includes(k) || k.includes(m));
  });
}

/** Instalments still due after `now` and up to `to` that no recurring rule covers. */
export function uncoveredInstalmentsDue(
  liabilities: Liability[], recurring: RecurringRule[], now: number, to: number,
): Decimal {
  const live = liabilities.filter((l) => isInstalment(l) && !coveredByRecurring(l, recurring));
  return liabilityDues(live, now + 1, to).reduce((s, d) => s.plus(d.amount), ZERO);
}

/**
 * The next payment of each debt within `horizonDays`, as reminders. Category
 * `bills`: an EMI is a bill. The liability id keeps the dedupe key apart from
 * every recurring rule's.
 */
export function liabilityDueEvents(
  liabilities: Liability[], now: number, deepLink: string, horizonDays = 45,
): DueEvent[] {
  const seen = new Set<string>();
  const out: DueEvent[] = [];
  for (const d of liabilityDues(liabilities, now, now + horizonDays * 86_400_000)) {
    if (seen.has(d.liabilityId)) continue;
    seen.add(d.liabilityId);
    out.push({
      id: d.liabilityId,
      category: 'bills',
      label: d.kind === 'credit_card' ? `Pay ${d.name} in full` : `${d.name} EMI`,
      dueAt: d.dueAt,
      deepLink,
      amountText: d.amount.toFixed(2),
    });
  }
  return out;
}

export interface LoanImpact {
  /** Paid each month. */
  monthly: Decimal;
  /** How many payments, or null when the loan has no end set. */
  months: number | null;
  /** Paid in total beyond the amount borrowed: interest and fees. Null without an end. */
  extraCost: Decimal | null;
  /** Sum of every loan EMI a month, before and with this one. */
  emisBefore: Decimal;
  emisAfter: Decimal;
}

/**
 * What taking `draft` would add, before it is saved. Shown next to the form so
 * the cost is seen at the moment of deciding, not on the first statement.
 */
export function newLoanImpact(existing: Liability[], draft: Liability): LoanImpact {
  const monthly = monthlyPayment(draft);
  const months = draft.instalmentsLeft ?? draft.termMonths ?? null;
  const extraCost = months
    ? Decimal.max(ZERO, monthly.times(months).minus(D(draft.principal)))
    : null;
  const emis = (ls: Liability[]) =>
    ls.filter(isInstalment).reduce((s, l) => s.plus(monthlyPayment(l)), ZERO);
  const others = existing.filter((l) => l.id !== draft.id);
  return {
    monthly,
    months,
    extraCost,
    emisBefore: emis(others),
    emisAfter: emis([...others, draft]),
  };
}
