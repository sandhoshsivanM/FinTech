// Twin of test/unit/time_weighted_return_test.dart. Both run
// __fixtures__/twr_cases.json, a byte-identical copy of
// test/fixtures/twr_cases.json (the Dart suite checks the copy).
import { describe, expect, test } from 'vitest';
import { chainedReturn, flowsFromInvested, timeWeightedReturn, type TwrResult } from '@khazana/domain/twr';
import fixture from './__fixtures__/twr_cases.json';

function same(got: TwrResult | null, want: TwrResult | null) {
  if (want === null) return expect(got).toBeNull();
  expect(got).not.toBeNull();
  expect(got!.total).toBeCloseTo(want.total, 9);
  if (want.annualised === null) expect(got!.annualised).toBeNull();
  else expect(got!.annualised).toBeCloseTo(want.annualised, 9);
  expect([got!.from, got!.to, got!.periods]).toEqual([want.from, want.to, want.periods]);
}

describe('timeWeightedReturn', () => {
  for (const c of fixture.twr) test(c.name, () => same(timeWeightedReturn(c.values, c.flows), c.expect as TwrResult | null));
});

describe('flowsFromInvested + chainedReturn', () => {
  for (const c of fixture.invested) {
    test(c.name, () => {
      const { values, flows } = flowsFromInvested(c.snaps);
      same(chainedReturn(values, flows), c.expect as TwrResult | null);
    });
  }
});
