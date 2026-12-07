// "Are you spending your savings?" — the warning Khazana did not give in a
// month where spending ran past income and a large purchase was paid out of the
// emergency fund. Pure; mirrored in Dart by
// packages/khazana_domain/lib/services/savings_guard.dart and kept in step by the
// shared fixture savings_drawdown_cases.json.
import Decimal from 'decimal.js';
import { D, ZERO } from './money';
import type { Goal, Liability, RecurringRule, Txn } from './types';
import { uncoveredInstalmentsDue } from './liabilityDues';
import { advance } from './recurrence';
import { forMonth, shiftMonths } from './period';

export type DrawdownStatus = 'ok' | 'at_risk' | 'drawing';

export interface SavingsDrawdown {
  /**
   * Money out this month beyond the whole month's income (received plus still
   * due), so far. Never negative. Measured against the full month so that
   * spending on the 1st, before a salary that lands on the 3rd, is not
   * reported as "using savings".
   */
  drawnSoFar: Decimal;
  /** The same figure as it will stand at month end if today's pace holds. */
  projected: Decimal;
  /** Spent this month straight out of an emergency-fund goal's account. */
  fromEmergencyFund: Decimal;
  status: DrawdownStatus;
}

const DAY = 86_400_000;

/**
 * Month to date, and projected to month end.
 *
 * Out = expense + investment. Investing is not spending, but it is money that
 * left this month's income; if income cannot cover it, savings did.
 *
 * Projection = out so far + everyday pace × days left + recurring expenses still
 * due, against income so far + recurring income still due. When nothing has
 * come in yet and no recurring income is set up, last month's income stands in,
 * so the first days before payday do not read as a crisis.
 *
 * Loan and pay-later EMIs still due this month count as recurring expenses,
 * unless a recurring rule already stands for them. Card bills do not: the
 * swipes behind them were counted as they happened.
 *
 * "Everyday pace" leaves out single expenses of a tenth of the month's expected
 * income or more: one rent payment or one big purchase on day 3 says nothing
 * about day 20, and projecting it forward would cry wolf all month.
 */
export function savingsDrawdown(
  txns: Txn[],
  recurring: RecurringRule[],
  goals: Goal[],
  now = Date.now(),
  liabilities: Liability[] = [],
): SavingsDrawdown {
  const month = forMonth(now);
  const emergencyAccounts = new Set(
    goals.filter((g) => g.goalType === 'emergency_fund' && g.accountId).map((g) => g.accountId as string),
  );

  let income = ZERO, out = ZERO, fromEmergencyFund = ZERO;
  const expenses: Decimal[] = [];
  for (const t of txns) {
    if (t.date < month.start || t.date > now) continue;
    const amt = D(t.amount);
    if (t.type === 'income') { income = income.plus(amt); continue; }
    out = out.plus(amt);
    if (t.type === 'expense') expenses.push(amt);
    if (t.accountId && emergencyAccounts.has(t.accountId)) fromEmergencyFund = fromEmergencyFund.plus(amt);
  }

  let dueIn = ZERO, dueOut = ZERO;
  for (const r of recurring) {
    let next = r.nextRun, guard = 0;
    while (next <= month.end && guard++ < 60) {
      if (next > now) {
        if (r.type === 'income') dueIn = dueIn.plus(D(r.amount));
        else dueOut = dueOut.plus(D(r.amount));
      }
      next = advance(next, r.frequency);
    }
  }
  dueOut = dueOut.plus(uncoveredInstalmentsDue(liabilities, recurring, now, month.end));

  let expectedIncome = income.plus(dueIn);
  if (expectedIncome.isZero()) {
    const prev = shiftMonths(now, -1);
    for (const t of txns) {
      if (t.type === 'income' && t.date >= prev.start && t.date <= prev.end) expectedIncome = expectedIncome.plus(D(t.amount));
    }
  }

  const oneOff = expectedIncome.gt(0) ? expectedIncome.div(10) : null;
  const everyday = expenses.reduce((s, a) => (oneOff && a.gte(oneOff) ? s : s.plus(a)), ZERO);
  const daysGone = Math.max(1, Math.ceil((now - month.start + 1) / DAY));
  const daysLeft = Math.max(0, Math.round((month.end - now) / DAY));
  const pace = everyday.div(daysGone);

  const drawnSoFar = Decimal.max(ZERO, out.minus(expectedIncome));
  const projectedOut = out.plus(pace.times(daysLeft)).plus(dueOut);
  const projected = Decimal.max(ZERO, projectedOut.minus(expectedIncome));

  const status: DrawdownStatus =
    drawnSoFar.gt(0) || fromEmergencyFund.gt(0) ? 'drawing' : projected.gt(0) ? 'at_risk' : 'ok';
  return {
    drawnSoFar: drawnSoFar.toDecimalPlaces(2),
    projected: projected.toDecimalPlaces(2),
    fromEmergencyFund,
    status,
  };
}
