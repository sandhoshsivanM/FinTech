// The rules behind a split bill: what is written, what goes with it, and what
// a friend can pay back. Same rules as the phone app's SplitActions.
import { describe, expect, test } from 'vitest';
import {
  bankMovements, overpaid, planSplitBill, splitProblem, withBillParts, type SplitInput,
} from '@khazana/domain/splitBill';
import { deleteMutations, derivePostings, reassignMutations, undoImportBatchPlan } from '@khazana/domain/vaultWrites';
import { accountBalances, receivables } from '@khazana/domain/accountLedger';
import { planCaptures } from '@khazana/domain/capture';
import { D } from '@khazana/domain/money';
import type { Account, SplitBill, Transfer, Txn } from '@khazana/domain/types';

const acct = (id: string, subtype: string, openingBalance = '0'): Account =>
  ({ id, vaultId: 'v', name: id, type: 'asset', subtype, openingBalance });
const accounts = [acct('bank', 'bank', '50000'), acct('ravi', 'receivable'), acct('priya', 'receivable')];
const DAY = new Date(2027, 0, 2, 20).getTime();

let n = 0;
const ctx = { now: 5, uid: () => `id${++n}` };
const input = (over: Partial<SplitInput> = {}): SplitInput => ({
  title: 'Dinner', amount: '3000', date: DAY, accountId: 'bank', myShare: '1000', categoryId: 'food',
  shares: [{ personId: 'ravi', amount: '1000' }, { personId: 'priya', amount: '1000' }], ...over,
});

interface State { vaultId: string; txns: Txn[]; transfers: Transfer[]; splitBills: SplitBill[] }
const empty = (): State => ({ vaultId: 'v', txns: [], transfers: [], splitBills: [] });
const KEY = { txn: 'txns', transfer: 'transfers', splitBill: 'splitBills' } as const;
/** Applies writes and removals the way a store would. */
function apply(s: State, puts: { type: string; value: { id: string } }[], removes: { type: string; id: string }[] = []): State {
  const out = { ...s, txns: [...s.txns], transfers: [...s.transfers], splitBills: [...s.splitBills] };
  const drop = (type: string, id: string) => {
    const k = KEY[type as keyof typeof KEY];
    (out[k] as { id: string }[]) = (out[k] as { id: string }[]).filter((r) => r.id !== id);
  };
  for (const r of removes) drop(r.type, r.id);
  for (const p of puts) { drop(p.type, p.value.id); (out[KEY[p.type as keyof typeof KEY]] as { id: string }[]).push(p.value); }
  return out;
}
const save = (s: State, i: SplitInput) => { const p = planSplitBill(s, i, ctx); return apply(s, p.puts, p.removes); };
const postings = (s: State) => derivePostings({ vaultId: 'v', txns: s.txns, transfers: s.transfers, defaultProfileId: 'p' });
const balance = (s: State, id: string) => accountBalances(accounts, postings(s)).get(id)!.toFixed(2);

describe('saving a bill', () => {
  test('the bank drops by the whole bill, and only my share is spending', () => {
    const s = save(empty(), input());
    expect(balance(s, 'bank')).toBe('47000.00');
    expect(s.txns.map((t) => [t.type, t.amount, t.merchant])).toEqual([['expense', '1000.00', 'Dinner']]);
    expect(receivables(accounts, postings(s)).map((r) => [r.account.id, r.balance.toFixed(2)])).toEqual([['ravi', '1000.00'], ['priya', '1000.00']]);
  });

  test('a bill I had no share of is no spending at all', () => {
    const s = save(empty(), input({ myShare: '0', categoryId: undefined, shares: [{ personId: 'ravi', amount: '3000' }] }));
    expect(s.txns).toEqual([]);
    expect(balance(s, 'ravi')).toBe('3000.00');
  });

  test('an expense already recorded becomes my share, keeping its receipt and note', () => {
    const from: Txn = { id: 'cap', vaultId: 'v', amount: '3000', type: 'expense', categoryId: 'food', note: 'team', attachmentRef: 'r1', cleared: true, date: DAY, createdAt: 1, accountId: 'bank' };
    const s = save({ ...empty(), txns: [from] }, input({ from }));
    expect(s.txns).toHaveLength(1);
    expect(s.txns[0]).toMatchObject({ id: 'cap', amount: '1000.00', note: 'team', attachmentRef: 'r1', cleared: true, createdAt: 1 });
    expect(balance(s, 'bank')).toBe('47000.00');
  });

  test('editing drops a friend, adds another and keeps the rest', () => {
    const s = save(empty(), input({ shares: [{ personId: 'ravi', amount: '2000' }] }));
    const ravi = s.transfers[0].id;
    const t = save(s, input({ editing: s.splitBills[0], amount: '900', myShare: '300', shares: [{ personId: 'ravi', amount: '300' }, { personId: 'priya', amount: '300' }] }));
    expect(t.transfers.map((x) => x.id)).toContain(ravi);
    const u = save(t, input({ editing: t.splitBills[0], amount: '600', myShare: '0', shares: [{ personId: 'priya', amount: '600' }] }));
    expect(u.splitBills).toHaveLength(1);
    expect([u.txns.length, u.transfers.length]).toEqual([0, 1]);
    expect([balance(u, 'bank'), balance(u, 'ravi'), balance(u, 'priya')]).toEqual(['49400.00', '0.00', '600.00']);
  });

  test.each([
    [{ title: ' ' }, /what it was for/],
    [{ amount: '0' }, /above zero/],
    [{ amount: 'abc' }, /above zero/],
    [{ shares: [] }, /at least one friend/],
    [{ shares: [{ personId: 'ravi', amount: '' }] }, /needs an amount/],
    [{ shares: [{ personId: 'ravi', amount: '0' }] }, /needs a share/],
    [{ myShare: '999.99' }, /do not add up/],
    [{ categoryId: undefined }, /category/],
  ] as [Partial<SplitInput>, RegExp][])('refuses %o', (over, why) => {
    expect(splitProblem(input(over))).toMatch(why);
    expect(() => planSplitBill(empty(), input(over), ctx)).toThrow(why);
  });
});

describe('deleting', () => {
  test('any part takes the whole bill, and repayments stay', () => {
    const s = save(empty(), input());
    const back: Transfer = { id: 'back', vaultId: 'v', amount: '400', fromAccountId: 'ravi', toAccountId: 'bank', date: DAY, createdAt: 1 };
    const all = apply(s, [{ type: 'transfer', value: back }]);
    const parts: [string, string][] = [['splitBill', s.splitBills[0].id], ['txn', s.txns[0].id], ['transfer', s.transfers[1].id]];
    for (const [type, id] of parts) {
      const left = apply(all, [], withBillParts(all, type, id));
      expect([left.txns.length, left.splitBills.length, left.transfers.map((t) => t.id)]).toEqual([0, 0, ['back']]);
    }
    expect(withBillParts(all, 'transfer', 'back')).toEqual([{ type: 'transfer', id: 'back' }]);
    expect(deleteMutations(all, 'txn', s.txns[0].id)).toHaveLength(4);
  });

  test('undoing an import takes a payment that was split since, with its bill', () => {
    const s = save(empty(), input());
    const batch = { id: 'b', vaultId: 'v', at: 1, filename: 'a.csv', kind: 'transactions' as const, created: [{ type: 'txn', id: s.txns[0].id }], updatedCount: 0 };
    const plan = undoImportBatchPlan(batch, [], s)!;
    expect(plan.mutations.filter((m) => m.op === 'delete')).toHaveLength(4);
  });
});

test('moving entries to another account moves the whole bill', () => {
  const s = save(empty(), input());
  const { mutations, moved } = reassignMutations({ ...s, activeProfileId: 'p', categories: [], accounts }, 'bank', 'icici');
  expect(moved).toBe(1);
  const values = mutations.flatMap((m) => (m.op === 'put' ? [m.value as Record<string, unknown>] : []));
  expect(values.filter((v) => v.fromAccountId === 'icici')).toHaveLength(2);
  expect(values.find((v) => v.txnId)).toMatchObject({ accountId: 'icici' });
});

test('nobody can pay back more than they owe, and a correction counts itself once', () => {
  const s = save(empty(), input());
  const back: Transfer = { id: 'back', vaultId: 'v', amount: '400', fromAccountId: 'ravi', toAccountId: 'bank', date: DAY, createdAt: 1 };
  const all = apply(s, [{ type: 'transfer', value: back }]);
  const state = { accounts, postings: postings(all) };
  expect(overpaid(state, { personId: 'ravi', amount: '600' })).toBeNull();
  expect(overpaid(state, { personId: 'ravi', amount: '600.01' })?.owed.eq(D('600'))).toBe(true);
  expect(overpaid(state, { personId: 'ravi', amount: '1000', editing: back })).toBeNull();
  expect(overpaid(state, { personId: 'bank', amount: '99999999' })).toBeNull();
});

test('a bank alert for a bill, a loan or a repayment already recorded is flagged', async () => {
  const s = save(empty(), input());
  const loan: Transfer = { id: 'l', vaultId: 'v', amount: '700', fromAccountId: 'bank', toAccountId: 'ravi', date: DAY, createdAt: 1 };
  const back: Transfer = { id: 'b', vaultId: 'v', amount: '450', fromAccountId: 'ravi', toAccountId: 'bank', date: DAY, createdAt: 1 };
  const movements = bankMovements({ accounts, splitBills: s.splitBills, transfers: [...s.transfers, loan, back] });
  expect(movements.map((m) => [m.type, D(m.amount).toFixed(0)])).toEqual([['expense', '3000'], ['expense', '700'], ['income', '450']]);

  const capture = (amount: string) => planCaptures(
    [{ text: `Rs.${amount} debited from a/c XX1234 to VPA hotel@upi. HDFC Bank`, source: 'sms', receivedAt: DAY }],
    { vaultId: 'v', now: DAY, existing: [], txns: s.txns, categories: [], movements, newId: ctx.uid },
  );
  const reasons = async (amount: string) => JSON.stringify((await capture(amount)).captures);
  expect(await reasons('3000.00')).toContain('possible_duplicate');
  expect(await reasons('123.00')).not.toContain('possible_duplicate');
});
