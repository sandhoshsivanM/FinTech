// Twin of test/unit/split_test.dart. Both run the cases in
// __fixtures__/split_cases.json, a byte-identical copy of
// test/fixtures/split_cases.json (the Dart suite checks the copy).
import { describe, expect, test } from 'vitest';
import Decimal from 'decimal.js';
import {
  groupBalances,
  settleUp,
  shareTotal,
  splitShares,
  type SplitExpense,
  type SplitSettlement,
  type Transfer,
} from '@khazana/domain/split';
import fixture from './__fixtures__/split_cases.json';

interface Case {
  name: string;
  members: string[];
  expenses: SplitExpense[];
  settlements: SplitSettlement[];
  expect: {
    shares: Record<string, Record<string, string> | null>;
    balances: { member: string; balance: string }[];
    invalid: string[];
    transfers: Transfer[];
    shareTotals: Record<string, string>;
  };
}

describe('split fixture', () => {
  for (const c of fixture.cases as unknown as Case[]) {
    test(c.name, () => {
      for (const e of c.expenses) expect(splitShares(e, c.members), e.id).toEqual(c.expect.shares[e.id]);
      const b = groupBalances(c.members, c.expenses, c.settlements);
      expect(b.balances).toEqual(c.expect.balances);
      expect(b.invalid).toEqual(c.expect.invalid);
      expect(settleUp(b.balances)).toEqual(c.expect.transfers);
      for (const m of c.members) expect(shareTotal(m, c.members, c.expenses), m).toBe(c.expect.shareTotals[m]);
    });
  }
});

describe('split invariants', () => {
  // A small seeded generator, so a failure always reproduces.
  let seed = 7;
  const rand = (n: number) => {
    seed = (seed * 1103515245 + 12345) % 2 ** 31;
    return seed % n;
  };

  test('shares always add up to the bill, and settling up leaves everyone square', () => {
    const members = ['m0', 'm1', 'm2', 'm3', 'm4', 'm5'];
    for (let round = 0; round < 200; round++) {
      const expenses: SplitExpense[] = [];
      for (let i = 0; i < 1 + rand(8); i++) {
        const amount = (1 + rand(999_999)) / 100;
        const among = members.filter(() => rand(2) === 1);
        if (among.length === 0) among.push('m0');
        const kind = rand(2) === 0 ? 'equal' : 'percent';
        const rule: SplitExpense['rule'] =
          kind === 'equal'
            ? { kind, among }
            : {
                kind,
                shares: among.map((m, j) => ({
                  member: m,
                  // Uneven percentages that still add to exactly 100.
                  value: j === among.length - 1 ? ((10_000 - (among.length - 1) * 713) / 100).toFixed(2) : '7.13',
                })),
              };
        expenses.push({ id: `e${i}`, paidBy: members[rand(6)], amount: amount.toFixed(2), rule });
      }
      const valid = expenses.filter((e) => splitShares(e, members));
      expect(valid).toHaveLength(expenses.length);
      for (const e of valid) {
        const sum = Object.values(splitShares(e, members)!).reduce((s, x) => s.plus(x), new Decimal(0));
        expect(sum.toFixed(2)).toBe(e.amount);
      }
      const b = groupBalances(members, valid);
      const left = new Map(b.balances.map((x) => [x.member, new Decimal(x.balance)]));
      const pay = settleUp(b.balances);
      expect(pay.length).toBeLessThanOrEqual(Math.max(0, b.balances.filter((x) => !new Decimal(x.balance).isZero()).length - 1));
      for (const t of pay) {
        left.set(t.from, left.get(t.from)!.plus(t.amount));
        left.set(t.to, left.get(t.to)!.minus(t.amount));
      }
      for (const v of left.values()) expect(v.isZero()).toBe(true);
    }
  });
});
