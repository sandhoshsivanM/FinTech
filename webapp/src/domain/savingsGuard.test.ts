// The savings guard and need/want/save labels.
//
// The `shared fixture` group loads __fixtures__/savings_drawdown_cases.json, a
// byte-identical copy of test/fixtures/savings_drawdown_cases.json that the Dart
// suite also asserts against, so the two implementations cannot drift.
import { describe, test, expect } from 'vitest';
import { savingsDrawdown } from '@khazana/domain/savingsGuard';
import { categoryKind } from '@khazana/domain/categoryKind';
import type { Goal, Liability, RecurringRule, Txn } from '@khazana/domain/types';
import fixture from './__fixtures__/savings_drawdown_cases.json';

type FTxn = { amount: number; type: Txn['type']; day: number; monthOffset?: number; account?: string };
type FRule = { amount: number; type: Txn['type']; day: number; merchant?: string };
type FInput = { txns?: FTxn[]; recurring?: FRule[]; liabilities?: Omit<Liability, 'vaultId'>[] };
const { year, month, day, hour } = fixture.now;
const NOW = new Date(year, month - 1, day, hour).getTime();
const at = (d: number, offset = 0) => new Date(year, month - 1 + offset, d, 12).getTime();

const goals: Goal[] = [{
  id: 'g', vaultId: 'v', name: 'Emergency Fund', goalType: 'emergency_fund',
  targetAmount: '100000', currentAmount: '0', accountId: 'ef',
}];

function run(input: FInput) {
  const txns: Txn[] = (input.txns ?? []).map((t, i) => ({
    id: `t${i}`, vaultId: 'v', amount: String(t.amount), type: t.type, categoryId: 'c',
    date: at(t.day, t.monthOffset ?? 0), createdAt: NOW, accountId: t.account ?? 'bank',
  }));
  const recurring: RecurringRule[] = (input.recurring ?? []).map((r, i) => ({
    id: `r${i}`, vaultId: 'v', amount: String(r.amount), type: r.type, categoryId: 'c',
    frequency: 'monthly', nextRun: at(r.day), merchant: r.merchant ?? null,
  }));
  const liabilities: Liability[] = (input.liabilities ?? []).map((l) => ({ ...l, vaultId: 'v' }));
  return savingsDrawdown(txns, recurring, goals, NOW, liabilities);
}

describe('savingsDrawdown — shared fixture', () => {
  for (const c of fixture.cases) {
    test(c.name, () => {
      const r = run(c.input as FInput);
      expect({
        status: r.status,
        drawnSoFar: r.drawnSoFar.toString(),
        projected: r.projected.toString(),
        fromEmergencyFund: r.fromEmergencyFund.toString(),
      }).toEqual(c.expect);
    });
  }
});

describe('savingsDrawdown — edges', () => {
  test('an empty vault is on track', () => {
    expect(savingsDrawdown([], [], [], NOW).status).toBe('ok');
  });

  test('future-dated transactions do not count yet', () => {
    const r = run({ txns: [{ amount: 35000, type: 'income', day: 3 }, { amount: 50000, type: 'expense', day: 28 }] });
    expect(r.status).toBe('ok');
  });

  test('a goal without a linked account flags nothing as emergency spending', () => {
    const txns: Txn[] = [{ id: 'x', vaultId: 'v', amount: '5000', type: 'expense', categoryId: 'c', date: at(5), createdAt: NOW, accountId: 'ef' }];
    const unlinked: Goal[] = [{ ...goals[0], accountId: null }];
    expect(savingsDrawdown(txns, [], unlinked, NOW).fromEmergencyFund.toString()).toBe('0');
  });
});

describe('categoryKind', () => {
  test('defaults by built-in name, case and space insensitive', () => {
    expect(categoryKind({ name: 'Rent' })).toBe('need');
    expect(categoryKind({ name: ' shopping ' })).toBe('want');
    expect(categoryKind({ name: 'Investment' })).toBe('save');
  });
  test('Salary, Other and custom names stay unlabelled', () => {
    expect(categoryKind({ name: 'Salary' })).toBeNull();
    expect(categoryKind({ name: 'Other' })).toBeNull();
    expect(categoryKind({ name: 'Gym' })).toBeNull();
  });
  test('what the user set wins over the default', () => {
    expect(categoryKind({ name: 'Food', kind: 'need' })).toBe('need');
  });
  test('a stored value outside the three is ignored', () => {
    expect(categoryKind({ name: 'Food', kind: 'expense' as never })).toBe('want');
  });
});
