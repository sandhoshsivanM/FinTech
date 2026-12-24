// Twin of test/unit/tax_harvest_test.dart. Both run
// __fixtures__/tax_harvest_cases.json, a byte-identical copy of
// test/fixtures/tax_harvest_cases.json (the Dart suite checks the copy).
import { describe, expect, test } from 'vitest';
import { harvestHints, type HarvestRule } from '@khazana/domain/taxHarvest';
import { TAX_RULES } from '@khazana/domain/tax';
import fixture from './__fixtures__/tax_harvest_cases.json';

const rules = fixture.rules as Record<string, HarvestRule>;

describe('harvestHints', () => {
  for (const c of fixture.cases) {
    test(c.name, () => expect(harvestHints(c.positions, c.asOf, rules, c.horizonDays)).toEqual(c.expect));
  }
  test('runs on the live rule table as is', () => {
    const r = harvestHints([{ id: 'a', label: 'A', assetType: 'equity_mf', bought: '2020-01-01', invested: '1', current: '2' }], '2026-12-24', TAX_RULES);
    expect(r.exempt[0].allowance).toBe('125000.00');
  });
});
