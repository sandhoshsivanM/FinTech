'use client';
/**
 * A bill you paid in full, shared with friends.
 *
 * Saves ordinary records (your share as an expense, a transfer to each friend)
 * through `planSplitBill`, in one batch, so a bill is never half there.
 * `?id=` corrects a bill; `?from=` turns an expense already recorded into one.
 */
import { useEffect, useMemo, useState } from 'react';
import { useRouter } from 'next/navigation';
import { Plus, Trash2, X } from 'lucide-react';
import { D, ZERO } from '@khazana/domain/money';
import { moneyAccounts } from '@khazana/domain/accountLedger';
import { splitShares } from '@khazana/domain/split';
import { people as peopleIn, planSplitBill, splitProblem } from '@khazana/domain/splitBill';
import { STORE, type Account, type SplitBill, type Txn } from '@khazana/domain/types';
import { useApp, useAppApi, uid, cashAcctId, lsGet, lsSet, LAST_ACCOUNT_KEY } from '@khazana/screens/store';
import { useFmt } from '@khazana/screens/lib/useFmt';
import { fromInputValue, toInputValue, todayInputValue } from '@khazana/screens/lib/dateFormat';
import { useConfirm } from '@khazana/screens/components/Confirm';
import { DateInput } from '@khazana/screens/components/DateInput';
import { NumberInput } from '@khazana/screens/components/NumberInput';
import { Button, Field, GlassCard, Input, PageIntro, Segmented, Select } from '@khazana/ui/ui';

const ME = 'me';
type How = 'equal' | 'exact';
const clean = (s: string) => s.replace(/,/g, '').trim();

export default function SplitPage() {
  const router = useRouter();
  const api = useAppApi();
  const confirm = useConfirm();
  const fmt = useFmt();
  const accounts = useApp((s) => s.accounts);
  const categories = useApp((s) => s.categories);
  const activeProfileId = useApp((s) => s.activeProfileId);
  const put = useApp((s) => s.put);
  const putMany = useApp((s) => s.putMany);
  const del = useApp((s) => s.del);

  const [editing, setEditing] = useState<SplitBill>();
  const [from, setFrom] = useState<Txn>();
  const [title, setTitle] = useState('');
  const [amount, setAmount] = useState('');
  const [on, setOn] = useState<string[]>([ME]);
  const [how, setHow] = useState<How>('equal');
  const [exact, setExact] = useState<Record<string, string>>({});
  const [accountId, setAccountId] = useState('');
  const [categoryId, setCategoryId] = useState('');
  const [date, setDate] = useState(todayInputValue);
  const [newName, setNewName] = useState('');
  const [adding, setAdding] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [saving, setSaving] = useState(false);

  const money = useMemo(() => moneyAccounts(accounts), [accounts]);
  // Someone archived since still shows on a bill they are part of.
  const friends = useMemo(() => {
    const live = peopleIn(accounts);
    return [...live, ...accounts.filter((a) => on.includes(a.id) && !live.includes(a))];
  }, [accounts, on]);

  useEffect(() => {
    if (accountId || money.length === 0) return;
    const last = lsGet(LAST_ACCOUNT_KEY);
    setAccountId(money.some((a) => a.id === last) ? last! : money[0].id);
  }, [money, accountId]);

  // Read off the URL once, as the Add page does.
  useEffect(() => {
    const params = new URLSearchParams(window.location.search);
    const s = api.getState();
    const bill = s.splitBills.find((b) => b.id === params.get('id'));
    if (bill) {
      const mine = s.txns.find((t) => t.id === bill.txnId);
      const shares = s.transfers.filter((t) => t.splitBillId === bill.id);
      const values: Record<string, string> = Object.fromEntries(shares.map((t) => [t.toAccountId, t.amount]));
      if (mine) values[ME] = mine.amount;
      const members = [...(mine ? [ME] : []), ...shares.map((t) => t.toAccountId)];
      const even = splitShares({ id: '', paidBy: ME, amount: bill.amount, rule: { kind: 'equal', among: members } }, [ME, ...members.filter((m) => m !== ME)]);
      setEditing(bill);
      setTitle(bill.title);
      setAmount(bill.amount);
      setOn(members);
      setExact(values);
      // Reopened as it was made, so changing the total divides it again.
      setHow(even && members.every((m) => D(even[m]).eq(D(values[m]))) ? 'equal' : 'exact');
      setAccountId(bill.accountId);
      setCategoryId(mine?.categoryId ?? '');
      setDate(toInputValue(bill.date));
      return;
    }
    const t = s.txns.find((x) => x.id === params.get('from') && x.type === 'expense');
    if (!t) return;
    setFrom(t);
    setTitle(t.merchant ?? '');
    setAmount(t.amount);
    setCategoryId(t.categoryId);
    setAccountId(t.accountId ?? cashAcctId(s.activeProfileId));
    setDate(toInputValue(t.date));
  }, [api]);

  const total = clean(amount);
  /** Each member's share as typed or worked out; empty when it cannot be yet. */
  const shares = useMemo<Record<string, string>>(() => {
    if (how === 'exact') return Object.fromEntries(on.map((m) => [m, clean(exact[m] ?? '')]));
    return splitShares(
      { id: '', paidBy: ME, amount: total, rule: { kind: 'equal', among: on } },
      [ME, ...on.filter((m) => m !== ME)],
    ) ?? {};
  }, [how, on, exact, total]);

  const num = (v?: string) => (v && /^\d+(\.\d+)?$/.test(v) ? D(v) : ZERO);
  const left = num(total).minus(on.reduce((s, m) => s.plus(num(shares[m])), ZERO));
  const nameOf = (id: string) => (id === ME ? 'You' : accounts.find((a) => a.id === id)?.name ?? 'Someone');
  const toggle = (id: string) => setOn((v) => (v.includes(id) ? v.filter((x) => x !== id) : id === ME ? [ME, ...v] : [...v, id]));

  async function addPerson() {
    const name = newName.trim();
    if (!name) return;
    const s = api.getState();
    const same = s.accounts.find((a) => a.subtype === 'receivable' && a.name.toLowerCase() === name.toLowerCase());
    const id = same?.id ?? uid();
    if (!same || same.archived) {
      await put(STORE.account, {
        ...(same ?? { id, vaultId: s.vaultId, name, type: 'asset', subtype: 'receivable', openingBalance: '0' }), archived: false,
      } as Account & Record<string, unknown>);
    }
    setOn((v) => (v.includes(id) ? v : [...v, id]));
    setNewName('');
    setAdding(false);
  }

  async function save() {
    const friendsOn = on.filter((m) => m !== ME);
    const day = fromInputValue(date);
    if (day == null) { setError('Pick the date you paid.'); return; }
    // The same day keeps its original time, so entries stay in order.
    const before = editing?.date ?? from?.date;
    const input = {
      title, amount: total, accountId: accountId || cashAcctId(activeProfileId),
      date: before != null && toInputValue(before) === date ? before : day,
      myShare: on.includes(ME) ? shares[ME] ?? '' : '0',
      shares: friendsOn.map((personId) => ({ personId, amount: shares[personId] ?? '' })),
      categoryId: categoryId || undefined, editing, from,
    };
    const problem = splitProblem(input);
    setError(problem);
    if (problem) return;
    setSaving(true);
    try {
      const plan = planSplitBill(api.getState(), input, { now: Date.now(), uid });
      await putMany(plan.puts, plan.removes);
      lsSet(LAST_ACCOUNT_KEY, input.accountId);
      router.push(editing || from ? '/transactions' : '/accounts');
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Could not save this bill.');
    } finally {
      setSaving(false);
    }
  }

  async function remove() {
    if (!editing || !(await confirm({
      title: 'Delete this bill?',
      message: 'This removes your share and what your friends owe for it. Money they already paid back stays recorded.',
      confirmLabel: 'Delete', danger: true,
    }))) return;
    await del(STORE.splitBill, editing.id);
    router.push('/transactions');
  }

  const chip = (selected: boolean) =>
    `focus-ring inline-flex items-center h-9 px-3.5 rounded-full fs-13 font-medium border transition-colors ${selected ? 'bg-accent text-[var(--accent-on)] border-transparent' : 'border-line text-ink-soft hover:text-ink'}`;

  return (
    <div className="space-y-5">
      <PageIntro
        title={editing ? 'Edit split' : 'Split a bill'}
        info="split.page"
        subtitle="A bill you paid in full. Your share counts as spending, and the rest is money to get back."
        action={
          <div className="flex gap-2">
            {editing && <Button variant="ghost" onClick={() => void remove()}><Trash2 size={15} /> Delete bill</Button>}
            <Button variant="ghost" onClick={() => router.back()}><X size={16} /> Cancel</Button>
          </div>
        }
      />
      <GlassCard className="space-y-5">
        <div className="grid sm:grid-cols-2 gap-3">
          <Field label="Total you paid"><NumberInput value={amount} onChange={setAmount} placeholder="3000" /></Field>
          <Field label="What for"><Input value={title} onChange={(e) => setTitle(e.target.value)} placeholder="Dinner" /></Field>
        </div>

        <div role="group" aria-label="Who shared it">
          <p className="text-xs font-semibold text-ink-soft mb-2">Who shared it</p>
          <div className="flex flex-wrap gap-2">
            {[ME, ...friends.map((a) => a.id)].map((id) => (
              <button key={id} type="button" aria-pressed={on.includes(id)} onClick={() => toggle(id)} className={chip(on.includes(id))}>
                {nameOf(id)}
              </button>
            ))}
            {!adding && (
              <button type="button" onClick={() => setAdding(true)} className={chip(false)}>
                <Plus size={14} className="mr-1" /> Add a person
              </button>
            )}
          </div>
          {adding && (
            <div className="mt-3 flex flex-wrap items-end gap-2">
              <Field label="Name">
                <Input
                  autoFocus value={newName} onChange={(e) => setNewName(e.target.value)} placeholder="Saravana"
                  onKeyDown={(e) => { if (e.key === 'Enter') void addPerson(); }}
                />
              </Field>
              <Button onClick={() => void addPerson()} disabled={!newName.trim()}>Add</Button>
              <Button variant="ghost" onClick={() => { setAdding(false); setNewName(''); }}>Cancel</Button>
            </div>
          )}
        </div>

        <div className="space-y-3">
          <Segmented<How>
            options={[{ value: 'equal', label: 'Equally' }, { value: 'exact', label: 'By amount' }]}
            value={how}
            onChange={(h) => {
              // Start from the even split rather than from blanks.
              if (h === 'exact') setExact((v) => ({ ...shares, ...Object.fromEntries(Object.entries(v).filter(([, x]) => x)) }));
              setHow(h);
            }}
          />
          <ul className="grid gap-2">
            {on.map((m) => (
              <li key={m} className="flex items-center justify-between gap-3 fs-14">
                <span className="min-w-0 truncate">{nameOf(m)}</span>
                {how === 'equal'
                  ? <span className="tnum">{fmt.money(num(shares[m]))}</span>
                  : (
                    <span className="w-32 shrink-0">
                      <NumberInput
                        aria-label={`${m === ME ? 'Your' : `${nameOf(m)}'s`} share`} placeholder="0"
                        value={exact[m] ?? ''} onChange={(v) => setExact((x) => ({ ...x, [m]: v }))}
                      />
                    </span>
                  )}
              </li>
            ))}
          </ul>
          {how === 'exact' && !left.isZero() && (
            <p role="status" className="fs-12.5 text-muted">
              {fmt.money(left.abs())} {left.isNegative() ? 'more than the bill' : 'still to share out'}
            </p>
          )}
        </div>

        <div className="grid sm:grid-cols-3 gap-3">
          <Field label="Paid from">
            <Select value={accountId} onChange={(e) => setAccountId(e.target.value)}>
              {money.length === 0 && <option value="">Cash</option>}
              {money.map((a) => <option key={a.id} value={a.id}>{a.name}</option>)}
            </Select>
          </Field>
          {on.includes(ME) && (
            <Field label="Category of your share">
              <Select value={categoryId} onChange={(e) => setCategoryId(e.target.value)}>
                <option value="">Choose a category…</option>
                {categories.map((c) => <option key={c.id} value={c.id}>{c.name}</option>)}
              </Select>
            </Field>
          )}
          <Field label="Date"><DateInput value={date} onChange={setDate} /></Field>
        </div>

        {error && <p role="alert" className="fs-13 text-danger">{error}</p>}
        <div className="flex justify-end">
          <Button variant="primary" onClick={() => void save()} disabled={saving}>{saving ? 'Saving…' : 'Save'}</Button>
        </div>
      </GlassCard>
    </div>
  );
}
