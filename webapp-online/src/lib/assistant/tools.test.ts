import { describe, expect, it } from 'vitest';
import {
  ASSISTANT_TOOLS,
  ASSISTANT_TOOL_NAMES,
  ToolInputError,
  runAssistantTool,
  type AssistantData,
} from '@khazana/domain/assistant/tools';
import { AccountAliases, MAX_RESULT_BYTES, capResult, scrubText } from '@khazana/domain/assistant/redact';
import { postingsForEntry } from '@khazana/domain/accountLedger';
import { sampleEntries } from '@khazana/domain/sampleVault';
import { STORE, type Account, type Category, type Txn } from '@khazana/domain/types';

// 15 Mar 2026, local noon: mid-month so "this month" has history behind it.
const NOW = new Date(2026, 2, 15, 12).getTime();
const day = (y: number, m: number, d: number) => new Date(y, m - 1, d, 10).getTime();
const ctx = { now: NOW, includeNotes: false };

const cats: Category[] = [
  { id: 'c-food', vaultId: 'v', name: 'Food' },
  { id: 'c-rent', vaultId: 'v', name: 'Rent' },
  { id: 'c-sal', vaultId: 'v', name: 'Salary' },
];
const accounts: Account[] = [
  { id: 'a-hdfc', vaultId: 'v', name: 'HDFC Salary 50100012345678', type: 'asset', subtype: 'bank', openingBalance: '10000' },
  { id: 'a-card', vaultId: 'v', name: 'Millennia Card', type: 'liability', subtype: 'credit_card', openingBalance: '0' },
  { id: 'x-food', vaultId: 'v', name: 'Food', type: 'expense', subtype: 'expense', openingBalance: '0' },
  { id: 'x-sal', vaultId: 'v', name: 'Salary', type: 'income', subtype: 'income', openingBalance: '0' },
];
let n = 0;
const txn = (amount: string, type: Txn['type'], categoryId: string, date: number, merchant: string | null, accountId = 'a-hdfc', note: string | null = null): Txn =>
  ({ id: `t${++n}`, vaultId: 'v', amount, type, categoryId, merchant, note, date, createdAt: date, accountId });

const txns: Txn[] = [
  txn('50000', 'income', 'c-sal', day(2026, 3, 1), 'ACME Payroll'),
  txn('450', 'expense', 'c-food', day(2026, 3, 3), 'Swiggy'),
  txn('550.50', 'expense', 'c-food', day(2026, 3, 9), 'swiggy', 'a-card', 'dinner with ravi@okaxis'),
  txn('20000', 'expense', 'c-rent', day(2026, 3, 5), 'Landlord UPI ramesh.k@ybl'),
  txn('300', 'expense', 'c-food', day(2026, 2, 10), 'Zomato'),
  txn('5000', 'investment', 'c-food', day(2026, 3, 6), 'Mutual fund'), // not spending
];
const postings = [
  ...postingsForEntry({ entryId: 'p1', vaultId: 'v', amount: '50000', type: 'income', moneyAccountId: 'a-hdfc', categoryAccountId: 'x-sal' }),
  ...postingsForEntry({ entryId: 'p2', vaultId: 'v', amount: '550.50', type: 'expense', moneyAccountId: 'a-card', categoryAccountId: 'x-food' }),
];
const data: AssistantData = {
  txns, categories: cats, accounts, postings,
  budgets: [{ id: 'b1', vaultId: 'v', categoryId: 'c-food', amountLimit: '1000', rolloverEnabled: false, alertThresholdPct: 80 }],
  recurring: [{ id: 'r1', vaultId: 'v', amount: '649', type: 'expense', categoryId: 'c-food', merchant: 'Netflix', frequency: 'monthly', nextRun: day(2026, 3, 20) }],
};
const run = (name: string, input: unknown = {}, c = ctx) => runAssistantTool(name, input, data, c);

describe('assistant tool schemas', () => {
  it('lists every tool once, strict, with every property required', () => {
    expect(ASSISTANT_TOOLS.map((t) => t.name)).toEqual([...ASSISTANT_TOOL_NAMES]);
    for (const t of ASSISTANT_TOOLS) {
      expect(t.strict).toBe(true);
      expect(t.input_schema.additionalProperties).toBe(false);
      expect(t.input_schema.required.sort()).toEqual(Object.keys(t.input_schema.properties).sort());
    }
  });
});

describe('assistant tools', () => {
  it('spend_by_category totals spending only, largest first', () => {
    const r = run('spend_by_category', { from: '2026-03-01', to: '2026-03-31' });
    expect(r.total).toBe('21000.50');
    expect(r.rows).toEqual([{ category: 'Rent', total: '20000.00' }, { category: 'Food', total: '1000.50' }]);
  });

  it('spend_by_merchant merges case variants and honours top_n', () => {
    const r = run('spend_by_merchant', { from: '2026-03-01', to: '2026-03-31', top_n: 2 });
    expect(r.rows).toEqual([
      { merchant: 'Landlord UPI [upi]', total: '20000.00' },
      { merchant: 'Swiggy', total: '1000.50' },
    ]);
  });

  it('search_transactions returns count and total of all matches, newest first, aliased', () => {
    const r = run('search_transactions', { query: 'swiggy', from: '2026-01-01', to: '2026-03-31', limit: 1 });
    expect(r.matchCount).toBe(2);
    expect((r.totals as Record<string, string>).expense).toBe('1000.50');
    expect(r.rows).toEqual([{ id: 't3', date: '2026-03-09', type: 'expense', amount: '550.50', category: 'Food', merchant: 'swiggy', account: 'Account B' }]);
  });

  it('search_transactions matches by category name too', () => {
    const r = run('search_transactions', { query: 'food', from: '2026-02-01', to: '2026-03-31', limit: 25 });
    expect(r.matchCount).toBe(4); // three meals and the investment tagged Food
  });

  it('never sends notes unless the user opted in, and scrubs them when they do', () => {
    const off = JSON.stringify(run('search_transactions', { query: 'dinner', from: '2026-03-01', to: '2026-03-31', limit: 5 }));
    expect(off).not.toContain('dinner');
    const on = run('search_transactions', { query: 'dinner', from: '2026-03-01', to: '2026-03-31', limit: 5 }, { ...ctx, includeNotes: true });
    expect((on.rows as { note: string }[])[0].note).toBe('dinner with [upi]');
  });

  it('balances aliases accounts and reports card debt as owed', () => {
    const r = run('balances');
    expect(r.rows).toEqual([
      { account: 'Account A', kind: 'bank', balance: '60000.00' },
      { account: 'Account B', kind: 'credit_card', owed: '550.50' },
    ]);
    expect(JSON.stringify(r)).not.toMatch(/HDFC|Millennia|5010001/);
  });

  it('recurring, safe_to_spend, anomalies and budget_status come from the shared domain code', () => {
    expect(run('recurring').rows).toEqual([{ type: 'expense', amount: '649.00', frequency: 'monthly', nextDate: '2026-03-20', category: 'Food', merchant: 'Netflix', account: null }]);
    expect(run('safe_to_spend')).toMatchObject({ remaining: '23350.50', daysLeft: 17 });
    // Food this month (1000.50) vs a 3-month average of 100: flagged.
    expect(run('anomalies').rows).toEqual([{ category: 'Food', thisMonth: '1000.50', threeMonthAverage: '100.00', ratio: 10.01 }]);
    expect(run('budget_status', { month: '2026-03' }).rows).toEqual([
      { category: 'Food', limit: '1000.00', spent: '1000.50', remaining: '-0.50', status: 'over' },
    ]);
  });

  it('rejects bad input with a ToolInputError the relay can show the model', () => {
    expect(() => run('spend_by_category', { from: '2026-02-30', to: '2026-03-01' })).toThrow(ToolInputError);
    expect(() => run('spend_by_category', { from: '2020-01-01', to: '2026-03-01' })).toThrow(/three years/);
    expect(() => run('spend_by_merchant', { from: '2026-03-01', to: '2026-03-31', top_n: 500 })).toThrow(/1 to 25/);
    expect(() => run('budget_status', { month: '2026-13' })).toThrow(ToolInputError);
    expect(() => run('delete_everything')).toThrow(/unknown tool/);
  });
});

describe('redaction', () => {
  it.each([
    ['UPI/ramesh.k@ybl/payment', 'UPI/[upi]/payment'],
    ['mail me at a.b@gmail.com', 'mail me at [email]'],
    ['NEFT 50100012345678 HDFC', 'NEFT [number] HDFC'],
    ['call +91 98765 43210', 'call [number]'],
    ['card XXXX1234 spend', 'card [number] spend'],
    ['Swiggy', 'Swiggy'],
    ['   ', null],
  ])('scrubText(%j) → %j', (input, expected) => {
    expect(scrubText(input)).toBe(expected);
  });

  it('aliases are stable and go past Z', () => {
    const a = new AccountAliases();
    const names = Array.from({ length: 28 }, (_, i) => a.alias(`id${i}`));
    expect(names[0]).toBe('Account A');
    expect(names[26]).toBe('Account AA');
    expect(a.alias('id0')).toBe('Account A');
    expect(a.alias(null)).toBeNull();
  });

  it('capResult drops rows from the end until the result fits', () => {
    const big = { rows: Array.from({ length: 500 }, (_, i) => ({ i, pad: 'x'.repeat(100) })) };
    const capped = capResult(big);
    expect(capped.truncated).toBe(true);
    expect(new TextEncoder().encode(JSON.stringify(capped)).length).toBeLessThanOrEqual(MAX_RESULT_BYTES);
    expect(capped.rows?.[0]).toEqual(big.rows[0]);
  });
});

describe('against the sample vault', () => {
  const vaultCats: Category[] = ['Food & Dining', 'Groceries', 'Rent', 'Salary', 'Shopping', 'Transport', 'Utilities', 'Entertainment', 'Health', 'Investments']
    .map((name, i) => ({ id: `c${i}`, vaultId: 'v', name }));
  const entries = sampleEntries({
    vaultId: 'v', profileId: 'p', now: NOW, uid: (() => { let i = 0; return () => `u${++i}`; })(),
    categories: vaultCats,
  });
  const of = <T,>(store: string) => entries.filter((e) => e.type === store).map((e) => e.value as unknown as T);
  const sample: AssistantData = {
    txns: of<Txn>(STORE.txn), accounts: of<Account>(STORE.account),
    categories: [...vaultCats, ...of<Category>(STORE.category)],
    budgets: [], recurring: [], postings: [],
  };

  it('every tool runs, stays under the size cap, and leaks no identifiers', () => {
    const inputs: Record<string, unknown> = {
      spend_by_category: { from: '2025-03-15', to: '2026-03-15' },
      spend_by_merchant: { from: '2025-03-15', to: '2026-03-15', top_n: 25 },
      search_transactions: { query: 'a', from: '2025-03-15', to: '2026-03-15', limit: 25 },
      budget_status: { month: '2026-03' },
    };
    expect(sample.txns.length).toBeGreaterThan(50);
    const byCat = runAssistantTool('spend_by_category', inputs.spend_by_category, sample, ctx);
    expect((byCat.rows as { category: string }[]).some((r) => r.category === 'Uncategorised')).toBe(false);
    for (const name of ASSISTANT_TOOL_NAMES) {
      const json = JSON.stringify(runAssistantTool(name, inputs[name] ?? {}, sample, ctx));
      expect(new TextEncoder().encode(json).length).toBeLessThanOrEqual(MAX_RESULT_BYTES);
      // Account names, the sample's note text, and anything number-like longer than an amount.
      expect(json).not.toMatch(/HDFC Salary|ICICI Spends|Emergency Fund|Millennia Card|\d{9,}|"Sample"/);
    }
  });
});
