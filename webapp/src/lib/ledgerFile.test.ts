import { describe, expect, it } from 'vitest';
import type { Account, Posting, Transfer, Txn } from '@khazana/domain/types';
import { ledgerFile, ledgerInput, localDay } from '@khazana/screens/lib/ledgerFile';

const V = 'v1';
// Local noon and local 00:30, so the test holds in any time zone.
const noon = new Date(2026, 11, 3, 12).getTime();
const justAfterMidnight = new Date(2026, 11, 4, 0, 30).getTime();

const accounts: Account[] = [
  { id: 'a-bank', vaultId: V, name: 'HDFC', type: 'asset', subtype: 'bank', openingBalance: '1000' },
  { id: 'a-cash', vaultId: V, name: 'Cash', type: 'asset', subtype: 'cash', openingBalance: '0' },
  { id: 'e-food', vaultId: V, name: 'Food', type: 'expense', subtype: 'expense', openingBalance: '0' },
];
const txns: Txn[] = [
  { id: 't1', vaultId: V, amount: '250', type: 'expense', categoryId: 'c-food', merchant: '  ', note: null, date: justAfterMidnight, createdAt: 0 },
  { id: 't2', vaultId: V, amount: '90', type: 'expense', categoryId: 'c-gone', date: noon, createdAt: 0 },
];
const transfers: Transfer[] = [
  { id: 'x1', vaultId: V, amount: '100', fromAccountId: 'a-bank', toAccountId: 'a-cash', date: noon, note: 'ATM', createdAt: 0 },
];
const postings: Posting[] = [
  { id: 't1:dr', vaultId: V, entryId: 't1', accountId: 'e-food', amount: '250' },
  { id: 't1:cr', vaultId: V, entryId: 't1', accountId: 'a-bank', amount: '-250' },
  { id: 't2:dr', vaultId: V, entryId: 't2', accountId: 'e-food', amount: '90' },
  { id: 't2:cr', vaultId: V, entryId: 't2', accountId: 'a-cash', amount: '-90' },
  { id: 'x1:dr', vaultId: V, entryId: 'x1', accountId: 'a-cash', amount: '100' },
  { id: 'x1:cr', vaultId: V, entryId: 'x1', accountId: 'a-bank', amount: '-100' },
];
const src = { accounts, txns, transfers, postings, categories: [{ id: 'c-food', vaultId: V, name: 'Food' }], currencyCode: 'INR' };

describe('ledgerFile', () => {
  it('dates entries by the local calendar day', () => {
    expect(localDay(justAfterMidnight)).toBe('2026-12-04');
    const e = ledgerInput(src, noon).entries.find((x) => x.id === 't1')!;
    expect(e.date).toBe('2026-12-04');
  });

  it('names the payee from the merchant, then the category, then the type', () => {
    const byId = new Map(ledgerInput(src, noon).entries.map((e) => [e.id, e]));
    expect(byId.get('t1')!.payee).toBe('Food'); // blank merchant
    expect(byId.get('t2')!.payee).toBe('Expense'); // deleted category
    expect(byId.get('x1')).toMatchObject({ payee: 'Transfer', narration: 'ATM' });
  });

  it('writes a balanced file with a dated name', () => {
    const { filename, text } = ledgerFile(src, 'hledger', noon);
    expect(filename).toBe('khazana-ledger-2026-12-03.journal');
    expect(text).toContain('2026-12-03 Transfer | ATM\n  Assets:Bank:HDFC  -100.00 INR\n  Assets:Cash:Cash  100.00 INR');
    expect(ledgerFile(src, 'beancount', noon).filename).toBe('khazana-ledger-2026-12-03.beancount');
  });
});
