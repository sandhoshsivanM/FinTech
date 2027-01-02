'use client';
/**
 * Accounts — the money you hold, per account.
 *
 * The chart of accounts and the double-entry math behind it have existed since
 * the v3 migration; until now nothing displayed them, so every transaction
 * landed on one hidden "Cash" account and three real bank accounts were
 * indistinguishable.
 *
 * Balances come from the ledger (`accountBalances`), never from re-summing
 * transactions here — that is the whole point of keeping postings, and a second
 * implementation would be a second answer.
 *
 * Only `bank` and `cash` subtypes appear, matching the Flutter accounts screen.
 * Cards and loans are not accounts: they live in Liabilities, where they have an
 * APR and a term that an account row has nowhere to put.
 */
import { useEffect, useMemo, useRef, useState } from 'react';
import { Landmark, Wallet, Plus, Pencil, Trash2, Archive, ArrowRightLeft, X, HandCoins, Split } from 'lucide-react';
import Link from 'next/link';
import { useApp, uid, cashAcctId } from '@khazana/screens/store';
import Decimal from 'decimal.js';
import { D, ZERO } from '@khazana/domain/money';
import { useFmt } from '@khazana/screens/lib/useFmt';
import { STORE, type Account } from '@khazana/domain/types';
import { accountBalances, moneyAccounts, liquidBalance } from '@khazana/domain/accountLedger';
import {
  PageIntro, GlassCard, EmptyState, Button, Field, Input, Select, Segmented, Chip,
} from '@khazana/ui/ui';
import { Stagger, StaggerItem, useReducedMotion } from '@khazana/ui/motion';
import { WalletCard } from '@khazana/screens/components/home/WalletStack';
import { CardLookFields } from '@khazana/screens/components/home/CardLookFields';
import { saveCardLook, useCardLooks } from '@khazana/screens/lib/cardLooks';
import type { CardLook } from '@khazana/domain/cardLook';
import { useConfirm } from '@khazana/screens/components/Confirm';
import { NumberInput } from '@khazana/screens/components/NumberInput';
import { CardTitle } from '@khazana/ui/Hint';
import type { SectionKey } from '@khazana/ui/glossary';

type MoneySubtype = 'bank' | 'cash';

const GROUPS: { subtype: MoneySubtype; label: string; icon: typeof Landmark; info: SectionKey }[] = [
  { subtype: 'bank', label: 'Bank accounts', icon: Landmark, info: 'accounts.bank' },
  { subtype: 'cash', label: 'Cash & wallets', icon: Wallet, info: 'accounts.cash' },
];

const SUBTYPE_OPTIONS: { value: MoneySubtype; label: string }[] = [
  { value: 'bank', label: 'Bank' },
  { value: 'cash', label: 'Cash' },
];

export default function AccountsPage() {
  const accounts = useApp((s) => s.accounts);
  const postings = useApp((s) => s.postings);
  const txns = useApp((s) => s.txns);
  const activeProfileId = useApp((s) => s.activeProfileId);
  const vaultId = useApp((s) => s.vaultId);
  const ghost = useApp((s) => s.ghost);
  const put = useApp((s) => s.put);
  const del = useApp((s) => s.del);
  const reassign = useApp((s) => s.reassignTxnAccounts);
  const confirm = useConfirm();
  const fmt = useFmt();
  const reduced = useReducedMotion();

  const [editing, setEditing] = useState<Account | null>(null);
  const [adding, setAdding] = useState(false);
  const editorRef = useRef<HTMLDivElement>(null);

  // Same reason as the holdings grid: the editor opens above a list the reader
  // may have scrolled past, and a click that changes nothing on screen reads as
  // a dead button.
  useEffect(() => {
    if (!editing && !adding) return;
    editorRef.current?.scrollIntoView({ block: 'center', behavior: reduced ? 'auto' : 'smooth' });
  }, [editing, adding, reduced]);

  const balances = useMemo(() => accountBalances(accounts, postings), [accounts, postings]);
  const live = useMemo(() => moneyAccounts(accounts), [accounts]);
  const total = useMemo(() => liquidBalance(accounts, postings), [accounts, postings]);
  const postingCount = useMemo(() => {
    const n = new Map<string, number>();
    for (const p of postings) n.set(p.accountId, (n.get(p.accountId) ?? 0) + 1);
    return n;
  }, [postings]);

  const grouped = GROUPS
    .map((g) => ({ ...g, rows: live.filter((a) => a.subtype === g.subtype).sort((a, b) => a.name.localeCompare(b.name)) }))
    .filter((g) => g.rows.length > 0);

  // Transactions still sitting on the built-in Cash account, which is what
  // every entry got before accounts were selectable.
  const defaultCash = cashAcctId(activeProfileId);
  const strandedCount = txns.filter((t) => (t.accountId ?? defaultCash) === defaultCash).length;
  const bankAccounts = live.filter((a) => a.subtype === 'bank');
  const [moveTo, setMoveTo] = useState('');

  const mask = (s: string) => (ghost ? '••••••' : s);

  async function removeAccount(a: Account) {
    const used = postingCount.get(a.id) ?? 0;
    if (used > 0) {
      // Deleting would orphan postings and silently change every balance that
      // ever touched this account. Archiving keeps the history intact.
      if (!(await confirm({
        title: `Archive ${a.name}?`,
        message: `${used} ledger entr${used === 1 ? 'y' : 'ies'} reference this account, so it cannot be deleted without rewriting your history. Archiving hides it from pickers and totals but keeps past transactions correct.`,
        confirmLabel: 'Archive',
      }))) return;
      await put(STORE.account, { ...a, archived: true } as Account & { id: string } & Record<string, unknown>);
      return;
    }
    if (!(await confirm({
      title: `Delete ${a.name}?`,
      message: 'Nothing has been recorded against this account yet, so it can be removed cleanly.',
      confirmLabel: 'Delete', danger: true,
    }))) return;
    await del(STORE.account, a.id);
  }

  async function runReassign() {
    const target = live.find((a) => a.id === moveTo);
    if (!target) return;
    if (!(await confirm({
      title: `Move ${strandedCount} transaction${strandedCount === 1 ? '' : 's'} to ${target.name}?`,
      message: 'Every transaction still on the built-in Cash account moves to this one, and its ledger entries are rewritten to match. Transactions you have already tagged are left alone.',
      confirmLabel: 'Move them',
    }))) return;
    await reassign(defaultCash, target.id);
    setMoveTo('');
  }

  return (
    <Stagger className="grid gap-6">
      <StaggerItem>
        <PageIntro
          title="Accounts"
          subtitle={live.length === 0
            ? 'Track which account each transaction moves'
            : `${live.length} account${live.length === 1 ? '' : 's'} · ${mask(fmt.money(total))} available`}
          action={
            <Button onClick={() => { setEditing(null); setAdding((v) => !v); }}>
              <Plus size={16} />Add account
            </Button>
          }
        />
      </StaggerItem>

      {/* The accounts as cards, the same faces as the home stack (no swipe).
          Decorative: every figure on them is in the list below. */}
      {live.length > 0 && (
        <StaggerItem>
          <div aria-hidden className="flex gap-4 overflow-x-auto no-scrollbar snap-x -mx-4 px-4 min-[900px]:mx-0 min-[900px]:px-0 pb-3">
            {live.map((a) => (
              <div key={a.id} className="snap-start shrink-0 w-[272px] aspect-[1.586/1]">
                <WalletCard account={a} balance={balances.get(a.id) ?? ZERO} hidden={ghost} money={fmt.money} decorative />
              </div>
            ))}
          </div>
        </StaggerItem>
      )}

      {(editing || adding) && (
        <div ref={editorRef} className="grid gap-6 min-w-0 scroll-mt-24">
          <StaggerItem>
            <AccountForm
              key={editing?.id ?? 'new'}
              editing={editing}
              vaultId={vaultId}
              onDone={() => { setEditing(null); setAdding(false); }}
            />
          </StaggerItem>
        </div>
      )}

      {/* Bulk reassign — only worth showing when there is something to move and
          somewhere to move it to. */}
      {strandedCount > 0 && bankAccounts.length > 0 && (
        <StaggerItem>
          <GlassCard>
            <div className="flex items-start gap-3 flex-wrap">
              <span className="w-9 h-9 shrink-0 rounded-full grid place-items-center bg-[color-mix(in_srgb,var(--data-blue)_14%,transparent)] text-[var(--data-blue)]">
                <ArrowRightLeft size={17} />
              </span>
              <div className="min-w-0 flex-1">
                <CardTitle as="h3" info="accounts.reassign" className="fs-16 font-medium tracking-[-0.01em]">
                  {strandedCount} transaction{strandedCount === 1 ? '' : 's'} not on a real account
                </CardTitle>
                <p className="fs-13 text-ink-soft leading-relaxed mt-1">
                  Everything recorded before accounts existed sits on the built-in Cash account. Move it to the
                  account it actually came from — usually the one your salary lands in — then re-tag the exceptions
                  individually.
                </p>
                <div className="flex gap-2 mt-3 flex-wrap items-center">
                  <div className="min-w-[200px]">
                    <Select aria-label="Move transactions to" value={moveTo} onChange={(e) => setMoveTo(e.target.value)}>
                      <option value="">Choose an account…</option>
                      {live.filter((a) => a.id !== defaultCash).map((a) => (
                        <option key={a.id} value={a.id}>{a.name}</option>
                      ))}
                    </Select>
                  </div>
                  <Button onClick={() => void runReassign()} disabled={!moveTo}>Move them</Button>
                </div>
              </div>
            </div>
          </GlassCard>
        </StaggerItem>
      )}

      {live.length === 0 ? (
        <StaggerItem>
          <GlassCard>
            <EmptyState
              icon={<Landmark size={22} />}
              title="No accounts yet"
              hint="Add each bank account and wallet you use, with the balance it holds today. Every transaction can then say which account it moved, and transfers between them stop looking like income and spending."
              action={<Button onClick={() => setAdding(true)}><Plus size={16} />Add account</Button>}
            />
          </GlassCard>
        </StaggerItem>
      ) : grouped.map((g) => (
        <StaggerItem key={g.subtype}>
          <section className="card overflow-hidden">
            <div className="flex items-center gap-2.5 px-4 min-[900px]:px-5 py-4 border-b border-line">
              <g.icon size={17} className="text-muted" />
              <CardTitle info={g.info} className="fs-16 font-medium tracking-[-0.01em]">{g.label}</CardTitle>
              <span className="ml-auto chip tnum">
                {mask(fmt.money(g.rows.reduce((s, a) => s.plus(balances.get(a.id) ?? ZERO), ZERO)))}
              </span>
            </div>
            <ul>
              {g.rows.map((a) => {
                const bal = balances.get(a.id) ?? ZERO;
                return (
                  <li key={a.id} className="group flex items-center gap-3 px-4 min-[900px]:px-5 py-3.5 border-b border-line last:border-0">
                    <span className="min-w-0 flex-1">
                      <span className="block font-medium fs-14 truncate">{a.name}</span>
                      <span className="block fs-11.5 text-muted">
                        {D(a.openingBalance).isZero()
                          ? 'No opening balance'
                          : `Opened with ${mask(fmt.money(D(a.openingBalance)))}`}
                        {a.id === defaultCash && <> · <span className="text-ink-soft">built-in</span></>}
                      </span>
                    </span>
                    <span className={`fs-15 font-normal tnum ${bal.isNegative() ? 'text-danger' : ''}`}>
                      {mask(fmt.money(bal))}
                    </span>
                    <span className="flex gap-1 opacity-0 group-hover:opacity-100 focus-within:opacity-100 transition-opacity">
                      <button
                        onClick={() => { setAdding(false); setEditing(a); }}
                        aria-label={`Edit ${a.name}`}
                        className="focus-ring grid place-items-center w-8 h-8 rounded-full bg-[var(--card-2)] shadow-[0_2px_6px_-3px_rgba(0,0,0,0.25)] text-muted hover:text-ink transition-colors"
                      >
                        <Pencil size={15} />
                      </button>
                      <button
                        onClick={() => void removeAccount(a)}
                        aria-label={`Remove ${a.name}`}
                        className="focus-ring grid place-items-center w-8 h-8 rounded-full bg-[var(--card-2)] shadow-[0_2px_6px_-3px_rgba(0,0,0,0.25)] text-muted hover:text-danger transition-colors"
                      >
                        {(postingCount.get(a.id) ?? 0) > 0 ? <Archive size={15} /> : <Trash2 size={15} />}
                      </button>
                    </span>
                  </li>
                );
              })}
            </ul>
          </section>
        </StaggerItem>
      ))}

      <StaggerItem>
        <PeopleWhoOwe />
      </StaggerItem>

      {accounts.some((a) => a.archived) && (
        <StaggerItem>
          <p className="fs-12.5 text-muted">
            {accounts.filter((a) => a.archived).length} archived account
            {accounts.filter((a) => a.archived).length === 1 ? '' : 's'} hidden. Their past transactions still count.
          </p>
        </StaggerItem>
      )}
    </Stagger>
  );
}

/* -------------------------------------------------------------------------- */

/**
 * Money lent to people, one account per person (subtype `receivable`).
 *
 * Lending is a transfer from a bank or cash account to the person, and being
 * paid back is the reverse, so a loan to a friend never shows up as spending —
 * the bug that made a ₹2,700 loan read as a utility bill. These balances are
 * kept out of the cash total above and stay in net worth.
 */
function PeopleWhoOwe() {
  const accounts = useApp((s) => s.accounts);
  const postings = useApp((s) => s.postings);
  const vaultId = useApp((s) => s.vaultId);
  const ghost = useApp((s) => s.ghost);
  const put = useApp((s) => s.put);
  const fmt = useFmt();
  const [name, setName] = useState('');
  const [open, setOpen] = useState(false);

  const people = useMemo(
    () => accounts.filter((a) => !a.archived && a.type === 'asset' && a.subtype === 'receivable')
      .sort((a, b) => a.name.localeCompare(b.name)),
    [accounts],
  );
  const balances = useMemo(() => accountBalances(accounts, postings), [accounts, postings]);
  const total = people.reduce((s, a) => s.plus(Decimal.max(ZERO, balances.get(a.id) ?? ZERO)), ZERO);
  const mask = (v: string) => (ghost ? '••••' : v);

  const add = async () => {
    const n = name.trim();
    if (!n) return;
    await put(STORE.account, {
      id: uid(), vaultId, name: n, type: 'asset', subtype: 'receivable', openingBalance: '0',
    } as Account & { id: string } & Record<string, unknown>);
    setName('');
    setOpen(false);
  };

  const pill = 'focus-ring inline-flex items-center h-8 px-3 rounded-full fs-12.5 font-semibold btn-soft';
  return (
    <section className="card overflow-hidden">
      <div className="flex items-center gap-2.5 px-4 min-[900px]:px-5 py-4 border-b border-line">
        <HandCoins size={17} className="text-muted" />
        <CardTitle info="accounts.receivable" className="fs-16 font-medium tracking-[-0.01em]">People who owe you</CardTitle>
        {people.length > 0 && <span className="ml-auto chip tnum">{mask(fmt.money(total))}</span>}
      </div>
      <ul>
        {people.map((a) => {
          const bal = balances.get(a.id) ?? ZERO;
          return (
            <li key={a.id} className="flex flex-wrap items-center gap-x-3 gap-y-2 px-4 min-[900px]:px-5 py-3.5 border-b border-line">
              <span className="min-w-0 flex-1">
                <span className="block font-medium fs-14 truncate">{a.name}</span>
                <span className="block fs-11.5 text-muted">{bal.gt(0) ? 'To get back' : 'All settled'}</span>
              </span>
              <span className="fs-15 tnum">{mask(fmt.money(Decimal.max(ZERO, bal)))}</span>
              <span className="flex gap-1.5">
                <Link href={`/add?mode=transfer&to=${encodeURIComponent(a.id)}`} className={pill}>Lend</Link>
                {bal.gt(0) && (
                  <Link href={`/add?mode=transfer&from=${encodeURIComponent(a.id)}`} className={pill}>Got back</Link>
                )}
              </span>
            </li>
          );
        })}
      </ul>
      <div className="px-4 min-[900px]:px-5 py-3.5">
        {open ? (
          <div className="flex flex-wrap items-end gap-2">
            <Field label="Who">
              <Input value={name} onChange={(e) => setName(e.target.value)} placeholder="Saravana"
                onKeyDown={(e) => { if (e.key === 'Enter') void add(); }} />
            </Field>
            <Button onClick={() => void add()} disabled={!name.trim()}>Add person</Button>
            <Button variant="ghost" onClick={() => setOpen(false)}>Cancel</Button>
          </div>
        ) : (
          <span className="flex flex-wrap gap-1.5">
            <Link href="/split" className={pill}><Split size={14} className="mr-1" /> Split a bill</Link>
            <button type="button" onClick={() => setOpen(true)} className={pill}>
              <Plus size={14} className="mr-1" /> Add a person
            </button>
          </span>
        )}
        {people.length === 0 && !open && (
          <p className="mt-2 fs-12 text-muted">Lent someone money, or paid a bill for friends? Record it here so it is not counted as your spending.</p>
        )}
      </div>
    </section>
  );
}

function AccountForm({ editing, vaultId, onDone }: {
  editing: Account | null; vaultId: string; onDone: () => void;
}) {
  const put = useApp((s) => s.put);
  const fmtMoney = useFmt().money;
  const [name, setName] = useState(editing?.name ?? '');
  const [subtype, setSubtype] = useState<MoneySubtype>(
    editing?.subtype === 'cash' ? 'cash' : 'bank',
  );
  const [opening, setOpening] = useState(
    editing && !D(editing.openingBalance).isZero() ? D(editing.openingBalance).toString() : '',
  );

  // The id is fixed up front so a new account's card look is saved under it.
  const [id] = useState(() => editing?.id ?? uid());
  const savedLook = useCardLooks()[id];
  const [look, setLook] = useState<CardLook>(() => savedLook ?? {});

  const openingNum = parseFloat(opening);
  const valid = name.trim().length > 0 && (opening === '' || (!isNaN(openingNum) && openingNum >= 0));

  const save = async () => {
    if (!valid) return;
    await put(STORE.account, {
      // Spread first so `archived`, `currency` and anything else this form does
      // not surface survives an edit.
      ...(editing ?? {}),
      id,
      vaultId,
      name: name.trim(),
      type: 'asset',
      subtype,
      // A natural magnitude: the ledger derives the sign from the account type,
      // so the form must never ask for one.
      openingBalance: opening === '' ? '0' : D(openingNum).toString(),
    } as Account & { id: string } & Record<string, unknown>);
    saveCardLook(id, look);
    onDone();
  };

  return (
    <GlassCard>
      <div className="flex items-center gap-3 mb-5">
        <CardTitle as="h3" info="accounts.form" className="fs-16 font-medium tracking-[-0.01em]">
          {editing ? `Edit ${editing.name}` : 'Add an account'}
        </CardTitle>
        <button onClick={onDone} aria-label="Close" className="ml-auto focus-ring p-1.5 rounded-[var(--radius-btn)] text-muted hover:text-ink hover:bg-fill transition-colors">
          <X size={16} />
        </button>
      </div>

      <div className="grid gap-4 sm:grid-cols-2">
        <Field label="Account name">
          <Input value={name} onChange={(e) => setName(e.target.value)} placeholder="HDFC Salary" />
        </Field>
        <Field label="Kind">
          <Segmented options={SUBTYPE_OPTIONS} value={subtype} onChange={setSubtype} />
        </Field>
        <Field label="Balance today" hint="What the account holds right now. Transactions move it from here.">
          <NumberInput value={opening} onChange={(v) => setOpening(v)} placeholder="0" />
        </Field>
      </div>

      <div className="mt-6 pt-5 border-t border-line grid gap-5 md:grid-cols-[272px_minmax(0,1fr)] items-start">
        <div className="md:sticky md:top-24">
          <span className="fs-12.5 font-medium text-ink-soft">Card</span>
          <div aria-hidden className="mt-1.5 w-[272px] max-w-full aspect-[1.586/1]">
            <WalletCard
              account={{ ...(editing ?? {}), id, vaultId, name: name.trim() || 'New account', type: 'asset', subtype, openingBalance: '0' } as Account}
              balance={D(isNaN(openingNum) ? 0 : openingNum)}
              hidden={false}
              money={(v) => fmtMoney(v)}
              decorative
              look={look}
            />
          </div>
        </div>
        <CardLookFields kind={subtype} name={name} look={look} onChange={setLook} />
      </div>

      {editing && (
        <p className="mt-4 fs-12 text-muted leading-relaxed">
          Changing the balance restates history: it shifts this account&rsquo;s current balance by the same amount,
          because everything recorded against it is measured from here.
        </p>
      )}

      <div className="flex gap-2 mt-5 flex-wrap">
        <Button onClick={() => void save()} disabled={!valid}>{editing ? 'Save changes' : 'Add account'}</Button>
        <Button variant="ghost" onClick={onDone}>Cancel</Button>
        {editing?.archived && <Chip tone="warning" className="ml-auto self-center">Archived</Chip>}
      </div>
    </GlassCard>
  );
}
