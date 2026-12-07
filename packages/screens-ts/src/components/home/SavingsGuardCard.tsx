'use client';
import { useMemo } from 'react';
import Link from 'next/link';
import { ShieldCheck, ShieldAlert, TriangleAlert } from 'lucide-react';
import { useApp } from '@khazana/screens/store';
import { useFmt } from '@khazana/screens/lib/useFmt';
import { useNow } from '@khazana/screens/lib/useNow';
import { D, ZERO } from '@khazana/domain/money';
import { currentMonth } from '@khazana/domain/period';
import { savingsDrawdown } from '@khazana/domain/savingsGuard';
import { categoryKind } from '@khazana/domain/categoryKind';
import { receivables } from '@khazana/domain/accountLedger';
import { isInstalment, liabilityDues } from '@khazana/domain/liabilityDues';
import { GlassCard } from '@khazana/ui/ui';
import { CardTitle } from '@khazana/ui/Hint';

/**
 * "Are you spending your savings?" for the current month, with what went on
 * wants beside it. Always this month: the guard is about what can still be
 * changed, so it does not follow the dashboard's month picker.
 */
export function SavingsGuardCard() {
  const txns = useApp((s) => s.txns);
  const recurring = useApp((s) => s.recurring);
  const goals = useApp((s) => s.goals);
  const categories = useApp((s) => s.categories);
  const accounts = useApp((s) => s.accounts);
  const postings = useApp((s) => s.postings);
  const liabilities = useApp((s) => s.liabilities);
  const ghost = useApp((s) => s.ghost);
  const fmt = useFmt();
  const now = useNow(60_000);

  const data = useMemo(() => {
    if (!now) return null;
    const guard = savingsDrawdown(txns, recurring, goals, now, liabilities);
    const month = currentMonth(now);
    const wantIds = new Set(categories.filter((c) => categoryKind(c) === 'want').map((c) => c.id));
    let wants = ZERO;
    for (const t of txns) {
      if (t.type === 'expense' && wantIds.has(t.categoryId) && t.date >= month.start && t.date <= now) {
        wants = wants.plus(D(t.amount));
      }
    }
    const owed = receivables(accounts, postings);
    // EMIs still to pay before month end; card bills are not spending.
    const emisDue = liabilityDues(liabilities.filter(isInstalment), now + 1, month.end)
      .reduce((s, d) => s.plus(d.amount), ZERO);
    return { guard, wants, owed, emisDue };
  }, [txns, recurring, goals, categories, accounts, postings, liabilities, now]);

  if (!data) return null;
  const { guard, wants, owed, emisDue } = data;
  const owedTotal = owed.reduce((s, r) => s.plus(r.balance), ZERO);
  const money = (v: Parameters<typeof fmt.money>[0]) => (ghost ? '••••' : fmt.money(v));

  const tone = guard.status === 'ok' ? 'var(--success)' : guard.status === 'at_risk' ? 'var(--warning)' : 'var(--danger)';
  const Icon = guard.status === 'ok' ? ShieldCheck : guard.status === 'at_risk' ? ShieldAlert : TriangleAlert;
  const headline = guard.status === 'ok'
    ? 'On track'
    : guard.status === 'at_risk'
      ? money(guard.projected)
      : money(guard.fromEmergencyFund.gt(guard.drawnSoFar) ? guard.fromEmergencyFund : guard.drawnSoFar);
  const line = guard.status === 'ok'
    ? "This month's spending fits inside this month's income."
    : guard.status === 'at_risk'
      ? "At this pace, that much will come out of savings by month end."
      : guard.fromEmergencyFund.gt(0)
        ? `Paid from your Emergency Fund this month${guard.drawnSoFar.gt(0) ? `, and ${money(guard.drawnSoFar)} past your income` : ''}.`
        : "Already spent past this month's income.";

  return (
    <GlassCard>
      <div className="flex items-baseline justify-between mb-3">
        <CardTitle info="dashboard.savingsGuard" className="fs-17 font-medium tracking-[-0.01em]">Savings this month</CardTitle>
        <Link href="/budget" className="fs-12.5 font-semibold text-ink-soft">Budget</Link>
      </div>
      <div className="flex items-center gap-3">
        <span className="grid place-items-center w-10 h-10 rounded-full shrink-0"
          style={{ background: `color-mix(in srgb, ${tone} 14%, transparent)`, color: tone }}>
          <Icon size={19} aria-hidden />
        </span>
        <span data-testid="savings-guard-status" data-status={guard.status}
          className="fs-26 font-light tracking-[-0.03em] leading-none tnum">{headline}</span>
      </div>
      <p className="mt-2 fs-12.5 text-muted">{line}</p>
      <p className="tray mt-3 px-3 py-2.5 flex items-baseline justify-between fs-13">
        <span className="text-ink-soft">Spent on wants</span>
        <span className="tnum font-medium">{money(wants)}</span>
      </p>
      {emisDue.gt(0) && (
        <Link href="/liabilities" data-testid="savings-guard-emis"
          className="mt-2 flex items-baseline justify-between fs-12.5 text-ink-soft hover:text-ink">
          <span>EMIs still due this month</span>
          <span className="tnum font-medium">{money(emisDue)}</span>
        </Link>
      )}
      {owed.length > 0 && (
        <Link href="/accounts" className="mt-2 flex items-baseline justify-between fs-12.5 text-ink-soft hover:text-ink">
          <span className="truncate">
            To get back · {owed.slice(0, 2).map((r) => r.account.name).join(', ')}{owed.length > 2 ? ` +${owed.length - 2}` : ''}
          </span>
          <span className="tnum font-medium">{money(owedTotal)}</span>
        </Link>
      )}
    </GlassCard>
  );
}
