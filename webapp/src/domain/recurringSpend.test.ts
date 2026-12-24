// Twin of test/unit/recurring_spend_test.dart. Both run the cases in
// __fixtures__/recurring_spend_cases.json, a byte-identical copy of
// test/fixtures/recurring_spend_cases.json (the Dart suite checks the copy).
import { describe, expect, test } from 'vitest';
import { detectRecurringSpend, ruleFieldsFromSpend } from '@khazana/domain/recurringSpend';
import type { RecurringRule, Txn, TxnType } from '@khazana/domain/types';
import fixture from './__fixtures__/recurring_spend_cases.json';

const noon = (iso: string) => {
  const [y, m, d] = iso.split('-').map(Number);
  return new Date(y, m - 1, d, 12).getTime();
};
const iso = (ms: number) => {
  const d = new Date(ms);
  return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;
};

describe('detectRecurringSpend (shared cases)', () => {
  for (const c of fixture.cases) {
    test(c.name, () => {
      const txns: Txn[] = c.txns.map((t) => ({
        id: t.id, vaultId: 'v', amount: t.amount, type: 'expense', categoryId: t.categoryId,
        merchant: t.merchant, date: noon(t.date), createdAt: noon(t.date), accountId: t.accountId,
      }));
      const rules: RecurringRule[] = c.rules.map((r, i) => ({
        id: `r${i}`, vaultId: 'v', amount: '1', type: r.type as TxnType, categoryId: 'c',
        merchant: r.merchant, frequency: 'monthly', nextRun: 0,
      }));
      const found = detectRecurringSpend(txns, rules, noon(c.now)).map((s) => ({
        payerKey: s.payerKey, merchant: s.merchant, frequency: s.frequency,
        typicalAmount: s.typicalAmount.toString(), yearlyCost: s.yearlyCost.toString(),
        categoryId: s.categoryId, accountId: s.accountId,
        lastDate: iso(s.lastDate), nextDate: iso(s.nextDate), txnIds: [...s.txnIds].sort(),
      }));
      expect(found).toEqual(c.expect);
    });
  }
});

test('income is never offered as a repeating expense', () => {
  const txns: Txn[] = ['2026-10-01', '2026-11-01', '2026-12-01'].map((d, i) => ({
    id: `s${i}`, vaultId: 'v', amount: '85000', type: 'income', categoryId: 'c',
    merchant: 'Acme salary', date: noon(d), createdAt: noon(d),
  }));
  expect(detectRecurringSpend(txns, [], noon('2026-12-24'))).toEqual([]);
});

test('a find becomes a recurring expense due on the next expected date', () => {
  const txns: Txn[] = ['2026-10-12', '2026-11-12', '2026-12-12'].map((d, i) => ({
    id: `n${i}`, vaultId: 'v', amount: '649', type: 'expense', categoryId: 'c-subs',
    merchant: 'Netflix', date: noon(d), createdAt: noon(d), accountId: 'a1',
  }));
  const [s] = detectRecurringSpend(txns, [], noon('2026-12-24'));
  expect(ruleFieldsFromSpend(s)).toEqual({
    amount: '649', type: 'expense', categoryId: 'c-subs', merchant: 'Netflix',
    frequency: 'monthly', nextRun: noon('2027-01-12'), accountId: 'a1',
  });
});
