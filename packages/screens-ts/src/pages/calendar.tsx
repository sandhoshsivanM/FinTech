'use client';
import { useEffect, useMemo, useState } from 'react';
import { ChevronLeft, ChevronRight, Paperclip } from 'lucide-react';
import { useApp } from '@khazana/screens/store';
import { D, ZERO } from '@khazana/domain/money';
import { useFmt } from '@khazana/screens/lib/useFmt';
import { aggregateByDay } from '@khazana/domain/calendarLedger';
import { spentForCategory, evaluateBudget, budgetRollover } from '@khazana/domain/finance';
import { forMonth } from '@khazana/domain/period';
import { PageIntro, GlassCard, ProgressBar } from '@khazana/ui/ui';
import { CategoryIcon } from '@khazana/ui/CategoryIcon';
import type { Txn } from '@khazana/domain/types';
import { formatLongDate } from '@khazana/screens/lib/dateFormat';
import { short } from '@khazana/screens/lib/format';
import { CardTitle, SectionInfo } from '@khazana/ui/Hint';

const pad = (n: number) => String(n).padStart(2, '0');
const dayKey = (y: number, m: number, d: number) => `${y}-${pad(m + 1)}-${pad(d)}`;
const WEEKDAYS = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

export default function CalendarPage() {
  const txns = useApp((s) => s.txns);
  const categories = useApp((s) => s.categories);
  const budgets = useApp((s) => s.budgets);
  const ghost = useApp((s) => s.ghost);
  const fmt = useFmt();
  const mask = (s: string) => (ghost ? '••••••' : s);

  const today = new Date();
  const [cursor, setCursor] = useState(() => new Date(today.getFullYear(), today.getMonth(), 1));
  const [selected, setSelected] = useState<string | null>(null);

  // `?day=yyyy-MM-dd` opens on that day — the dashboard's Daily spending card
  // links here when a day is tapped twice. Read after mount, so the static
  // export and the first client render agree.
  useEffect(() => {
    const day = new URLSearchParams(window.location.search).get('day');
    const m = day ? /^(\d{4})-(\d{2})-(\d{2})$/.exec(day) : null;
    if (!m) return;
    setCursor(new Date(Number(m[1]), Number(m[2]) - 1, 1));
    setSelected(day);
  }, []);

  const ledgers = useMemo(() => aggregateByDay(txns), [txns]);

  const year = cursor.getFullYear();
  const month = cursor.getMonth();
  const daysInMonth = new Date(year, month + 1, 0).getDate();
  const leadingBlanks = (new Date(year, month, 1).getDay() + 6) % 7; // Monday-first
  const monthLabel = cursor.toLocaleString(undefined, { month: 'long', year: 'numeric' });

  const monthTotals = useMemo(() => {
    const prefix = `${year}-${pad(month + 1)}`;
    let income = ZERO;
    let expense = ZERO;
    for (const [k, v] of ledgers) {
      if (!k.startsWith(prefix)) continue;
      income = income.plus(v.income);
      expense = expense.plus(v.expense);
    }
    return { income, expense, net: income.minus(expense) };
  }, [ledgers, year, month]);

  const dayTxns = useMemo<Txn[]>(() => {
    if (!selected) return [];
    return txns
      .filter((t) => {
        const d = new Date(t.date);
        return dayKey(d.getFullYear(), d.getMonth(), d.getDate()) === selected;
      })
      .sort((a, b) => b.date - a.date);
  }, [txns, selected]);

  const shift = (delta: number) => {
    setSelected(null);
    setCursor(new Date(year, month + delta, 1));
  };

  const catName = (id: string) => categories.find((c) => c.id === id)?.name ?? 'Category';

  const grid = (
    <GlassCard className="p-4">
      <div className="flex items-center justify-between mb-3">
        <button aria-label="Previous month" onClick={() => shift(-1)} className="focus-ring grid place-items-center w-9 h-9 rounded-full bg-[var(--card-2)] shadow-[0_3px_10px_-4px_rgba(0,0,0,0.2)]">
          <ChevronLeft size={18} />
        </button>
        <div className="flex items-center gap-1.5 min-w-0">
          <div className="fs-16 font-medium">{monthLabel}</div>
          <SectionInfo k="calendar.monthGrid" />
        </div>
        <button aria-label="Next month" onClick={() => shift(1)} className="focus-ring grid place-items-center w-9 h-9 rounded-full bg-[var(--card-2)] shadow-[0_3px_10px_-4px_rgba(0,0,0,0.2)]">
          <ChevronRight size={18} />
        </button>
      </div>
      <div className="grid grid-cols-7 gap-1.5">
        {WEEKDAYS.map((w, i) => (
          <div key={i} className="text-center fs-11 text-muted py-1">{w}</div>
        ))}
        {Array.from({ length: leadingBlanks }).map((_, i) => <div key={`b${i}`} />)}
        {Array.from({ length: daysInMonth }).map((_, i) => {
          const day = i + 1;
          const key = dayKey(year, month, day);
          const led = ledgers.get(key);
          const isToday = today.getFullYear() === year && today.getMonth() === month && today.getDate() === day;
          const isSelected = selected === key;
          // Dimmed, not hidden: the shape of the month stays intact while
          // nothing suggests data exists where it cannot.
          const isFuture = new Date(year, month, day) > today && !isToday;
          const income = led?.income ?? ZERO;
          const expense = led?.expense ?? ZERO;
          return (
            <button
              key={key}
              onClick={() => setSelected(key)}
              style={isFuture ? { opacity: 0.42 } : undefined}
              className={`aspect-square rounded-[12px] p-1 flex flex-col items-start text-left transition-colors ${
                isSelected ? 'bg-primary text-[var(--primary-fg)] shadow-[0_6px_14px_-8px_rgba(0,0,0,0.5)]'
                : isToday ? 'bg-[color-mix(in_srgb,var(--data-blue)_10%,transparent)]'
                : 'bg-[var(--card-2)] hover:bg-[var(--fill)]'
              }`}
            >
              <div className="flex w-full items-center justify-between">
                <span className="fs-11">{day}</span>
                {led?.hasAttachment && <Paperclip size={10} className="text-muted" />}
              </div>
              {/* Both figures, income above expense. A pair of coloured dots
                  said only "something happened here", so a ₹200 coffee and a
                  ₹2 L transfer looked identical — and a single net figure
                  would hide a heavy day that happened to balance. */}
              <div className="mt-auto w-full leading-[1.15]">
                {income.gt(0) && (
                  <div className={`truncate fs-9.5 font-semibold tnum ${isSelected ? '' : 'text-[var(--data-green-ink)]'}`}>
                    {mask(short(income.toNumber(), fmt.symbol))}
                  </div>
                )}
                {expense.gt(0) && (
                  <div className={`truncate fs-9.5 font-semibold tnum ${isSelected ? 'opacity-80' : 'text-[var(--data-rose)]'}`}>
                    {mask(short(expense.toNumber(), fmt.symbol))}
                  </div>
                )}
              </div>
            </button>
          );
        })}
      </div>
    </GlassCard>
  );

  const monthSummary = (
    <GlassCard className="p-4">
      <CardTitle info="calendar.thisMonth" className="fs-16 font-medium" wrapClassName="mb-2">This month</CardTitle>
      <Row label="Income" value={mask(fmt.money(monthTotals.income))} cls="text-[var(--data-green-ink)]" />
      <Row label="Expense" value={mask(fmt.money(monthTotals.expense))} cls="text-[var(--data-rose)]" />
      <div className="border-t border-[var(--line)] my-2" />
      <Row label="Net" value={mask(fmt.money(monthTotals.net))} cls={monthTotals.net.gte(0) ? 'text-[var(--data-green-ink)]' : 'text-[var(--data-rose)]'} />
    </GlassCard>
  );

  const dayPanel = (
    <GlassCard className="p-4">
      <div className="flex items-center gap-1.5 min-w-0 mb-2">
        <div className="fs-16 font-medium">
          {selected ? formatLongDate(new Date(`${selected}T00:00:00`)) : 'Select a day'}
        </div>
        <SectionInfo k="calendar.day" />
      </div>
      {!selected ? (
        <div className="text-sm text-muted">Tap a day to see its ledger.</div>
      ) : dayTxns.length === 0 ? (
        <div className="text-sm text-muted">No transactions on this day.</div>
      ) : (
        <div className="space-y-2.5">
          {dayTxns.map((t) => (
            <div key={t.id} className="flex items-center gap-3">
              <CategoryIcon name={categories.find((c) => c.id === t.categoryId)?.icon} size={36} />
              <div className="min-w-0 flex-1">
                <div className="truncate text-sm">{t.merchant || catName(t.categoryId)}</div>
                <div className="fs-11 text-muted flex items-center gap-1">
                  {catName(t.categoryId)}
                  {t.attachmentRef && <Paperclip size={10} />}
                </div>
              </div>
              <div className={`text-sm font-semibold tnum whitespace-nowrap ${
                t.type === 'investment' ? 'text-muted' : t.type === 'income' ? 'text-[var(--data-green-ink)]' : 'text-[var(--data-rose)]'
              }`}>
                {mask(fmt.signed(D(t.amount), t.type === 'income'))}
              </div>
            </div>
          ))}
        </div>
      )}
    </GlassCard>
  );

  const budgetPanel = (() => {
    const month = forMonth(cursor.getTime());
    const rows = budgets.map((b) => {
      const spent = spentForCategory(txns, b.categoryId, month);
      return { b, prog: evaluateBudget(b, spent, budgetRollover(b, txns, month)) };
    });
    if (rows.length === 0) return null;
    return (
      <GlassCard className="p-4">
        <CardTitle info="calendar.budgets" className="fs-16 font-medium" wrapClassName="mb-3">Budgets</CardTitle>
        <div className="tray p-3 space-y-3">
          {rows.map(({ b, prog }) => (
            <div key={b.id}>
              <div className="flex items-center justify-between text-sm mb-1">
                <span>{catName(b.categoryId)}</span>
                <span className="fs-11 text-muted">
                  {mask(fmt.money(prog.spent))} / {mask(fmt.money(D(b.amountLimit)))}
                </span>
              </div>
              <ProgressBar fraction={prog.fraction} />
            </div>
          ))}
        </div>
      </GlassCard>
    );
  })();

  return (
    <div className="space-y-6">
      <PageIntro title="Calendar" subtitle="Day-by-day income, spending and budgets." />
      {/* Single column < md; sidebar · calendar · tracker ≥ md (PRD §10 adaptive). */}
      <div className="grid gap-4 md:grid-cols-[240px_1fr_320px]">
        <div className="space-y-4">{monthSummary}</div>
        <div>{grid}</div>
        <div className="space-y-4">
          {dayPanel}
          {budgetPanel}
        </div>
      </div>
    </div>
  );
}

function Row({ label, value, cls }: { label: string; value: string; cls?: string }) {
  return (
    <div className="flex items-center justify-between py-0.5 text-sm">
      <span className="text-ink-soft">{label}</span>
      <span className={`font-semibold tnum ${cls ?? ''}`}>{value}</span>
    </div>
  );
}
