// Twin of test/unit/ledger_export_test.dart. Both run the case in
// __fixtures__/ledger_export_cases.json, a byte-identical copy of
// test/fixtures/ledger_export_cases.json (the Dart suite checks the copy).
import { describe, expect, test } from 'vitest';
import { toLedgerText, type LedgerInput } from '@khazana/domain/ledgerExport';
import fixture from './__fixtures__/ledger_export_cases.json';

const input = fixture.input as LedgerInput;

describe('toLedgerText', () => {
  test('beancount', () => expect(toLedgerText(input, 'beancount')).toBe(fixture.beancount));
  test('hledger', () => expect(toLedgerText(input, 'hledger')).toBe(fixture.hledger));

  test('every exported entry balances', () => {
    // Each block of legs after a dated header must sum to zero.
    for (const block of fixture.beancount.split('\n\n').filter((b) => /^\d{4}-\d{2}-\d{2} \*/.test(b))) {
      const sum = block.split('\n').slice(1).filter((l) => l.trim() !== '')
        .map((l) => Number(l.trim().split(/\s+/)[1]))
        .reduce((a, b) => a + b, 0);
      expect(Math.abs(sum)).toBeLessThan(1e-9);
    }
  });

  test('an empty vault still makes a valid file', () => {
    const text = toLedgerText({ accounts: [], entries: [], postings: [], currency: 'INR', exportedOn: '2026-12-24' }, 'beancount');
    expect(text).toBe('; Exported from Khazana on 2026-12-24. Plain text: not encrypted.\noption "operating_currency" "INR"\n\n');
  });
});
