'use client';
import { motion, tap } from '@khazana/ui/motion';
import { useEffect, useMemo, useState } from 'react';
import { useRouter } from 'next/navigation';
import Link from 'next/link';
import {
  Sparkles, X,
} from 'lucide-react';
import { CatIcon } from '@khazana/ui/CategoryIcon';
import { useApp, useAppApi, uid, cashAcctId, lsGet, lsSet, LAST_ACCOUNT_KEY } from '@khazana/screens/store';
import { D } from '@khazana/domain/money';
import { useFmt } from '@khazana/screens/lib/useFmt';
import { STORE, type TxnType } from '@khazana/domain/types';
import { moneyAccounts } from '@khazana/domain/accountLedger';
import { billOf, overpaid } from '@khazana/domain/splitBill';
import { parseQuickAdd } from '@khazana/domain/nlp';
import {
  GlassCard, PageIntro, Button, Segmented, Field, Input, Select,
} from '@khazana/ui/ui';
import { DateInput } from '@khazana/screens/components/DateInput';
import { useConfirm } from '@khazana/screens/components/Confirm';
import { formatDate } from '@khazana/screens/lib/dateFormat';
import { startOfDay } from '@khazana/domain/period';
import { NumberInput } from '@khazana/screens/components/NumberInput';
import { SectionInfo } from '@khazana/ui/Hint';

/**
 * Receipt size cap. Base64 inflates a file by a third, the result lives in one
 * encrypted record, and it rides along in every future backup — so an
 * unbounded photo is a permanent tax on every export.
 */
const MAX_RECEIPT_MB = 4;
const MAX_RECEIPT_BYTES = MAX_RECEIPT_MB * 1024 * 1024;

/**
 * Expense, income, or a move between your own accounts.
 *
 * Transfer is a mode here but NOT a `TxnType` — it saves a `Transfer` record,
 * which is a separate entity precisely so budgets, reports and the health score
 * can never mistake moving money for spending it. See the type's doc comment.
 */
type Mode = TxnType | 'transfer';

const MODE_OPTIONS: { value: Mode; label: string }[] = [
  { value: 'expense', label: 'Expense' },
  { value: 'income', label: 'Income' },
  // Buying a holding is its own kind of event (§3.2). Without this the only way
  // to record a SIP was as an expense, which is what put investments inside
  // budgets and made a saving month read as an overspending one.
  { value: 'investment', label: 'Investment' },
  { value: 'transfer', label: 'Transfer' },
];

export default function AddTransactionPage() {
  const router = useRouter();
  const appApi = useAppApi();
  const categories = useApp((s) => s.categories);
  const accounts = useApp((s) => s.accounts);
  const activeProfileId = useApp((s) => s.activeProfileId);
  const vaultId = useApp((s) => s.vaultId);
  const put = useApp((s) => s.put);
  const fmt = useFmt();
  const confirm = useConfirm();

  const money = useMemo(() => moneyAccounts(accounts), [accounts]);
  // People you lend to (receivable accounts). Transfers can go to or come from
  // them: lending and being paid back are moves of your own money, not spending.
  const people = useMemo(
    () => accounts.filter((a) => !a.archived && a.type === 'asset' && a.subtype === 'receivable'),
    [accounts],
  );
  /** An expense being re-recorded as money lent; deleted once the transfer saves. */
  const [convertId, setConvertId] = useState<string | null>(null);

  // Form state
  const [mode, setMode] = useState<Mode>('expense');
  const type: TxnType = mode === 'transfer' ? 'expense' : mode;

  const [amountRaw, setAmountRaw] = useState('');
  const [categoryId, setCategoryId] = useState<string>('');
  const [merchant, setMerchant] = useState('');
  const [note, setNote] = useState('');
  const [date, setDate] = useState(() => new Date().toISOString().slice(0, 10));
  const [attachmentRef, setAttachmentRef] = useState<string | null>(null);
  const [accountId, setAccountId] = useState('');
  const [toAccountId, setToAccountId] = useState('');
  const putAttachment = useApp((s) => s.putAttachment);
  const del = useApp((s) => s.del);

  // Default to whichever account was used last: most people spend from the same
  // one most days, and re-picking it every time is the kind of friction that
  // stops a transaction being recorded at all.
  useEffect(() => {
    if (accountId || money.length === 0) return;
    const remembered = lsGet(LAST_ACCOUNT_KEY);
    setAccountId(money.some((a) => a.id === remembered) ? remembered! : money[0].id);
  }, [money, accountId]);

  // Quick-add state
  const [quickText, setQuickText] = useState('');
  const [saving, setSaving] = useState(false);
  const [saveError, setSaveError] = useState<string | null>(null);
  const [attaching, setAttaching] = useState(false);
  const [attachError, setAttachError] = useState<string | null>(null);
  /** Receipts this edit replaced, deleted once the edit is saved. */
  const [staleRefs, setStaleRefs] = useState<string[]>([]);

  // Edit mode: prefill from ?id= (read off the URL to avoid Suspense constraints)
  const [editId, setEditId] = useState<string | null>(null);
  const [createdAt, setCreatedAt] = useState(() => Date.now());
  useEffect(() => {
    const params = new URLSearchParams(window.location.search);
    const id = params.get('id');
    if (!id) {
      // `?mode=transfer` etc. — the home screen's quick actions deep-link here.
      const m = params.get('mode');
      if (m && MODE_OPTIONS.some((o) => o.value === m)) setMode(m as Mode);
      // "Lend" and "Got back" on Accounts preset the person's side.
      const to = params.get('to');
      const from = params.get('from');
      if (to) setToAccountId(to);
      if (from) setAccountId(from);
      return;
    }
    const state = appApi.getState();
    const t = state.txns.find((x) => x.id === id);
    const part = t ?? state.transfers.find((x) => x.id === id);
    // Part of a split bill is corrected as the whole bill, or it stops adding up.
    const bill = part && billOf(state.splitBills, t ? STORE.txn : STORE.transfer, part);
    if (bill) {
      router.replace(`/split?id=${encodeURIComponent(bill.id)}`);
      return;
    }
    if (t) {
      setEditId(id);
      setMode(t.type);
      setAmountRaw(String(t.amount));
      setCategoryId(t.categoryId);
      setMerchant(t.merchant ?? '');
      setNote(t.note ?? '');
      setDate(new Date(t.date).toISOString().slice(0, 10));
      setCreatedAt(t.createdAt ?? Date.now());
      setAttachmentRef(t.attachmentRef ?? null);
      if (t.accountId) setAccountId(t.accountId);
      return;
    }
    const tr = state.transfers.find((x) => x.id === id);
    if (!tr) return;
    setEditId(id);
    setMode('transfer');
    setAmountRaw(String(tr.amount));
    setAccountId(tr.fromAccountId);
    setToAccountId(tr.toAccountId);
    setNote(tr.note ?? '');
    setDate(new Date(tr.date).toISOString().slice(0, 10));
    setCreatedAt(tr.createdAt ?? Date.now());
    // Once per visit: `router` is only used to leave.
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [appApi]);

  /**
   * A receipt is stored as an encrypted record and referenced by id.
   *
   * This used to be `try { … } finally { … }` with no `catch`, invoked without
   * `await` from the change handler — so a locked vault or a storage quota
   * error became an unhandled rejection, the spinner cleared, and the screen
   * reported nothing at all. The user saved a transaction believing the
   * receipt was on it (§6.2: no silent success state).
   */
  async function handleAttach(file: File | undefined) {
    if (!file) return;
    setAttachError(null);

    if (!file.type.startsWith('image/')) {
      setAttachError('That is not an image. Attach a photo or a scan of the receipt.');
      return;
    }
    // Base64 inflates by a third and the whole thing lives in one encrypted
    // record, which also rides along in every future backup.
    if (file.size > MAX_RECEIPT_BYTES) {
      setAttachError(
        `That image is ${(file.size / 1_048_576).toFixed(1)} MB. Receipts are limited to ${MAX_RECEIPT_MB} MB so backups stay a manageable size.`,
      );
      return;
    }

    setAttaching(true);
    try {
      const next = await putAttachment(file);
      // Replacing a receipt used to abandon the previous blob in the vault:
      // unreachable, uncounted, and still inflating every export. It is retired
      // on save rather than now, because deleting it here and then cancelling
      // would leave the saved transaction pointing at a receipt that is gone.
      if (attachmentRef) setStaleRefs((r) => [...r, attachmentRef]);
      setAttachmentRef(next);
    } catch (e) {
      setAttachError(
        e instanceof Error ? `Could not save that receipt: ${e.message}` : 'Could not save that receipt.',
      );
    } finally {
      setAttaching(false);
    }
  }

  function handleRemoveAttachment() {
    if (attachmentRef) setStaleRefs((r) => [...r, attachmentRef]);
    setAttachmentRef(null);
    setAttachError(null);
  }

  /** Drops the receipts this edit replaced, once the edit is actually saved. */
  async function retireStaleAttachments() {
    for (const ref of staleRefs) {
      if (ref === attachmentRef) continue;
      try {
        await del(STORE.attachment, ref);
      } catch {
        // A blob left behind is inert and reported by the orphan-attachment
        // check in Diagnostics; failing the save over it would be worse.
      }
    }
    setStaleRefs([]);
  }

  // Derived
  const amountNum = parseFloat(amountRaw.replace(/,/g, ''));
  const amountValid = !isNaN(amountNum) && amountNum > 0;
  // A transfer to the account it came from is not a transfer. Blocking it here
  // keeps a no-op pair of postings out of the ledger.
  const sameAccount = mode === 'transfer' && !!accountId && accountId === toAccountId;
  const canSave = amountValid && !saving
    && (mode !== 'transfer' || (!!accountId && !!toAccountId && !sameAccount));
  // Neutral for a transfer: it is neither a gain nor a loss, and painting it
  // red would say the opposite of what the entity exists to express.
  // Investment is neutral, like a transfer: the money moved, it was not lost.
  // Zentra: the amount is large, light and ink. The mode is already on the
  // segmented control; the figure does not need to shout it in colour.
  const amountColor = 'var(--ink)';

  function handleQuickParse() {
    const parsed = parseQuickAdd(quickText, categories.map((c) => c.name));
    if (parsed.amount) setAmountRaw(parsed.amount);
    setMode(parsed.type);
    if (parsed.merchant) setMerchant(parsed.merchant);
    if (parsed.note) setNote(parsed.note);
    if (parsed.categoryName) {
      const match = categories.find(
        (c) => c.name.toLowerCase() === parsed.categoryName!.toLowerCase(),
      );
      if (match) setCategoryId(match.id);
    }
  }

  /**
   * What this edit is about to change, in the user's terms.
   *
   * Amount, date and account are the three fields that move a balance, a budget
   * and a report at once — an accidental keystroke in any of them silently
   * rewrites history, so they are confirmed rather than just saved (§6.3).
   * Merchant, note and category are cheap to get wrong and cheap to fix.
   */
  function highImpactChanges(): string[] {
    if (!editId) return [];
    const original = appApi.getState().txns.find((t) => t.id === editId)
      ?? appApi.getState().transfers.find((t) => t.id === editId);
    if (!original) return [];

    const changes: string[] = [];
    const nextAmount = D(amountRaw.replace(/,/g, '')).toFixed(2);
    if (!D(original.amount).eq(D(nextAmount))) {
      changes.push(`amount ${fmt.money(D(original.amount))} → ${fmt.money(D(nextAmount))}`);
    }
    const nextDate = new Date(date).getTime();
    if (startOfDay(original.date) !== startOfDay(nextDate)) {
      changes.push(`date ${formatDate(original.date)} → ${formatDate(nextDate)}`);
    }
    const originalAccount = 'fromAccountId' in original ? original.fromAccountId : original.accountId;
    if (originalAccount && originalAccount !== accountId) {
      const name = (id: string) => accounts.find((a) => a.id === id)?.name ?? 'Cash';
      changes.push(`account ${name(originalAccount)} → ${name(accountId)}`);
    }
    return changes;
  }

  async function handleSave() {
    if (!canSave) return;
    setSaveError(null);
    if (mode === 'transfer') {
      const s = appApi.getState();
      const over = overpaid(s, {
        personId: accountId, amount: D(amountRaw.replace(/,/g, '')).toFixed(2),
        editing: s.transfers.find((t) => t.id === editId),
      });
      if (over) {
        setSaveError(`${over.account.name} owes you ${fmt.money(over.owed)}. Enter that much or less.`);
        return;
      }
    }

    const changes = highImpactChanges();
    if (changes.length > 0) {
      const ok = await confirm({
        title: 'Change this transaction?',
        message: `This edit changes ${changes.join(', ')}. Account balances, budgets and reports will all be recalculated from the corrected entry.`,
        confirmLabel: 'Save change',
      });
      if (!ok) return;
    }

    setSaving(true);
    try {
      const amount = String(D(amountRaw.replace(/,/g, '')).toFixed(2));
      if (mode === 'transfer') {
        await put(STORE.transfer, {
          id: editId ?? uid(),
          vaultId,
          amount,
          fromAccountId: accountId,
          toAccountId,
          date: new Date(date).getTime(),
          note: note.trim() || null,
          createdAt,
          ...(editId ? { updatedAt: Date.now() } : {}),
        });
        // Converting an expense into money lent: the transfer replaces it.
        if (convertId) await del(STORE.txn, convertId);
      } else {
        await put(STORE.txn, {
          id: editId ?? uid(),
          vaultId,
          amount,
          type,
          categoryId,
          merchant: merchant.trim() || null,
          note: note.trim() || null,
          date: new Date(date).getTime(),
          createdAt,
          ...(editId ? { updatedAt: Date.now() } : {}),
          attachmentRef,
          accountId: accountId || cashAcctId(activeProfileId),
        });
        if (accountId) lsSet(LAST_ACCOUNT_KEY, accountId);
      }
      // Safe now: the record that references the surviving receipt is written.
      await retireStaleAttachments();
      router.push(editId || convertId ? '/transactions' : '/dashboard');
    } finally {
      setSaving(false);
    }
  }

  return (
    <div className="space-y-5">
      <PageIntro
        title={editId
          ? (mode === 'transfer' ? 'Edit Transfer' : 'Edit Transaction')
          : 'Add Transaction'}
        info="add.page"
        action={
          <Button variant="ghost" onClick={() => router.back()}>
            <X size={16} /> Cancel
          </Button>
        }
      />

      {/* Quick-add bar. Parses spend/earn phrasing only, so it has nothing to
          offer a transfer. */}
      {mode !== 'transfer' && (
      <GlassCard>
        <div className="flex items-center gap-1.5 mb-2">
          <p className="text-xs font-semibold text-ink-soft">Quick add</p>
          <SectionInfo k="add.quickAdd" />
        </div>
        <div className="flex gap-2">
          <Input
            className="flex-1"
            placeholder="e.g. spent 450 on groceries at bigbasket"
            value={quickText}
            onChange={(e) => setQuickText(e.target.value)}
            onKeyDown={(e) => e.key === 'Enter' && handleQuickParse()}
          />
          <Button variant="soft" onClick={handleQuickParse} disabled={!quickText.trim()}>
            <Sparkles size={15} /> Parse
          </Button>
        </div>
      </GlassCard>
      )}

      <GlassCard className="space-y-5">
        {/* Expense / Income / Transfer toggle */}
        <div className="flex justify-center">
          <Segmented options={MODE_OPTIONS} value={mode} onChange={setMode} />
        </div>

        {/* Big amount input */}
        <div className="flex flex-col items-center gap-1">
          <div className="flex items-center gap-2">
            <span className="text-4xl font-light font-display text-muted">
              {fmt.symbol}
            </span>
            <NumberInput
              placeholder="0.00"
              value={amountRaw}
              onChange={setAmountRaw}
              className="input-display fs-44 font-light tracking-[-0.035em] font-display w-56 bg-transparent outline-none tnum text-center"
              style={{ color: amountColor }}
              aria-label="Amount"
            />
          </div>
          {amountRaw && !amountValid && (
            <p className="text-xs text-expense">Enter a valid amount</p>
          )}
          <p className="fs-11 text-muted">Amount is stored in INR</p>
        </div>

        {/* Transfer takes two accounts where the others take a category: money
            moving between your own accounts has no category, and offering one
            would invite filing it as spending. */}
        {mode === 'transfer' ? (
          <div className="grid sm:grid-cols-2 gap-3">
            <Field label="From account">
              <Select value={accountId} onChange={(e) => setAccountId(e.target.value)}>
                <option value="">Choose an account…</option>
                {money.map((a) => <option key={a.id} value={a.id}>{a.name}</option>)}
                {people.length > 0 && (
                  <optgroup label="People who owe you">
                    {people.map((a) => <option key={a.id} value={a.id}>{a.name}</option>)}
                  </optgroup>
                )}
              </Select>
            </Field>
            <Field label="To account" hint={sameAccount ? 'Pick a different account' : undefined}>
              <Select value={toAccountId} onChange={(e) => setToAccountId(e.target.value)}>
                <option value="">Choose an account…</option>
                {money.map((a) => <option key={a.id} value={a.id}>{a.name}</option>)}
                {people.length > 0 && (
                  <optgroup label="People who owe you">
                    {people.map((a) => <option key={a.id} value={a.id}>{a.name}</option>)}
                  </optgroup>
                )}
              </Select>
            </Field>
            {money.length + people.length < 2 && (
              <p className="sm:col-span-2 fs-12.5 text-muted leading-relaxed">
                A transfer needs two accounts. <Link href="/accounts" className="text-accent font-semibold">Add another</Link> first.
              </p>
            )}
          </div>
        ) : (
        <div>
          <p className="text-xs font-semibold text-ink-soft mb-2">Category</p>
          <div className="grid grid-cols-4 sm:grid-cols-6 gap-2">
            {categories.map((cat) => {
              const selected = categoryId === cat.id;
              return (
                <motion.button
                  key={cat.id}
                  type="button"
                  {...tap}
                  animate={{ scale: selected ? 1.04 : 1 }}
                  onClick={() => setCategoryId(cat.id)}
                  className="flex flex-col items-center gap-1 p-2 rounded-[var(--radius-panel)] border transition-colors text-xs font-medium"
                  style={{
                    background: selected ? 'var(--accent)' : 'var(--surface-2)',
                    borderColor: selected ? 'var(--accent)' : 'var(--line)',
                    color: selected ? 'var(--accent-on)' : 'var(--ink)',
                    boxShadow: selected ? '0 4px 12px color-mix(in srgb, var(--accent) 30%, transparent)' : undefined,
                  }}
                  aria-pressed={selected}
                >
                  <span
                    className="w-8 h-8 rounded-full grid place-items-center"
                    style={{
                      background: selected ? 'color-mix(in srgb, var(--accent-on) 22%, transparent)' : 'color-mix(in srgb, var(--accent) 14%, transparent)',
                      color: selected ? 'var(--accent-on)' : 'var(--accent)',
                    }}
                  >
                    <CatIcon name={cat.icon} size={16} />
                  </span>
                  <span className="truncate w-full text-center leading-tight">{cat.name}</span>
                </motion.button>
              );
            })}
          </div>
        </div>
        )}

        {/* Fields row */}
        <div className="grid sm:grid-cols-2 lg:grid-cols-4 gap-3">
          {mode !== 'transfer' && (
            <Field label="Account" hint={money.length === 0 ? 'Add one on the Accounts page' : undefined}>
              <Select value={accountId} onChange={(e) => setAccountId(e.target.value)} disabled={money.length === 0}>
                {money.length === 0 && <option value="">Cash</option>}
                {money.map((a) => <option key={a.id} value={a.id}>{a.name}</option>)}
              </Select>
            </Field>
          )}
          {mode !== 'transfer' && (
            <Field label="Merchant (optional)">
              <Input
                placeholder="e.g. BigBasket"
                value={merchant}
                onChange={(e) => setMerchant(e.target.value)}
              />
            </Field>
          )}
          <Field label="Note (optional)">
            <Input
              placeholder={mode === 'transfer' ? 'e.g. Monthly emergency-fund top-up' : 'e.g. Weekly groceries'}
              value={note}
              onChange={(e) => setNote(e.target.value)}
            />
          </Field>
          <Field label="Date">
            <DateInput value={date} onChange={setDate} />
          </Field>
        </div>

        {/* Receipt attachment (encrypted, stored on-device). Not offered for a
            transfer — there is no receipt for moving your own money. */}
        {mode !== 'transfer' && (
        <Field label="Receipt (optional)">
          {attachmentRef ? (
            <div className="flex items-center gap-2 text-sm">
              <span className="text-income font-medium">Receipt attached</span>
              <Button variant="ghost" onClick={handleRemoveAttachment}>
                <X size={14} /> Remove
              </Button>
            </div>
          ) : (
            <input
              type="file"
              accept="image/*"
              disabled={attaching}
              onChange={(e) => { void handleAttach(e.target.files?.[0]); }}
              className="text-sm"
              aria-label="Attach receipt image"
            />
          )}
          {attachError && (
            <p role="alert" className="mt-1.5 text-xs" style={{ color: 'var(--expense)' }}>
              {attachError}
            </p>
          )}
        </Field>
        )}

        {/* An expense that was really a loan to someone: re-record it as a
            transfer to that person, so it stops counting as spending. */}
        {editId && mode === 'expense' && (
          <div className="flex flex-wrap gap-x-5 gap-y-2">
          <Link href={`/split?from=${encodeURIComponent(editId)}`} className="focus-ring fs-12.5 font-semibold text-accent hover:underline">
            Split with friends
          </Link>
          <button
            type="button"
            onClick={() => {
              // A transfer carries no receipt; retire it with the expense.
              if (attachmentRef) { setStaleRefs((r) => [...r, attachmentRef]); setAttachmentRef(null); }
              setConvertId(editId); setEditId(null); setMode('transfer'); setToAccountId('');
            }}
            className="focus-ring self-start fs-12.5 font-semibold text-accent hover:underline"
          >
            This was money I lent
          </button>
          </div>
        )}
        {convertId && (
          <p role="status" className="fs-12.5 text-muted leading-relaxed">
            Recording this as money lent. Pick who it went to{people.length === 0 && <> (<Link href="/accounts" className="text-accent font-semibold">add the person</Link> first)</>}; the expense is removed when you save.
          </p>
        )}

        {saveError && <p role="alert" className="fs-13 text-danger">{saveError}</p>}

        {/* Actions */}
        <div className="flex gap-3 justify-end pt-1">
          <Button variant="ghost" onClick={() => router.back()}>
            Cancel
          </Button>
          <Button
            variant="primary"
            onClick={handleSave}
            disabled={!canSave}
          >
            {saving ? 'Saving…'
              : mode === 'transfer' ? (editId ? 'Update Transfer' : 'Save Transfer')
                : editId ? 'Update Transaction' : 'Save Transaction'}
          </Button>
        </div>
      </GlassCard>
    </div>
  );
}
