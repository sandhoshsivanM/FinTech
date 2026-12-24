// Twin of test/unit/category_rules_test.dart. Both run
// __fixtures__/category_rule_cases.json, a byte-identical copy of
// test/fixtures/category_rule_cases.json (the Dart suite checks the copy).
import { describe, expect, test } from 'vitest';
import { cleanPattern, matchRule, normalizeRuleText, retroMatches } from '@khazana/domain/categoryRules';
import type { CategoryRule, TxnType } from '@khazana/domain/types';
import fixture from './__fixtures__/category_rule_cases.json';

const rules = fixture.rules as CategoryRule[];

describe('matchRule', () => {
  for (const c of fixture.match) {
    test(c.name, () => {
      expect(matchRule(rules, { merchant: c.merchant, note: c.note, type: c.type as TxnType })?.id ?? null).toBe(c.expect);
    });
  }
  test('same length and age: the lower id wins, whatever the order', () => {
    const t = fixture.tie;
    const rs = t.rules as CategoryRule[];
    expect(matchRule(rs, { merchant: t.merchant, type: 'expense' })?.id).toBe(t.expect);
    expect(matchRule([...rs].reverse(), { merchant: t.merchant, type: 'expense' })?.id).toBe(t.expect);
  });
  test('a hostile, very long text returns quickly', () => {
    const start = performance.now();
    matchRule(rules, { merchant: 'swiggy '.repeat(50_000), type: 'expense' });
    expect(performance.now() - start).toBeLessThan(200);
  });
});

test('normalizeRuleText', () => {
  for (const c of fixture.normalize) expect(normalizeRuleText(c.in)).toBe(c.out);
});

test('cleanPattern', () => {
  for (const c of fixture.clean) expect(cleanPattern(c.in)).toBe(c.out);
});

test('retroMatches re-files only what this rule now decides', () => {
  const r = fixture.retro;
  const rs = r.rules as CategoryRule[];
  const got = retroMatches(rs, rs.find((x) => x.id === r.rule)!, r.txns.map((t) => ({ ...t, type: t.type as TxnType })));
  expect(got.map((t) => t.id)).toEqual(r.expect);
});
