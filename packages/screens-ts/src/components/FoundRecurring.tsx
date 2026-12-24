'use client';
/**
 * "Found in your spending": repeating expenses that are not scheduled yet.
 *
 * A subscription nobody wrote down is the spend this app most wants people to
 * see, so the Recurring page lists what detectRecurringSpend finds in the
 * ledger. Each find is either scheduled as it stands (amount, category,
 * account and next date all come from the entries) or dismissed. A dismissal
 * is a display choice kept on this device, like the card design, so it does
 * not sync.
 */
import { useMemo, useState } from 'react';
import { CategoryIcon } from '@khazana/ui/CategoryIcon';
import { GlassCard, Button } from '@khazana/ui/ui';
import { useApp, uid } from '@khazana/screens/store';
import { useFmt } from '@khazana/screens/lib/useFmt';
import { formatDate } from '@khazana/screens/lib/dateFormat';
import { lsGet, lsSet } from '@khazana/screens/lib/prefs';
import { STORE } from '@khazana/domain/types';
import { detectRecurringSpend, ruleFieldsFromSpend, type RecurringSpend } from '@khazana/domain/recurringSpend';

export const NOT_RECURRING_KEY = 'khazana-not-recurring';

function readDismissed(): Set<string> {
  try {
    const raw = lsGet(NOT_RECURRING_KEY);
    const list = raw ? (JSON.parse(raw) as unknown) : [];
    return new Set(Array.isArray(list) ? list.filter((x): x is string => typeof x === 'string') : []);
  } catch {
    return new Set();
  }
}

export function FoundRecurring() {
  const txns = useApp((s) => s.txns);
  const recurring = useApp((s) => s.recurring);
  const categories = useApp((s) => s.categories);
  const vaultId = useApp((s) => s.vaultId);
  const ghost = useApp((s) => s.ghost);
  const put = useApp((s) => s.put);
  const fmt = useFmt();
  const [dismissed, setDismissed] = useState(readDismissed);
  const [busy, setBusy] = useState<string | null>(null);

  const found = useMemo(
    () => detectRecurringSpend(txns, recurring, Date.now()).filter((s) => !dismissed.has(s.payerKey)),
    [txns, recurring, dismissed],
  );
  if (found.length === 0) return null;

  const mask = (s: string) => (ghost ? '••••••' : s);

  async function schedule(s: RecurringSpend) {
    setBusy(s.payerKey);
    try {
      await put(STORE.recurring, { id: uid(), vaultId, ...ruleFieldsFromSpend(s) });
    } finally {
      setBusy(null);
    }
  }

  function dismiss(s: RecurringSpend) {
    const next = new Set(dismissed);
    next.add(s.payerKey);
    lsSet(NOT_RECURRING_KEY, JSON.stringify([...next]));
    setDismissed(next);
  }

  return (
    <GlassCard>
      <h2 className="fs-16 font-medium tracking-[-0.01em]">Found in your spending</h2>
      <p className="fs-13 text-[var(--ink-soft)] mt-1 mb-2">
        These repeat in your entries but are not on your recurring list yet.
      </p>
      <ul className="divide-y divide-[var(--line)]">
        {found.map((s) => {
          const cat = categories.find((c) => c.id === s.categoryId);
          const every = s.frequency === 'monthly' ? 'every month' : 'every year';
          return (
            <li key={`${s.payerKey}-${s.frequency}-${s.typicalAmount.toString()}`} className="py-3 flex flex-wrap items-center gap-3">
              <CategoryIcon name={cat?.icon} size={40} />
              <div className="flex-1 min-w-[12rem]">
                <div className="font-medium fs-14">{s.merchant}</div>
                <div className="fs-12.5 text-[var(--ink-soft)]">
                  {mask(fmt.money(s.typicalAmount))} {every} · last on {formatDate(s.lastDate)}
                </div>
                {s.frequency === 'monthly' && (
                  <div className="fs-12.5 text-[var(--ink-soft)]">{mask(fmt.money(s.yearlyCost))} a year</div>
                )}
              </div>
              <div className="flex flex-wrap gap-2">
                <Button onClick={() => void schedule(s)} disabled={busy !== null}>
                  {busy === s.payerKey ? 'Adding…' : 'Add to recurring'}
                </Button>
                <Button variant="soft" onClick={() => dismiss(s)} disabled={busy !== null}>
                  Not regular
                </Button>
              </div>
            </li>
          );
        })}
      </ul>
    </GlassCard>
  );
}
