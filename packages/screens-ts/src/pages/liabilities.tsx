'use client';
import { useState, useMemo } from 'react';
import { CreditCard, Landmark, Trash2, Plus, AlertTriangle, Pencil, ShoppingBag } from 'lucide-react';
import { Hint } from '@khazana/ui/Hint';
import type { TermKey } from '@khazana/ui/glossary';
import { useApp, uid } from '@khazana/screens/store';
import { D, ZERO } from '@khazana/domain/money';
import { useFmt } from '@khazana/screens/lib/useFmt';
import { STORE, type Liability, type LiabilityKind } from '@khazana/domain/types';
import {
  coveredByRecurring, isInstalment, liabilityDues, monthlyPayment, newLoanImpact,
} from '@khazana/domain/liabilityDues';
import { savingsDrawdown } from '@khazana/domain/savingsGuard';
import { useNow } from '@khazana/screens/lib/useNow';
import { formatDate } from '@khazana/screens/lib/dateFormat';
import { CardTitle } from '@khazana/ui/Hint';
import { simulatePayoff, type PayoffStrategy } from '@khazana/domain/finance';
import {
  PageIntro, GlassCard, SectionHeader, EmptyState,
  Button, Field, Input, Select, Segmented, ProgressBar,
} from '@khazana/ui/ui';
import { useConfirm } from '@khazana/screens/components/Confirm';

// ---- Kind badge ----
const KIND_ICON = { credit_card: CreditCard, loan: Landmark, bnpl: ShoppingBag } as const;
const KIND_LABEL: Record<LiabilityKind, string> = { credit_card: 'Credit Card', loan: 'Loan', bnpl: 'Pay later' };

function KindBadge({ kind }: { kind: LiabilityKind }) {
  const isCc = kind === 'credit_card';
  const Icon = KIND_ICON[kind] ?? Landmark;
  return (
    <span
      className={`inline-flex items-center gap-1 px-2 py-0.5 rounded-full fs-11 font-semibold ${isCc ? 'bg-violet/12 text-violet' : 'bg-accent/12 text-accent'}`}
    >
      <Icon size={10} />
      {KIND_LABEL[kind] ?? 'Loan'}
    </span>
  );
}

const DAY_MS = 86_400_000;

/** Whole number in 1..max from a form field, or undefined. */
const intIn = (raw: string, max: number) => {
  const n = parseInt(raw, 10);
  return Number.isFinite(n) && n >= 1 && n <= max ? n : undefined;
};

// ---- Format months as "Xy Ym" ----
function formatMonths(m: number): string {
  if (m <= 0) return '0 months';
  const y = Math.floor(m / 12);
  const mo = m % 12;
  const parts: string[] = [];
  if (y > 0) parts.push(`${y}y`);
  if (mo > 0) parts.push(`${mo}m`);
  return parts.join(' ');
}

const KIND_OPTIONS: { value: LiabilityKind; label: string }[] = [
  { value: 'credit_card', label: 'Credit Card' },
  { value: 'loan', label: 'Loan' },
  { value: 'bnpl', label: 'Pay later' },
];

const STRATEGY_OPTIONS: { value: PayoffStrategy; label: string }[] = [
  { value: 'avalanche', label: 'Avalanche' },
  { value: 'snowball', label: 'Snowball' },
];

function SummaryTile({ label, value, sub, accent, term }: {
  label: string; value: string; sub?: string; accent?: string; term?: TermKey;
}) {
  return (
    <div className="px-5 py-4">
      <div className="flex items-center gap-1">
        <div className="eyebrow">{label}</div>
        {term && <Hint term={term} className="shrink-0" />}
      </div>
      <div className="mt-1.5 fs-22 font-light tracking-tight tnum" style={accent ? { color: accent } : undefined}>{value}</div>
      {sub && <div className="fs-11.5 text-muted mt-0.5">{sub}</div>}
    </div>
  );
}

export default function LiabilitiesPage() {
  const liabilities = useApp((s) => s.liabilities);
  const txns = useApp((s) => s.txns);
  const recurring = useApp((s) => s.recurring);
  const goals = useApp((s) => s.goals);
  const now = useNow(60_000);
  const ghost = useApp((s) => s.ghost);
  const vaultId = useApp((s) => s.vaultId);
  const put = useApp((s) => s.put);
  const del = useApp((s) => s.del);
  const confirm = useConfirm();

  const fmt = useFmt();
  const mask = (s: string) => (ghost ? '••••••' : s);

  // Delete
  async function deleteLiability(id: string) {
    if (!(await confirm({ title: 'Delete this liability?', confirmLabel: 'Delete', danger: true }))) return;
    await del(STORE.liability, id);
  }

  // Add / Edit form state
  const [showAdd, setShowAdd] = useState(false);
  const [editingId, setEditingId] = useState<string | null>(null);
  const [addName, setAddName] = useState('');
  const [addKind, setAddKind] = useState<LiabilityKind>('loan');
  const [addPrincipal, setAddPrincipal] = useState('');
  const [addApr, setAddApr] = useState('');
  const [addTermMonths, setAddTermMonths] = useState('');
  const [addCreditLimit, setAddCreditLimit] = useState('');
  const [addLender, setAddLender] = useState('');
  const [addEmi, setAddEmi] = useState('');
  const [addDueDay, setAddDueDay] = useState('');
  const [addLeft, setAddLeft] = useState('');
  const [addStatementDay, setAddStatementDay] = useState('');

  function resetForm() {
    setAddName('');
    setAddKind('loan');
    setAddPrincipal('');
    setAddApr('');
    setAddTermMonths('');
    setAddCreditLimit('');
    setAddLender('');
    setAddEmi('');
    setAddDueDay('');
    setAddLeft('');
    setAddStatementDay('');
    setEditingId(null);
    setShowAdd(false);
  }

  function startEdit(liabilityId: string) {
    const l = liabilities.find((x) => x.id === liabilityId);
    if (!l) return;
    setEditingId(liabilityId);
    setAddName(l.name);
    setAddKind(l.kind);
    setAddPrincipal(D(l.principal).toString());
    setAddApr(D(l.aprPct).toString());
    setAddTermMonths(l.termMonths ? String(l.termMonths) : '');
    setAddCreditLimit(l.creditLimit ? D(l.creditLimit).toString() : '');
    setAddLender(l.lender ?? '');
    setAddEmi(l.emiAmount ? D(l.emiAmount).toString() : '');
    setAddDueDay(l.dueDay ? String(l.dueDay) : '');
    setAddLeft(l.instalmentsLeft != null ? String(l.instalmentsLeft) : '');
    setAddStatementDay(l.statementDay ? String(l.statementDay) : '');
    setShowAdd(true);
  }

  /**
   * The form as a Liability, or null while it is not a valid one. Shared by
   * save and by the cost panel, so the panel always describes what Save writes.
   * An empty APR is 0: most pay-later loans charge no interest.
   */
  function draftFromForm(): Liability | null {
    const principal = parseFloat(addPrincipal);
    const aprPct = addApr.trim() === '' ? 0 : parseFloat(addApr);
    if (!addName.trim() || isNaN(principal) || principal <= 0 || isNaN(aprPct) || aprPct < 0) return null;
    const instalment = addKind !== 'credit_card';
    const termMonths = addKind === 'loan' ? intIn(addTermMonths, 600) : undefined;
    const creditLimit = addKind === 'credit_card' && addCreditLimit ? parseFloat(addCreditLimit) : undefined;
    const emiAmount = instalment && addEmi ? parseFloat(addEmi) : undefined;
    const left = instalment && addLeft.trim() !== '' ? parseInt(addLeft, 10) : undefined;
    return {
      id: editingId ?? 'draft',
      vaultId,
      name: addName.trim(),
      kind: addKind,
      principal: D(principal).toString(),
      aprPct: D(aprPct).toString(),
      termMonths,
      creditLimit: creditLimit && !isNaN(creditLimit) ? D(creditLimit).toString() : undefined,
      lender: instalment && addLender.trim() ? addLender.trim() : undefined,
      emiAmount: emiAmount && emiAmount > 0 ? D(emiAmount).toString() : undefined,
      dueDay: intIn(addDueDay, 31),
      instalmentsLeft: left != null && Number.isFinite(left) && left >= 0 ? left : undefined,
      statementDay: addKind === 'credit_card' ? intIn(addStatementDay, 31) : undefined,
    };
  }

  async function handleSaveLiability() {
    const draft = draftFromForm();
    if (!draft) return;
    await put(STORE.liability, { ...draft, id: editingId ?? uid() });
    resetForm();
  }

  // What a new or edited loan does to the month, shown before it is saved.
  const impact = useMemo(() => {
    if (!showAdd || addKind === 'credit_card' || !now) return null;
    const draft = draftFromForm();
    if (!draft) return null;
    const others = liabilities.filter((l) => l.id !== draft.id);
    const before = savingsDrawdown(txns, recurring, goals, now, others);
    const after = savingsDrawdown(txns, recurring, goals, now, [...others, draft]);
    const covering = coveredByRecurring(draft, recurring)
      ? recurring.find((r) => r.type === 'expense' && coveredByRecurring(draft, [r]))
      : undefined;
    return { ...newLoanImpact(liabilities, draft), before, after, covering };
    // draftFromForm reads only the form fields listed here.
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [showAdd, addKind, addName, addPrincipal, addApr, addTermMonths, addEmi, addLeft, addDueDay, addLender,
    editingId, liabilities, txns, recurring, goals, now]);

  // Portfolio-level debt metrics
  const m = useMemo(() => {
    const totalDebt = liabilities.reduce((s, l) => s.plus(D(l.principal)), ZERO);
    const loans = liabilities.filter(isInstalment);
    const cards = liabilities.filter((l) => l.kind === 'credit_card');
    const monthlyObligation = loans.reduce((s, l) => s.plus(monthlyPayment(l)), ZERO);
    const payLater = liabilities.filter((l) => l.kind === 'bnpl' && D(l.principal).gt(0));
    const payLaterTotal = payLater.reduce((s, l) => s.plus(D(l.principal)), ZERO);
    const ccBalance = cards.reduce((s, l) => s.plus(D(l.principal)), ZERO);
    const ccLimit = cards.reduce((s, l) => s.plus(D(l.creditLimit ?? '0')), ZERO);
    const utilPct = ccLimit.gt(0) ? Math.round(ccBalance.div(ccLimit).times(100).toNumber()) : null;
    const wAvgApr = totalDebt.gt(0)
      ? liabilities.reduce((s, l) => s + D(l.principal).times(D(l.aprPct)).toNumber(), 0) / totalDebt.toNumber()
      : 0;
    return {
      totalDebt, monthlyObligation, utilPct, wAvgApr, loans: loans.length, cards: cards.length,
      payLater: payLater.length, payLaterTotal,
    };
  }, [liabilities]);
  const totalDebt = m.totalDebt;

  // Payoff simulator state
  const [simBudget, setSimBudget] = useState('');
  const [simStrategy, setSimStrategy] = useState<PayoffStrategy>('avalanche');

  const simResult = useMemo(() => {
    const budget = parseFloat(simBudget);
    if (isNaN(budget) || budget <= 0 || liabilities.length === 0) return null;
    return simulatePayoff(liabilities, D(budget), simStrategy);
  }, [liabilities, simBudget, simStrategy]);

  return (
    <div className="space-y-6">
      <PageIntro
        title="Liabilities"
        subtitle={`${liabilities.length} liabilit${liabilities.length !== 1 ? 'ies' : 'y'} tracked`}
        action={
          <Button variant="primary" onClick={() => { setEditingId(null); setShowAdd(true); }}>
            <Plus size={16} /> Add Liability
          </Button>
        }
      />

      {m.payLater > 0 && (
        <div className="flex items-center gap-2">
          <span data-testid="pay-later-open" className="chip tnum">
            <ShoppingBag size={13} className="mr-1" />
            Pay-later open · {m.payLater} · {mask(fmt.money(m.payLaterTotal))}
          </span>
          <Hint term="liabilities.bnpl" className="shrink-0" />
        </div>
      )}

      {/* Debt summary strip */}
      {liabilities.length > 0 && (
        <GlassCard className="p-0 overflow-hidden">
          <div className="grid grid-cols-2 md:grid-cols-4 divide-x divide-y md:divide-y-0 divide-[var(--line)]">
            <SummaryTile label="Total outstanding" value={mask(fmt.money(m.totalDebt))} accent="var(--expense)" sub={`${m.loans} loan${m.loans !== 1 ? 's' : ''} · ${m.cards} card${m.cards !== 1 ? 's' : ''}`} />
            <SummaryTile label="Monthly obligation" value={mask(fmt.money(m.monthlyObligation))} sub="Loan and pay-later EMIs" />
            <SummaryTile label="Credit utilization" term="utilisation" value={m.utilPct == null ? '—' : `${m.utilPct}%`} accent={m.utilPct != null && m.utilPct > 70 ? 'var(--expense)' : m.utilPct != null && m.utilPct >= 30 ? 'var(--warn)' : 'var(--income)'} sub="Across credit cards" />
            <SummaryTile label="Avg interest rate" term="weightedApr" value={`${m.wAvgApr.toFixed(1)}%`} sub="Balance-weighted APR" />
          </div>
        </GlassCard>
      )}

      {/* Liability cards */}
      {liabilities.length === 0 ? (
        <GlassCard>
          <EmptyState
            icon={<CreditCard size={22} />}
            title="No liabilities"
            hint="Track credit cards and loans to see your total debt and plan payoff."
            action={
              <Button variant="soft" onClick={() => { setEditingId(null); setShowAdd(true); }}>
                <Plus size={15} /> Add Liability
              </Button>
            }
          />
        </GlassCard>
      ) : (
        <div className="grid sm:grid-cols-2 xl:grid-cols-3 gap-4">
          {liabilities.map((l) => {
            const principal = D(l.principal);
            const aprPct = D(l.aprPct);

            const pay = isInstalment(l) ? monthlyPayment(l) : null;
            const monthlyEmi = pay && pay.gt(0) ? pay : null;
            const next = now ? liabilityDues([l], now, now + 62 * DAY_MS)[0] : undefined;

            const utilizationFraction =
              l.kind === 'credit_card' && l.creditLimit
                ? Math.min(1, principal.div(D(l.creditLimit)).toNumber())
                : null;

            const utilizationPct =
              utilizationFraction !== null ? Math.round(utilizationFraction * 100) : null;

            return (
              <GlassCard key={l.id} className="flex flex-col gap-3">
                {/* Header */}
                <div className="flex items-start justify-between">
                  <div className="flex items-center gap-2">
                    <span
                      className="w-9 h-9 rounded-full grid place-items-center"
                      style={{
                        background: 'color-mix(in srgb, var(--data-blue) 14%, transparent)',
                        color: 'var(--data-blue)',
                      }}
                    >
                      {(() => { const I = KIND_ICON[l.kind] ?? Landmark; return <I size={17} />; })()}
                    </span>
                    <div>
                      <div className="font-semibold text-sm">{l.name}{l.lender && l.lender !== l.name ? <span className="text-muted font-normal"> · {l.lender}</span> : null}</div>
                      <KindBadge kind={l.kind} />
                    </div>
                  </div>
                  <div className="flex items-center gap-1">
                    <button
                      type="button"
                      className="focus-ring grid place-items-center w-8 h-8 rounded-full bg-[var(--card-2)] shadow-[0_2px_6px_-3px_rgba(0,0,0,0.25)] transition text-ink-soft hover:text-ink"
                      aria-label="Edit liability"
                      onClick={() => startEdit(l.id)}
                    >
                      <Pencil size={14} />
                    </button>
                    <button
                      type="button"
                      className="focus-ring grid place-items-center w-8 h-8 rounded-full bg-[var(--card-2)] shadow-[0_2px_6px_-3px_rgba(0,0,0,0.25)] transition text-muted hover:text-expense"
                      aria-label="Delete liability"
                      onClick={() => deleteLiability(l.id)}
                    >
                      <Trash2 size={14} />
                    </button>
                  </div>
                </div>

                {/* Principal + APR */}
                <div className="grid grid-cols-2 gap-3">
                  <div>
                    <div className="fs-11 text-muted">Balance</div>
                    <div className="font-semibold text-base tnum" style={{ color: 'var(--expense)' }}>
                      {mask(fmt.money(principal))}
                    </div>
                  </div>
                  <div>
                    <div className="fs-11 text-muted">APR</div>
                    <div className="font-semibold text-base tnum">{aprPct.toFixed(2)}%</div>
                  </div>
                </div>

                {/* Credit card utilization */}
                {l.kind === 'credit_card' && l.creditLimit && utilizationFraction !== null && (
                  <div>
                    <div className="flex items-center justify-between mb-1">
                      <span className="text-xs text-muted">Utilization</span>
                      <span
                        className="text-xs font-semibold tnum"
                        style={{ color: utilizationPct! > 70 ? 'var(--expense)' : utilizationPct! >= 30 ? 'var(--warn)' : 'var(--income)' }}
                      >
                        {utilizationPct}%
                      </span>
                    </div>
                    <ProgressBar fraction={utilizationFraction} />
                    <div className="fs-11 text-muted mt-1 tnum">
                      Limit: {mask(fmt.money(D(l.creditLimit)))}
                    </div>
                  </div>
                )}

                {/* Loan EMI */}
                {monthlyEmi && (
                  <div className="flex items-center justify-between text-sm">
                    <span className="text-muted">Monthly EMI</span>
                    <span className="font-semibold tnum">{mask(fmt.money(monthlyEmi))}</span>
                  </div>
                )}

                {/* When the next payment falls due */}
                {next && (
                  <div data-testid="liability-next" className="fs-12 text-ink-soft tnum">
                    {l.kind === 'credit_card'
                      ? <>Pay {mask(fmt.money(next.amount))} in full by {formatDate(next.dueAt)}</>
                      : <>Next: {mask(fmt.money(next.amount))} on {formatDate(next.dueAt)}{l.instalmentsLeft != null ? ` · ${l.instalmentsLeft} left` : ''}</>}
                  </div>
                )}

                {l.kind === 'loan' && l.termMonths && (
                  <div className="fs-11 text-muted">{l.termMonths} month term</div>
                )}
              </GlassCard>
            );
          })}
        </div>
      )}

      {/* Add / Edit liability form */}
      {showAdd && (
        <GlassCard>
          <SectionHeader title={editingId ? 'Edit Liability' : 'New Liability'} info="liabilities.form" />
          <div className="space-y-4">
            <Field label="Name">
              <Input
                type="text"
                placeholder="e.g. HDFC Credit Card"
                value={addName}
                onChange={(e) => setAddName(e.target.value)}
              />
            </Field>
            <Field label="Type">
              <Segmented<LiabilityKind>
                options={KIND_OPTIONS}
                value={addKind}
                onChange={setAddKind}
              />
            </Field>
            <div className="grid grid-cols-2 gap-4">
              <Field label="Outstanding Balance">
                <Input
                  type="number"
                  min="0"
                  step="1"
                  placeholder="e.g. 50000"
                  value={addPrincipal}
                  onChange={(e) => setAddPrincipal(e.target.value)}
                />
              </Field>
              <Field label="APR (%)" hint={addKind === 'bnpl' ? 'Leave blank if interest-free' : 'Annual percentage rate'}>
                <Input
                  type="number"
                  min="0"
                  step="0.01"
                  placeholder="e.g. 18"
                  value={addApr}
                  onChange={(e) => setAddApr(e.target.value)}
                />
              </Field>
            </div>
            {addKind === 'loan' && (
              <Field label="Term (months)">
                <Input
                  type="number"
                  min="1"
                  step="1"
                  placeholder="e.g. 36"
                  value={addTermMonths}
                  onChange={(e) => setAddTermMonths(e.target.value)}
                />
              </Field>
            )}
            {addKind !== 'credit_card' && (
              <div className="grid sm:grid-cols-2 gap-4">
                <Field label="Lender" hint="Optional">
                  <Input type="text" placeholder="e.g. Snapmint" value={addLender} onChange={(e) => setAddLender(e.target.value)} />
                </Field>
                <Field label="EMI" hint="Optional — worked out if blank">
                  <Input type="number" min="0" step="1" placeholder="e.g. 1167" value={addEmi} onChange={(e) => setAddEmi(e.target.value)} />
                </Field>
                <Field label="Instalments left" hint="Counting the next one">
                  <Input type="number" min="0" step="1" placeholder="e.g. 2" value={addLeft} onChange={(e) => setAddLeft(e.target.value)} />
                </Field>
                <Field label="Due day" hint="Day of the month, 1–31">
                  <Input type="number" min="1" max="31" step="1" placeholder="e.g. 5" value={addDueDay} onChange={(e) => setAddDueDay(e.target.value)} />
                </Field>
              </div>
            )}
            {addKind === 'credit_card' && (
              <div className="grid grid-cols-2 gap-4">
                <Field label="Statement day" hint="Optional, 1–31">
                  <Input type="number" min="1" max="31" step="1" placeholder="e.g. 18" value={addStatementDay} onChange={(e) => setAddStatementDay(e.target.value)} />
                </Field>
                <Field label="Due day" hint="Pay in full by, 1–31">
                  <Input type="number" min="1" max="31" step="1" placeholder="e.g. 5" value={addDueDay} onChange={(e) => setAddDueDay(e.target.value)} />
                </Field>
              </div>
            )}
            {addKind === 'credit_card' && (
              <Field label="Credit Limit" hint="Optional">
                <Input
                  type="number"
                  min="0"
                  step="1"
                  placeholder="e.g. 100000"
                  value={addCreditLimit}
                  onChange={(e) => setAddCreditLimit(e.target.value)}
                />
              </Field>
            )}
            {impact && impact.monthly.gt(0) && (
              <div
                data-testid="loan-impact"
                data-turns={impact.before.status === 'ok' && impact.after.status !== 'ok' ? 'drawing' : 'ok'}
                className="rounded-[var(--radius-panel)] bg-[var(--fill)] p-4 space-y-2 fs-13"
              >
                <CardTitle info="liabilities.impact" className="fs-13 font-semibold">What this costs you</CardTitle>
                <p className="tnum">
                  {mask(fmt.money(impact.monthly))} a month{impact.months ? ` for ${impact.months} month${impact.months === 1 ? '' : 's'}` : ''}
                  {impact.extraCost != null && (impact.extraCost.gt(0)
                    ? <> · costs {mask(fmt.money(impact.extraCost))} more than the price</>
                    : <> · no extra cost</>)}
                </p>
                <p className="tnum text-ink-soft">
                  EMIs a month: {mask(fmt.money(impact.emisBefore))} → {mask(fmt.money(impact.emisAfter))}
                </p>
                {impact.before.status === 'ok' && impact.after.status !== 'ok' && (
                  <p className="flex items-start gap-2 text-warn font-medium">
                    <AlertTriangle size={15} className="mt-0.5 shrink-0" />
                    This would push this month into your savings.
                  </p>
                )}
                {impact.covering && (
                  <p className="text-muted">
                    Your recurring “{impact.covering.merchant}” already covers this, so it is not counted twice.
                  </p>
                )}
              </div>
            )}
            <div className="flex gap-3">
              <Button
                variant="primary"
                disabled={!addName.trim() || !addPrincipal}
                onClick={handleSaveLiability}
              >
                <Plus size={15} /> {editingId ? 'Update' : 'Save'}
              </Button>
              <Button variant="ghost" onClick={resetForm}>
                Cancel
              </Button>
            </div>
          </div>
        </GlassCard>
      )}

      {/* Debt Payoff Simulator */}
      {liabilities.length > 0 && (
        <GlassCard>
          <SectionHeader title="Debt Payoff Simulator" info="liabilities.payoffSimulator" />
          <p className="text-xs text-muted mb-4">
            Calculate how long it takes to pay off all debts given a fixed monthly payment.
          </p>
          <div className="space-y-4">
            <div className="grid sm:grid-cols-2 gap-4">
              <Field label="Monthly Budget">
                <Input
                  type="number"
                  min="1"
                  step="1"
                  placeholder="e.g. 10000"
                  value={simBudget}
                  onChange={(e) => setSimBudget(e.target.value)}
                />
              </Field>
              <Field label="Strategy">
                <Segmented<PayoffStrategy>
                  options={STRATEGY_OPTIONS}
                  value={simStrategy}
                  onChange={setSimStrategy}
                />
              </Field>
            </div>

            {simResult && (
              <div className="rounded-[var(--radius-panel)] bg-[var(--fill)] p-4 space-y-3">
                {!simResult.feasible ? (
                  <div className="flex items-start gap-2 text-expense">
                    <AlertTriangle size={16} className="mt-0.5 shrink-0" />
                    <div>
                      <div className="font-semibold text-sm">Budget too low to cover interest</div>
                      <div className="text-xs text-muted mt-0.5">
                        Increase your monthly payment to make progress on this debt.
                      </div>
                    </div>
                  </div>
                ) : (
                  <div className="grid grid-cols-2 gap-4">
                    <div>
                      <div className="fs-11 text-muted">Payoff Time</div>
                      <div className="font-light text-xl tnum" style={{ color: 'var(--income)' }}>
                        {formatMonths(simResult.months)}
                      </div>
                    </div>
                    <div>
                      <div className="fs-11 text-muted">Total Interest</div>
                      <div className="font-light text-xl tnum" style={{ color: 'var(--expense)' }}>
                        {mask(fmt.money(simResult.totalInterest))}
                      </div>
                    </div>
                  </div>
                )}
                <div className="fs-11 text-muted pt-1 border-t border-[var(--glass-border)]">
                  <strong>Avalanche</strong>: pays highest-APR first (less interest). <strong>Snowball</strong>: pays smallest balance first (faster wins).
                </div>
              </div>
            )}
          </div>
        </GlassCard>
      )}
    </div>
  );
}
