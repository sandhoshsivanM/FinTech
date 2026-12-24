'use client';
/**
 * The fields of one SIP plan: amount, date, start, and the step-up (how much,
 * how often, up to what). One copy, used by the SIPs page and by the add-fund
 * form, so a SIP is set up the same way wherever the user starts it.
 */
import { D } from '@khazana/domain/money';
import {
  amountOn, dueDateIn, firstDue, isoOf, type IsoDate, type SipPlan, type StepUpEvery,
} from '@khazana/domain/sip';
import { Field, Select, Toggle, buttonClass } from '@khazana/ui/ui';
import { NumberInput } from '@khazana/screens/components/NumberInput';
import { DateInput } from '@khazana/screens/components/DateInput';
import { useFmt } from '@khazana/screens/lib/useFmt';

export const STEP_UPS = [5, 10, 15, 20];
export const DAYS = Array.from({ length: 28 }, (_, i) => i + 1);

/** How often the amount rises. Null is "each April", how plans worked before. */
export const STEP_UP_CHOICES: { every: StepUpEvery | null; label: string }[] = [
  { every: 1, label: 'Every month' },
  { every: 3, label: 'Every 3 months' },
  { every: 6, label: 'Every 6 months' },
  { every: 12, label: 'Every year' },
  { every: null, label: 'Each April' },
];

export const ordinal = (n: number) => {
  if (n >= 29) return 'last day';
  const s = n % 10 === 1 && n !== 11 ? 'st' : n % 10 === 2 && n !== 12 ? 'nd' : n % 10 === 3 && n !== 13 ? 'rd' : 'th';
  return `${n}${s}`;
};

export interface SipFields {
  amount: string;
  dayOfMonth: number;
  startDate: IsoDate;
  stepUp: boolean;
  stepUpPct: number;
  stepUpEvery: StepUpEvery | null;
  /** Blank = no cap. */
  stepUpCap: string;
}

export const blankSipFields = (): SipFields => ({
  amount: '', dayOfMonth: 5, startDate: isoOf(new Date()),
  // A new plan steps up on its own anniversary, as fund houses do it.
  stepUp: false, stepUpPct: 10, stepUpEvery: 12, stepUpCap: '',
});

export const sipFieldsOf = (p: SipPlan): SipFields => ({
  amount: p.amount, dayOfMonth: p.dayOfMonth, startDate: p.startDate,
  stepUp: p.stepUpPct > 0, stepUpPct: p.stepUpPct > 0 ? p.stepUpPct : 10,
  stepUpEvery: p.stepUpPct > 0 ? (p.stepUpEvery ?? null) : 12,
  stepUpCap: p.stepUpCap ?? '',
});

/** A cap only counts when it is above the first amount. */
const capOf = (f: SipFields): string | null => {
  if (!f.stepUpCap || !f.amount) return null;
  return D(f.stepUpCap).gt(D(f.amount)) ? D(f.stepUpCap).toString() : null;
};

/** The plan's schedule fields, ready to spread into a SipPlan. */
export const planFieldsOf = (f: SipFields): Pick<SipPlan, 'amount' | 'dayOfMonth' | 'startDate' | 'stepUpPct' | 'stepUpEvery' | 'stepUpCap'> => ({
  amount: D(f.amount).toString(),
  dayOfMonth: f.dayOfMonth,
  startDate: f.startDate,
  stepUpPct: f.stepUp ? f.stepUpPct : 0,
  stepUpEvery: f.stepUp ? f.stepUpEvery : null,
  stepUpCap: f.stepUp ? capOf(f) : null,
});

export const sipFieldsValid = (f: SipFields) => !!f.amount && D(f.amount).gt(0);

/** "Starts at ₹1,000; a year later it is ₹3,138." */
function preview(f: SipFields, money: (n: string) => string): string | null {
  if (!f.stepUp || !sipFieldsValid(f)) return null;
  const draft = {
    id: '', vaultId: '', holdingId: '', name: '', assetType: 'equity_mf', remind: false, active: true, createdAt: 0,
    ...planFieldsOf(f),
  } as SipPlan;
  const first = firstDue(draft);
  const [y, m] = first.split('-').map(Number);
  const later = dueDateIn(draft, y + 1, m);
  return `Starts at ${money(amountOn(draft, first).toString())}; a year later it is ${money(amountOn(draft, later).toString())}.`;
}

export function SipPlanFields({ value: f, onChange }: { value: SipFields; onChange: (f: SipFields) => void }) {
  const fmt = useFmt();
  const set = (patch: Partial<SipFields>) => onChange({ ...f, ...patch });
  const line = preview(f, (n) => fmt.money(n).replace(/\.00$/, ''));
  return (
    <>
      <div className="grid gap-4 md:grid-cols-3">
        <Field label="Amount each month">
          <NumberInput value={f.amount} onChange={(amount) => set({ amount })} placeholder="5000" decimals={0} />
        </Field>
        <Field label="SIP date">
          <Select value={String(f.dayOfMonth)} onChange={(e) => set({ dayOfMonth: Number(e.target.value) })}>
            {DAYS.map((d) => <option key={d} value={d}>{ordinal(d)} of month</option>)}
            <option value={31}>Last day of month</option>
          </Select>
        </Field>
        <Field label="Starts">
          <DateInput value={f.startDate} onChange={(startDate) => set({ startDate })} />
        </Field>
      </div>
      <div className="mt-4 flex flex-wrap items-center gap-3">
        <Toggle on={f.stepUp} onChange={(stepUp) => set({ stepUp })} label="Step-up" />
        <span className="text-sm">Step-up <span className="text-muted">· raise the amount as you go</span></span>
      </div>
      {f.stepUp && (
        <div className="mt-3 grid gap-4 md:grid-cols-[auto_1fr]">
          <div>
            <p className="text-xs text-muted mb-1.5">Raise by</p>
            <div role="radiogroup" aria-label="Step-up percentage" className="flex flex-wrap gap-2">
              {STEP_UPS.map((p) => (
                <button
                  key={p} type="button" role="radio" aria-checked={f.stepUpPct === p}
                  onClick={() => set({ stepUpPct: p })}
                  className={buttonClass(f.stepUpPct === p ? 'primary' : 'ghost')}
                >{p}%</button>
              ))}
            </div>
          </div>
          <div>
            <p className="text-xs text-muted mb-1.5">How often</p>
            <div role="radiogroup" aria-label="Step-up frequency" className="flex flex-wrap gap-2">
              {STEP_UP_CHOICES.map((c) => (
                <button
                  key={c.label} type="button" role="radio" aria-checked={f.stepUpEvery === c.every}
                  onClick={() => set({ stepUpEvery: c.every })}
                  className={buttonClass(f.stepUpEvery === c.every ? 'primary' : 'ghost')}
                >{c.label}</button>
              ))}
            </div>
          </div>
          <Field label="Stop at" hint="Optional. The amount never goes above this.">
            <NumberInput value={f.stepUpCap} onChange={(stepUpCap) => set({ stepUpCap })} placeholder="No limit" decimals={0} />
          </Field>
          {line && <p className="text-sm text-muted self-end pb-2">{line}</p>}
        </div>
      )}
    </>
  );
}
