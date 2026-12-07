// Debt due dates, the double-count guard, reminders and the cost of a new loan.
//
// The `shared fixture` group loads __fixtures__/liability_dues_cases.json, a
// byte-identical copy of test/fixtures/liability_dues_cases.json that the Dart
// suite also asserts against.
import { describe, test, expect } from 'vitest';
import {
  coveredByRecurring, liabilityDueEvents, liabilityDues, monthlyPayment, newLoanImpact,
} from '@khazana/domain/liabilityDues';
import { guessCategory } from '@khazana/domain/categoryGuess';
import type { Liability, RecurringRule } from '@khazana/domain/types';
import fixture from './__fixtures__/liability_dues_cases.json';

const { year, month, day, hour } = fixture.now;
const NOW = new Date(year, month - 1, day, hour).getTime();
const DAY = 86_400_000;
const L = (over: Partial<Liability>): Liability => ({
  id: 'l', vaultId: 'v', name: 'Loan', kind: 'loan', principal: '0', aprPct: '0', ...over,
});

describe('liabilityDues — shared fixture', () => {
  for (const c of fixture.cases) {
    test(c.name, () => {
      const ls = c.liabilities.map((l) => ({ ...l, vaultId: 'v' }) as Liability);
      const got = liabilityDues(ls, NOW, NOW + fixture.windowDays * DAY).map((d) => ({
        id: d.liabilityId, amount: d.amount.toString(), dueAt: d.dueAt,
      }));
      const want = c.expect.map((e) => ({
        id: e.id, amount: e.amount, dueAt: new Date(year, month - 1 + e.monthOffset, e.day, 12).getTime(),
      }));
      expect(got).toEqual(want);
    });
  }
});

describe('monthlyPayment', () => {
  test('a card is paid in full', () => {
    expect(monthlyPayment(L({ kind: 'credit_card', principal: '4200.50' })).toString()).toBe('4200.5');
  });
  test('a stated EMI wins over the formula', () => {
    expect(monthlyPayment(L({ kind: 'bnpl', principal: '3499', emiAmount: '1167', instalmentsLeft: 9 })).toString()).toBe('1167');
  });
  test('nothing says how long it runs → no payment rather than a guess', () => {
    expect(monthlyPayment(L({ principal: '5000', aprPct: '18' })).toString()).toBe('0');
  });
});

describe('coveredByRecurring', () => {
  const rule = (merchant: string | null, type: RecurringRule['type'] = 'expense'): RecurringRule => ({
    id: 'r', vaultId: 'v', amount: '1000', type, categoryId: 'c', frequency: 'monthly', nextRun: NOW, merchant,
  });
  test('matches on name or lender, either way round, ignoring case', () => {
    expect(coveredByRecurring(L({ name: 'HDFC Home Loan' }), [rule('hdfc home loan EMI')])).toBe(true);
    expect(coveredByRecurring(L({ name: 'Phone', lender: 'Snapmint' }), [rule('SNAPMINT')])).toBe(true);
  });
  test('a bare "EMI", an income rule or an unrelated merchant does not count', () => {
    const l = L({ name: 'Bike loan', lender: 'Bajaj' });
    expect(coveredByRecurring(l, [rule('EM'), rule('Bajaj', 'income'), rule('Netflix'), rule(null)])).toBe(false);
  });
});

describe('liabilityDueEvents', () => {
  test('one reminder per debt — its next payment — as a bill', () => {
    const events = liabilityDueEvents([
      L({ id: 'c', name: 'Axis card', kind: 'credit_card', principal: '8000', dueDay: 25 }),
      L({ id: 's', name: 'Snapmint', kind: 'bnpl', principal: '2333', emiAmount: '1167', dueDay: 5, instalmentsLeft: 2 }),
    ], NOW, '/liabilities');
    expect(events.map((e) => [e.id, e.category, e.label, e.amountText])).toEqual([
      ['c', 'bills', 'Pay Axis card in full', '8000.00'],
      ['s', 'bills', 'Snapmint EMI', '1167.00'],
    ]);
    expect(new Date(events[0].dueAt).getDate()).toBe(25);
    expect(events.every((e) => e.deepLink === '/liabilities')).toBe(true);
  });
});

describe('newLoanImpact', () => {
  test('a no-cost pay-later loan costs nothing extra and adds its EMI', () => {
    const existing = [L({ id: 'a', kind: 'bnpl', principal: '1970', emiAmount: '985', instalmentsLeft: 2 })];
    const r = newLoanImpact(existing, L({ id: 'new', kind: 'bnpl', principal: '3499', instalmentsLeft: 3 }));
    expect(r.monthly.toString()).toBe('1166.33');
    expect(r.months).toBe(3);
    expect(r.extraCost!.toString()).toBe('0');
    expect([r.emisBefore.toString(), r.emisAfter.toString()]).toEqual(['985', '2151.33']);
  });
  test('interest shows as the extra cost; a card adds no EMI', () => {
    const r = newLoanImpact(
      [L({ id: 'c', kind: 'credit_card', principal: '9000' })],
      L({ id: 'new', principal: '100000', aprPct: '12', termMonths: 12 }),
    );
    expect(r.monthly.toString()).toBe('8884.88');
    expect(r.extraCost!.toString()).toBe('6618.56');
    expect(r.emisBefore.toString()).toBe('0');
  });
  test('editing a loan replaces it rather than adding it twice', () => {
    const loan = L({ id: 'x', kind: 'bnpl', principal: '1000', emiAmount: '500', instalmentsLeft: 2 });
    const r = newLoanImpact([loan], { ...loan, emiAmount: '250', instalmentsLeft: 4 });
    expect([r.emisBefore.toString(), r.emisAfter.toString()]).toEqual(['0', '250']);
  });
});

describe('pay-later payments are filed under EMI', () => {
  test.each(['SNAPMINT FINSERV', 'Axio repayment', 'LazyPay bill', 'Simpl pay later', 'ZestMoney EMI'])('%s', (d) => {
    expect(guessCategory(d, 'expense')).toBe('EMI');
  });
  test('"simple" is not Simpl', () => {
    expect(guessCategory('simple bakery', 'expense')).toBe('Food');
  });
});
