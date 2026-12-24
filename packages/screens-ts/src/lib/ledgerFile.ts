/**
 * Maps the vault's records onto the neutral input of `toLedgerText`, and names
 * the file. Kept apart from the component so the mapping is tested without a
 * store.
 *
 * Dates are the user's local calendar day, the same day the app shows: an
 * entry made at 00:30 IST belongs to that day, not to the UTC day before it.
 */
import type { Account, Category, Posting, Transfer, Txn } from '@khazana/domain/types';
import { toLedgerText, type LedgerFormat, type LedgerInput } from '@khazana/domain/ledgerExport';

const TYPE_LABEL: Record<Txn['type'], string> = { income: 'Income', expense: 'Expense', investment: 'Investment' };

export interface LedgerSource {
  accounts: Account[];
  postings: Posting[];
  txns: Txn[];
  transfers: Transfer[];
  categories: Category[];
  currencyCode: string;
}

/** YYYY-MM-DD in the device's own time zone. */
export function localDay(epochMs: number): string {
  const d = new Date(epochMs);
  const p = (n: number) => String(n).padStart(2, '0');
  return `${d.getFullYear()}-${p(d.getMonth() + 1)}-${p(d.getDate())}`;
}

export function ledgerInput(src: LedgerSource, now: number): LedgerInput {
  const category = new Map(src.categories.map((c) => [c.id, c.name]));
  return {
    accounts: src.accounts.map((a) => ({
      id: a.id, name: a.name, type: a.type, subtype: a.subtype, openingBalance: a.openingBalance,
    })),
    entries: [
      ...src.txns.map((t) => ({
        id: t.id,
        date: localDay(t.date),
        payee: t.merchant?.trim() || category.get(t.categoryId) || TYPE_LABEL[t.type],
        narration: t.note?.trim() ?? '',
      })),
      ...src.transfers.map((t) => ({
        id: t.id, date: localDay(t.date), payee: 'Transfer', narration: t.note?.trim() ?? '',
      })),
    ],
    postings: src.postings.map((p) => ({ entryId: p.entryId, accountId: p.accountId, amount: p.amount })),
    currency: src.currencyCode,
    exportedOn: localDay(now),
  };
}

export const LEDGER_EXT: Record<LedgerFormat, string> = { beancount: 'beancount', hledger: 'journal' };

export function ledgerFile(src: LedgerSource, format: LedgerFormat, now: number) {
  return {
    filename: `khazana-ledger-${localDay(now)}.${LEDGER_EXT[format]}`,
    text: toLedgerText(ledgerInput(src, now), format),
  };
}
