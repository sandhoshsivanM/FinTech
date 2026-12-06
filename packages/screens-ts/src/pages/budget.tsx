'use client';
import clsx from 'clsx';
import { CategoryIcon } from '@khazana/ui/CategoryIcon';
import { useState, useMemo } from 'react';
import { PiggyBank, Pencil, Trash2, Plus, Check, X } from 'lucide-react';
import { useApp, uid } from '@khazana/screens/store';
import { D, ZERO } from '@khazana/domain/money';
import { useFmt } from '@khazana/screens/lib/useFmt';
import { STORE } from '@khazana/domain/types';
import {
  spentForCategory, evaluateBudget, budgetRollover, DEFAULT_ALERT_THRESHOLD_PCT,
} from '@khazana/domain/finance';
import { currentMonth, type DateRange } from '@khazana/domain/period';
import { MonthNav } from '@khazana/screens/components/MonthNav';
import { useNow } from '@khazana/screens/lib/useNow';
import {
  PageIntro, GlassCard, SectionHeader, EmptyState, Donut,
  Button, Field, Input, Select, ProgressBar, StatStrip,
} from '@khazana/ui/ui';
import { useConfirm } from '@khazana/screens/components/Confirm';
import { categoryKind } from '@khazana/domain/categoryKind';
import type { CategoryKind } from '@khazana/domain/types';
import { Segmented } from '@khazana/ui/ui';

const KIND_OPTIONS: { value: CategoryKind; label: string }[] = [
  { value: 'need', label: 'Need' },
  { value: 'want', label: 'Want' },
  { value: 'save', label: 'Save' },
];

// ---- Status pill ----
function StatusPill({ status }: { status: 'ok' | 'warning' | 'over' }) {
  const cfg = {
    ok: { label: 'On track', bg: 'bg-income/12', text: 'text-income' },
    warning: { label: 'Warning', bg: 'bg-warn/12', text: 'text-warn' },
    over: { label: 'Over budget', bg: 'bg-expense/12', text: 'text-expense' },
  }[status];
  return (
    <span className={`inline-flex items-center whitespace-nowrap px-2 py-0.5 rounded-full fs-11 font-semibold ${cfg.bg} ${cfg.text}`}>
      {cfg.label}
    </span>
  );
}

// ---- Inline edit row ----
interface EditState {
  amountLimit: string;
  alertThresholdPct: string;
}

export default function BudgetPage() {
  const txns = useApp((s) => s.txns);
  const categories = useApp((s) => s.categories);
  const budgets = useApp((s) => s.budgets);
  const ghost = useApp((s) => s.ghost);
  const vaultId = useApp((s) => s.vaultId);
  const put = useApp((s) => s.put);
  const del = useApp((s) => s.del);
  const confirm = useConfirm();

  const fmt = useFmt();

  // Tied to the clock, not memoised on mount: a tab left open overnight into a
  // new month used to keep showing the old month's window under a "this month"
  // heading.
  // `useNow` reports 0 until its first tick; falling back to the default keeps
  // the prerender on the real current month rather than January 1970.
  const now = useNow(60_000);
  // `null` means "follow the clock", so a tab left open rolls into the new
  // month on its own; picking a month pins it until the user comes back.
  const [pinned, setPinned] = useState<DateRange | null>(null);
  const month = useMemo(() => pinned ?? currentMonth(now || undefined), [pinned, now]);

  // Per-budget evaluated progress
  const evaluated = useMemo(() =>
    budgets.map((b) => {
      const spent = spentForCategory(txns, b.categoryId, month);
      const rollover = budgetRollover(b, txns, month);
      return {
        ...evaluateBudget(b, spent, rollover),
        catName: categories.find((c) => c.id === b.categoryId)?.name ?? 'Unknown',
        catIcon: categories.find((c) => c.id === b.categoryId)?.icon,
      };
    }),
    [budgets, txns, categories, month],
  );

  // Summary totals. Budgeted counts rollover, so it matches what the per-budget
  // rows are measured against.
  const totalBudgeted = useMemo(() =>
    evaluated.reduce((s, e) => s.plus(e.limit), ZERO),
    [evaluated],
  );
  const totalSpent = useMemo(() =>
    evaluated.reduce((s, e) => s.plus(e.spent), ZERO),
    [evaluated],
  );
  const totalRemaining = totalBudgeted.minus(totalSpent);

  /**
   * Envelope slices — actual spend per category, biggest first.
   *
   * Spend, not budget: a donut of the limits someone set would be a picture of
   * their intentions. The point of the figure is where the money went.
   */
  const envelopeSegments = useMemo(
    () => evaluated
      .filter((e) => e.spent.gt(0))
      .map((e, i) => ({
        label: e.catName,
        value: e.spent.toNumber(),
        color: `var(--c${(i % 8) + 1})`,
      }))
      .sort((a, b) => b.value - a.value),
    [evaluated],
  );
  const overallFraction = totalBudgeted.isZero() ? 0 : totalSpent.div(totalBudgeted).toNumber();
  const overBudgetCount = useMemo(() => evaluated.filter((e) => e.status === 'over').length, [evaluated]);

  const mask = (s: string) => (ghost ? '••••••' : s);

  // Editing state
  const [editId, setEditId] = useState<string | null>(null);
  const [editState, setEditState] = useState<EditState>({ amountLimit: '', alertThresholdPct: '' });

  function startEdit(id: string, amountLimit: string, alertThresholdPct: number) {
    setEditId(id);
    setEditState({ amountLimit, alertThresholdPct: String(alertThresholdPct) });
  }

  async function saveEdit(budget: (typeof budgets)[number]) {
    const limit = parseFloat(editState.amountLimit);
    const pct = parseFloat(editState.alertThresholdPct);
    if (isNaN(limit) || limit <= 0) return;
    await put(STORE.budget, {
      ...budget,
      amountLimit: D(limit).toString(),
      alertThresholdPct: isNaN(pct) ? budget.alertThresholdPct : Math.min(100, Math.max(0, pct)),
      vaultId,
    });
    setEditId(null);
  }

  async function deleteBudget(id: string) {
    if (!(await confirm({ title: 'Delete this budget?', confirmLabel: 'Delete', danger: true }))) return;
    await del(STORE.budget, id);
  }

  // Add form
  const [showAdd, setShowAdd] = useState(false);
  const [addCategoryId, setAddCategoryId] = useState('');
  const [addLimit, setAddLimit] = useState('');
  const [addThreshold, setAddThreshold] = useState(String(DEFAULT_ALERT_THRESHOLD_PCT));
  const [addRollover, setAddRollover] = useState(false);

  // Categories not already budgeted
  // Categories money is spent in. One that has only ever held income (Salary)
  // is not a spending choice, so it is not offered a need/want label.
  const spendCategories = useMemo(() => {
    const incomeOnly = new Set<string>();
    const spent = new Set<string>();
    for (const t of txns) (t.type === 'income' ? incomeOnly : spent).add(t.categoryId);
    return categories.filter((c) => spent.has(c.id) || !incomeOnly.has(c.id));
  }, [categories, txns]);

  const availableCategories = useMemo(() => {
    const budgetedIds = new Set(budgets.map((b) => b.categoryId));
    return categories.filter((c) => !budgetedIds.has(c.id));
  }, [categories, budgets]);

  async function handleAddBudget() {
    const limit = parseFloat(addLimit);
    if (!addCategoryId || isNaN(limit) || limit <= 0) return;
    const pct = parseFloat(addThreshold);
    await put(STORE.budget, {
      id: uid(),
      vaultId,
      categoryId: addCategoryId,
      amountLimit: D(limit).toString(),
      rolloverEnabled: addRollover,
      alertThresholdPct: isNaN(pct) ? DEFAULT_ALERT_THRESHOLD_PCT : Math.min(100, Math.max(1, pct)),
    });
    setAddCategoryId('');
    setAddLimit('');
    setAddThreshold(String(DEFAULT_ALERT_THRESHOLD_PCT));
    setAddRollover(false);
    setShowAdd(false);
  }

  const usedPct = totalBudgeted.isZero()
    ? '—'
    : `${Math.round(overallFraction * 100)}%`;

  return (
    <div className="space-y-6">
      <PageIntro
        title="Budget"
        subtitle={`${budgets.length} budget${budgets.length !== 1 ? 's' : ''} · ${month.label} · Monthly`}
        action={
          <div className="flex items-center gap-3 flex-wrap">
            <MonthNav
              month={month}
              now={now || undefined}
              onChange={(m) => setPinned(m.start === currentMonth(now || undefined).start ? null : m)}
            />
            <Button variant="primary" onClick={() => { setShowAdd(true); }}>
              <Plus size={16} /> Add Budget
            </Button>
          </div>
        }
      />

      {/* StatStrip — 4-metric summary */}
      {budgets.length > 0 && (
        <StatStrip
          items={[
            {
              label: 'Budgeted',
              value: mask(fmt.money(totalBudgeted)),
              sub: `${budgets.length} categor${budgets.length !== 1 ? 'ies' : 'y'}`,
            },
            {
              label: 'Spent',
              value: mask(fmt.money(totalSpent)),
              sub: `${usedPct} of budget`,
              accent: overallFraction > 1 ? 'var(--expense)' : undefined,
            },
            {
              label: 'Remaining',
              value: mask(fmt.money(totalRemaining.abs())),
              sub: totalRemaining.gte(0) ? 'available' : 'over limit',
              accent: totalRemaining.lt(0) ? 'var(--expense)' : 'var(--income)',
            },
            {
              label: 'Over budget',
              value: String(overBudgetCount),
              sub: overBudgetCount === 0 ? 'all on track' : `categor${overBudgetCount !== 1 ? 'ies' : 'y'} exceeded`,
              accent: overBudgetCount > 0 ? 'var(--expense)' : undefined,
            },
          ]}
        />
      )}

      {/* Envelope donut — spend by category against the total budgeted, so the
          per-category reading and the overall one sit on one screen instead of
          making the reader add up twenty bars to find out where they stand. */}
      {budgets.length > 0 && (
        <GlassCard>
          <SectionHeader title="Envelopes" info="budget.envelopes" />
          <p className="-mt-2 mb-3 text-xs text-muted">Spend by category against the total budgeted.</p>
          <div className="grid place-items-center">
            <Donut
              segments={envelopeSegments}
              size={220}
              stroke={30}
              maxSlices={7}
              centerText={mask(fmt.money(totalSpent))}
              centerSub={`of ${mask(fmt.money(totalBudgeted))}`}
              formatValue={(n) => mask(fmt.money(n))}
            />
          </div>
        </GlassCard>
      )}

      {/* 50/30/20 guidance card */}
      {budgets.length > 0 && (
        <GlassCard>
          <SectionHeader title="50/30/20 Guidance" info="budget.guidance" />
          <p className="text-xs text-muted mb-3">A simple framework: 50% Needs, 30% Wants, 20% Savings.</p>
          <div className="grid grid-cols-3 gap-3">
            {[
              { label: 'Needs', pct: 50, color: 'var(--data-blue)' },
              { label: 'Wants', pct: 30, color: 'var(--violet)' },
              { label: 'Savings', pct: 20, color: 'var(--income)' },
            ].map((item) => (
              <div key={item.label} className="text-center p-3 rounded-[var(--radius-panel)] bg-[var(--fill)]">
                <div className="text-lg font-light" style={{ color: item.color }}>{item.pct}%</div>
                <div className="text-xs text-ink-soft mt-0.5">{item.label}</div>
              </div>
            ))}
          </div>
        </GlassCard>
      )}

      {/* Need / want / save. The want bucket is what the app exists to surface. */}
      {spendCategories.length > 0 && (
        <GlassCard>
          <SectionHeader title="What counts as a want" info="budget.wants" />
          <p className="text-xs text-muted mb-3">
            Wants are the spending you could cut. Label each category once; the dashboard and the savings warning use it.
          </p>
          <ul className="grid gap-2.5">
            {spendCategories.map((c) => {
              const kind = categoryKind(c);
              const noLimit = kind === 'want' && !budgets.some((b) => b.categoryId === c.id);
              return (
                <li key={c.id} className="flex flex-wrap items-center gap-x-3 gap-y-1.5">
                  <CategoryIcon name={c.icon} size={26} />
                  <span className="fs-13.5 font-medium min-w-[7rem] mr-auto">{c.name}</span>
                  {noLimit && (
                    <button type="button" onClick={() => { setAddCategoryId(c.id); setShowAdd(true); }}
                      className="focus-ring fs-12 font-semibold text-[var(--warning)] hover:underline">
                      No limit yet · add one
                    </button>
                  )}
                  <Segmented<CategoryKind>
                    options={KIND_OPTIONS}
                    value={(kind ?? '') as CategoryKind}
                    onChange={(k) => put(STORE.category, { ...c, kind: k })}
                  />
                </li>
              );
            })}
          </ul>
        </GlassCard>
      )}

      {/* Per-category budgets — 2-col grid on large screens */}
      {budgets.length === 0 ? (
        <GlassCard>
          <EmptyState
            icon={<PiggyBank size={22} />}
            title="No budgets yet"
            hint="Set spending limits per category to track where your money goes each month."
            action={
              <Button variant="soft" onClick={() => setShowAdd(true)}>
                <Plus size={15} /> Add Budget
              </Button>
            }
          />
        </GlassCard>
      ) : (
        <div className="grid lg:grid-cols-2 gap-4">
          {evaluated.map(({ budget, spent, remaining, fraction, status, catName, catIcon }) => {
            const isEditing = editId === budget.id;
            return (
              <GlassCard
                key={budget.id}
                // A one-off nudge when a budget is over: noticed, not nagging.
                className={clsx('p-0 overflow-hidden', status === 'over' && 'animate-[kz-shake_.5s_var(--ease)_.4s_1]')}
              >
                <div className="px-5 py-4">
                  {isEditing ? (
                    <div className="space-y-3">
                      <div className="font-semibold text-sm">{catName}</div>
                      <div className="grid grid-cols-2 gap-3">
                        <Field label="Monthly Limit">
                          <Input
                            type="number"
                            min="1"
                            step="1"
                            value={editState.amountLimit}
                            onChange={(e) => setEditState((s) => ({ ...s, amountLimit: e.target.value }))}
                          />
                        </Field>
                        <Field label="Alert at (%)">
                          <Input
                            type="number"
                            min="1"
                            max="100"
                            step="1"
                            value={editState.alertThresholdPct}
                            onChange={(e) => setEditState((s) => ({ ...s, alertThresholdPct: e.target.value }))}
                          />
                        </Field>
                      </div>
                      <div className="flex gap-2">
                        <Button variant="primary" onClick={() => saveEdit(budget)}>
                          <Check size={14} /> Save
                        </Button>
                        <Button variant="ghost" onClick={() => setEditId(null)}>
                          <X size={14} /> Cancel
                        </Button>
                      </div>
                    </div>
                  ) : (
                    <div>
                      {/* Header row: category name + pill + actions */}
                      <div className="flex items-center justify-between mb-2.5">
                        <div className="flex items-center gap-2.5 min-w-0">
                          <CategoryIcon name={catIcon} size={34} />
                          <span className="font-semibold text-sm truncate">{catName}</span>
                          <StatusPill status={status} />
                        </div>
                        <div className="flex items-center gap-1 shrink-0 ml-2">
                          <button
                            type="button"
                            className="focus-ring grid place-items-center w-8 h-8 rounded-full bg-[var(--card-2)] shadow-[0_2px_6px_-3px_rgba(0,0,0,0.25)] transition text-ink-soft hover:text-ink"
                            aria-label="Edit budget"
                            onClick={() => startEdit(budget.id, budget.amountLimit, budget.alertThresholdPct)}
                          >
                            <Pencil size={14} />
                          </button>
                          <button
                            type="button"
                            className="focus-ring grid place-items-center w-8 h-8 rounded-full bg-[var(--card-2)] shadow-[0_2px_6px_-3px_rgba(0,0,0,0.25)] transition text-muted hover:text-expense"
                            aria-label="Delete budget"
                            onClick={() => deleteBudget(budget.id)}
                          >
                            <Trash2 size={14} />
                          </button>
                        </div>
                      </div>

                      <ProgressBar fraction={fraction} />

                      {/* Spent / limit / remaining row */}
                      <div className="flex items-center justify-between mt-2 text-xs tnum">
                        <span className="text-muted">
                          <span style={{ color: 'var(--expense)' }}>{mask(fmt.money(spent))}</span>
                          {' '}spent
                        </span>
                        <span className="text-muted">
                          limit{' '}
                          <span className="text-ink font-semibold">{mask(fmt.money(D(budget.amountLimit)))}</span>
                        </span>
                        <span
                          className="font-semibold whitespace-nowrap"
                          style={{ color: remaining.gte(0) ? 'var(--income)' : 'var(--expense)' }}
                        >
                          {mask(fmt.money(remaining.abs()))}{' '}{remaining.gte(0) ? 'left' : 'over'}
                        </span>
                      </div>
                    </div>
                  )}
                </div>
              </GlassCard>
            );
          })}
        </div>
      )}

      {/* Add budget form */}
      {showAdd && (
        <GlassCard>
          <SectionHeader title="New Budget" info="budget.newBudget" />
          {availableCategories.length === 0 ? (
            <p className="text-sm text-muted py-2">All categories already have a budget.</p>
          ) : (
            <div className="space-y-4">
              <Field label="Category">
                <Select value={addCategoryId} onChange={(e) => setAddCategoryId(e.target.value)}>
                  <option value="">Select category…</option>
                  {availableCategories.map((c) => (
                    <option key={c.id} value={c.id}>{c.name}</option>
                  ))}
                </Select>
              </Field>
              <div className="grid grid-cols-2 gap-4">
                <Field label="Monthly Limit">
                  <Input
                    type="number"
                    min="1"
                    step="1"
                    placeholder="e.g. 5000"
                    value={addLimit}
                    onChange={(e) => setAddLimit(e.target.value)}
                  />
                </Field>
                <Field label="Alert threshold (%)" hint="Warn at this share of the limit">
                  <Input
                    type="number"
                    min="1"
                    max="100"
                    step="1"
                    placeholder="90"
                    value={addThreshold}
                    onChange={(e) => setAddThreshold(e.target.value)}
                  />
                </Field>
              </div>
              {/* Off by default (§4.3): rollover changes what next month's limit
                  means, so it is opted into per category rather than assumed. */}
              <label className="flex items-start gap-3 text-sm cursor-pointer">
                <input
                  type="checkbox"
                  className="mt-0.5"
                  checked={addRollover}
                  onChange={(e) => setAddRollover(e.target.checked)}
                />
                <span>
                  Roll over what is left
                  <span className="block text-xs text-muted">
                    Adds last month&rsquo;s unspent amount to this month&rsquo;s limit. Overspending
                    is never carried forward.
                  </span>
                </span>
              </label>
              <div className="flex gap-3">
                <Button
                  variant="primary"
                  disabled={!addCategoryId || !addLimit}
                  onClick={handleAddBudget}
                >
                  <Plus size={15} /> Save Budget
                </Button>
                <Button variant="ghost" onClick={() => setShowAdd(false)}>
                  Cancel
                </Button>
              </div>
            </div>
          )}
        </GlassCard>
      )}
    </div>
  );
}
