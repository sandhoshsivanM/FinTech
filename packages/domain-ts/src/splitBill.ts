// A bill you paid for friends. Mirrors `SplitActions` in the phone app
// (lib/features/lending/split_providers.dart).
//
// A bill is made of ordinary records: your own share is an expense, and each
// friend's share is a transfer to that person, which is what they owe you. Only
// your share is ever spending. The `SplitBill` record ties them together so
// they are corrected and deleted as one.
import Decimal from 'decimal.js';
import { D, ZERO } from './money';
import { accountBalances } from './accountLedger';
import { STORE, type Account, type Posting, type SplitBill, type Transfer, type Txn, type TxnType } from './types';

type Value = { id: string } & Record<string, unknown>;
export interface RecordRef { type: string; id: string }
export interface SplitPlan {
  billId: string;
  puts: { type: string; value: Value }[];
  removes: RecordRef[];
}

export interface SplitInput {
  title: string;
  amount: string;
  date: number;
  accountId: string;
  /** Zero when you paid but had no share. */
  myShare: string;
  /** What each friend owes, by person account id, in the order shown. */
  shares: { personId: string; amount: string }[];
  categoryId?: string;
  editing?: SplitBill;
  /** An expense already recorded that turns out to have been shared. */
  from?: Txn;
}

const PLAIN = /^\d{1,15}(\.\d{1,2})?$/;

/** Why the bill cannot be saved, in words for the form, or null when it can. */
export function splitProblem(i: Pick<SplitInput, 'title' | 'amount' | 'myShare' | 'shares' | 'categoryId'>): string | null {
  if (!i.title.trim()) return 'Say what it was for.';
  const all = [i.amount, i.myShare, ...i.shares.map((s) => s.amount)];
  if (!PLAIN.test(i.amount) || !D(i.amount).gt(0)) return 'Enter an amount above zero, with at most two decimal places.';
  if (i.shares.length === 0) return 'Add at least one friend to split with.';
  if (all.some((v) => !PLAIN.test(v))) return 'Every share needs an amount, with at most two decimal places.';
  if (i.shares.some((s) => !D(s.amount).gt(0))) return 'Every friend on the bill needs a share.';
  const sum = i.shares.reduce((s, x) => s.plus(D(x.amount)), D(i.myShare));
  if (!sum.eq(D(i.amount))) return 'The shares do not add up to the bill.';
  if (D(i.myShare).gt(0) && !i.categoryId) return 'Pick a category for your share.';
  return null;
}

/** Every record to write and remove to save a bill. Throws when it does not add up. */
export function planSplitBill(
  state: { vaultId: string; txns: Txn[]; transfers: Transfer[] },
  input: SplitInput,
  ctx: { now: number; uid: () => string },
): SplitPlan {
  const problem = splitProblem(input);
  if (problem) throw new Error(problem);
  const { vaultId } = state;
  const { editing, from, accountId, date } = input;
  const title = input.title.trim();
  const billId = editing?.id ?? ctx.uid();
  const txnId = editing?.txnId ?? from?.id ?? ctx.uid();
  const puts: SplitPlan['puts'] = [];
  const removes: RecordRef[] = [];
  const touched = editing || from ? { updatedAt: ctx.now } : {};

  const mine = state.txns.find((t) => t.id === txnId);
  if (D(input.myShare).gt(0)) {
    // Spread first: the receipt, the note and the reconciled tick stay.
    puts.push({ type: STORE.txn, value: {
      ...mine, id: txnId, vaultId, amount: D(input.myShare).toFixed(2), type: 'expense',
      categoryId: input.categoryId!, merchant: title, date, accountId, createdAt: mine?.createdAt ?? ctx.now, ...touched,
    } });
  } else if (mine) {
    removes.push({ type: STORE.txn, id: txnId });
  }

  // Each friend's entry keeps its id across an edit; those no longer on the bill go.
  const existing = new Map(state.transfers.filter((t) => t.splitBillId === billId).map((t) => [t.toAccountId, t]));
  for (const s of input.shares) {
    const old = existing.get(s.personId);
    existing.delete(s.personId);
    puts.push({ type: STORE.transfer, value: {
      ...old, id: old?.id ?? ctx.uid(), vaultId, amount: D(s.amount).toFixed(2),
      fromAccountId: accountId, toAccountId: s.personId, date, note: title, splitBillId: billId,
      createdAt: old?.createdAt ?? ctx.now, ...(old ? { updatedAt: ctx.now } : {}),
    } });
  }
  for (const gone of existing.values()) removes.push({ type: STORE.transfer, id: gone.id });

  puts.push({ type: STORE.splitBill, value: {
    ...editing, id: billId, vaultId, title, amount: D(input.amount).toFixed(2), accountId, txnId, date,
    createdAt: editing?.createdAt ?? ctx.now, ...(editing ? { updatedAt: ctx.now } : {}),
  } });
  return { billId, puts, removes };
}

/** The bill a record is part of, if any. */
export function billOf(bills: SplitBill[], type: string, record: { id: string; splitBillId?: string | null }): SplitBill | undefined {
  if (type === STORE.txn) return bills.find((b) => b.txnId === record.id);
  if (type === STORE.transfer && record.splitBillId) return bills.find((b) => b.id === record.splitBillId);
  return undefined;
}

/**
 * Everything that goes when a record is deleted. Any part of a bill takes the
 * whole bill with it: a share left behind would be a debt with no bill, or
 * spending that hides the rest of the payment.
 */
export function withBillParts(
  state: { txns: Txn[]; transfers?: Transfer[]; splitBills?: SplitBill[] }, type: string, id: string,
): RecordRef[] {
  const bills = state.splitBills ?? [];
  const transfers = state.transfers ?? [];
  const bill = type === STORE.splitBill
    ? bills.find((b) => b.id === id)
    : billOf(bills, type, transfers.find((t) => type === STORE.transfer && t.id === id) ?? { id });
  if (!bill) return [{ type, id }];
  return [
    ...(state.txns.some((t) => t.id === bill.txnId) ? [{ type: STORE.txn as string, id: bill.txnId }] : []),
    ...transfers.filter((t) => t.splitBillId === bill.id).map((t) => ({ type: STORE.transfer as string, id: t.id })),
    { type: STORE.splitBill, id: bill.id },
  ];
}

/** The rest of each bill paid from `from`, moved to `to` along with your share of it. */
export function movedBillParts(
  state: { transfers: Transfer[]; splitBills: SplitBill[] }, from: string, to: string,
): SplitPlan['puts'] {
  return state.splitBills.filter((b) => b.accountId === from).flatMap((b) => [
    ...state.transfers.filter((t) => t.splitBillId === b.id)
      .map((t) => ({ type: STORE.transfer, value: { ...t, fromAccountId: to } })),
    { type: STORE.splitBill, value: { ...b, accountId: to } },
  ]);
}

const isPerson = (a: Account) => a.type === 'asset' && a.subtype === 'receivable';

/** Everyone you lend to who is not archived, by name. */
export const people = (accounts: Account[]): Account[] =>
  accounts.filter((a) => isPerson(a) && !a.archived).sort((a, b) => a.name.localeCompare(b.name));

/**
 * What `personId` still owes, leaving out the entry being corrected, when a
 * repayment of `amount` would be more than that. Null when it is fine.
 */
export function overpaid(
  state: { accounts: Account[]; postings: Posting[] },
  repayment: { personId: string; amount: string; editing?: Transfer },
): { account: Account; owed: Decimal } | null {
  const account = state.accounts.find((a) => a.id === repayment.personId);
  if (!account || !isPerson(account)) return null;
  let owed = accountBalances(state.accounts, state.postings).get(account.id) ?? ZERO;
  const e = repayment.editing;
  if (e?.fromAccountId === account.id) owed = owed.plus(D(e.amount));
  if (e?.toAccountId === account.id) owed = owed.minus(D(e.amount));
  owed = Decimal.max(ZERO, owed);
  return D(repayment.amount).gt(owed) ? { account, owed } : null;
}

/**
 * Bills, loans, repayments and transfers as their bank alerts would read, so an
 * alert for one already recorded is caught. A friend's share is left out: the
 * bank saw the whole bill, which is listed instead.
 */
export function bankMovements(
  state: { accounts: Account[]; transfers: Transfer[]; splitBills: SplitBill[] },
): { amount: string; type: TxnType; date: number }[] {
  const persons = new Set(state.accounts.filter(isPerson).map((a) => a.id));
  return [
    ...state.splitBills.map((b) => ({ amount: b.amount, type: 'expense' as const, date: b.date })),
    ...state.transfers.filter((t) => !t.splitBillId).flatMap((t) => [
      ...(persons.has(t.fromAccountId) ? [] : [{ amount: t.amount, type: 'expense' as const, date: t.date }]),
      ...(persons.has(t.toAccountId) ? [] : [{ amount: t.amount, type: 'income' as const, date: t.date }]),
    ]),
  ];
}
