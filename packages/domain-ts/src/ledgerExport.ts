// The vault's double-entry ledger as plain text, for Beancount or hledger, so
// a person can check their own books in tools Khazana does not control.
// Mirrors packages/khazana_domain/lib/services/ledger_export.dart; both suites
// run test/fixtures/ledger_export_cases.json.
//
// Input is neutral (dates already as YYYY-MM-DD, amounts as decimal strings)
// so each app maps its own records and the two twins share every rule.
import Decimal from 'decimal.js';

export type LedgerFormat = 'beancount' | 'hledger';

export interface LedgerAccount {
  id: string;
  name: string;
  /** asset | liability | income | expense | equity */
  type: string;
  subtype: string;
  /** Natural magnitude, ≥ 0; the sign comes from the type. */
  openingBalance: string;
}

export interface LedgerEntry {
  id: string;
  date: string; // YYYY-MM-DD
  payee: string;
  narration: string;
}

export interface LedgerPosting {
  entryId: string;
  accountId: string;
  /** Debit-signed: debit +, credit −. */
  amount: string;
}

export interface LedgerInput {
  accounts: LedgerAccount[];
  entries: LedgerEntry[];
  postings: LedgerPosting[];
  currency: string;
  /** YYYY-MM-DD, written in the header; passed in so output is reproducible. */
  exportedOn: string;
}

const ROOT: Record<string, string> = {
  asset: 'Assets', liability: 'Liabilities', income: 'Income', expense: 'Expenses', equity: 'Equity',
};
const GROUP: Record<string, string> = {
  bank: 'Bank', cash: 'Cash', investment: 'Investments', receivable: 'Receivable',
  credit_card: 'Cards', loan: 'Loans', manual_asset: 'Property',
};
const OPENING = 'Equity:Opening-Balances';

// Common Latin accents, so "Café" reads "Cafe" rather than "Caf". The same
// table is in the Dart twin (Dart has no Unicode normalisation built in).
const ACCENTS: Record<string, string> = {
  à: 'a', á: 'a', â: 'a', ã: 'a', ä: 'a', å: 'a', ç: 'c', è: 'e', é: 'e', ê: 'e', ë: 'e',
  ì: 'i', í: 'i', î: 'i', ï: 'i', ñ: 'n', ò: 'o', ó: 'o', ô: 'o', õ: 'o', ö: 'o',
  ù: 'u', ú: 'u', û: 'u', ü: 'u', ý: 'y', ÿ: 'y',
};

/** One account-name component: starts with a capital or digit, then letters, digits, '-'. */
function component(name: string): string {
  const plain = [...name].map((ch) => {
    const lower = ACCENTS[ch.toLowerCase()];
    return lower === undefined ? ch : ch === ch.toLowerCase() ? lower : lower.toUpperCase();
  }).join('');
  const words = plain.replace(/[^A-Za-z0-9]+/g, ' ').trim().split(' ').filter(Boolean);
  const s = words.map((w) => w[0].toUpperCase() + w.slice(1)).join('-');
  return s === '' ? 'Account' : s;
}

/** Beancount wants a currency of capitals; anything else falls back to INR. */
function currencyCode(c: string): string {
  return /^[A-Z][A-Z0-9'._-]{0,22}[A-Z0-9]$/.test(c) ? c : 'INR';
}

/** Two decimals at least, never fewer than the amount has, so entries still balance. */
function money(a: Decimal.Value): string {
  const d = new Decimal(a);
  return d.toFixed(Math.max(2, d.decimalPlaces()));
}

function quote(s: string): string {
  return `"${s.replace(/[\r\n]+/g, ' ').replace(/\\/g, '\\\\').replace(/"/g, '\\"')}"`;
}

function oneLine(s: string): string {
  return s.replace(/[\r\n|;]+/g, ' ').replace(/\s+/g, ' ').trim();
}

/** Code-unit order, the same as Dart's compareTo (localeCompare is not). */
const cmp = (x: string, y: string) => (x < y ? -1 : x > y ? 1 : 0);

/** Account names, unique, in a stable order. */
function accountNames(accounts: LedgerAccount[]): Map<string, string> {
  const names = new Map<string, string>();
  const taken = new Set<string>([OPENING]);
  const sorted = [...accounts].sort((x, y) => cmp(x.id, y.id));
  for (const a of sorted) {
    const root = ROOT[a.type] ?? 'Equity';
    const group = (a.type === 'asset' || a.type === 'liability') ? GROUP[a.subtype] : undefined;
    const base = [root, ...(group ? [group] : []), component(a.name)].join(':');
    let name = base;
    for (let n = 2; taken.has(name); n++) name = `${base}-${n}`;
    taken.add(name);
    names.set(a.id, name);
  }
  return names;
}

export function toLedgerText(input: LedgerInput, format: LedgerFormat): string {
  const cur = currencyCode(input.currency);
  const names = accountNames(input.accounts);
  const entryById = new Map(input.entries.map((e) => [e.id, e]));
  const legs = new Map<string, LedgerPosting[]>();
  for (const p of input.postings) {
    if (!entryById.has(p.entryId)) continue;
    const list = legs.get(p.entryId);
    if (list) list.push(p); else legs.set(p.entryId, [p]);
  }
  const nameOf = (id: string) => {
    let n = names.get(id);
    if (!n) {
      n = `Equity:Unknown-${component(id).slice(0, 12)}`;
      names.set(id, n);
    }
    return n;
  };

  const entries = input.entries
    .filter((e) => legs.has(e.id))
    .sort((x, y) => (x.date === y.date ? cmp(x.id, y.id) : x.date < y.date ? -1 : 1));
  const first = entries[0]?.date ?? input.exportedOn;

  const openings: { account: string; amount: Decimal }[] = [];
  for (const a of [...input.accounts].sort((x, y) => cmp(x.id, y.id))) {
    const o = new Decimal(a.openingBalance || '0');
    if (o.isZero()) continue;
    if (a.type === 'asset') openings.push({ account: nameOf(a.id), amount: o });
    else if (a.type === 'liability') openings.push({ account: nameOf(a.id), amount: o.neg() });
  }

  // Resolve every posting's name before the account list is written.
  for (const list of legs.values()) for (const p of list) nameOf(p.accountId);
  const all = [...new Set([...names.values(), ...(openings.length ? [OPENING] : [])])].sort();

  const out: string[] = [];
  const bean = format === 'beancount';
  out.push(`; Exported from Khazana on ${input.exportedOn}. Plain text: not encrypted.`);
  if (bean) out.push(`option "operating_currency" "${cur}"`);
  out.push('');
  for (const n of all) out.push(bean ? `${first} open ${n} ${cur}` : `account ${n}`);
  out.push('');

  const leg = (account: string, amount: Decimal.Value) => `  ${account}  ${money(amount)} ${cur}`;
  if (openings.length) {
    out.push(bean ? `${first} * "Opening balances"` : `${first} Opening balances`);
    let sum = new Decimal(0);
    for (const o of openings) { out.push(leg(o.account, o.amount)); sum = sum.plus(o.amount); }
    out.push(leg(OPENING, sum.neg()));
    out.push('');
  }
  for (const e of entries) {
    const payee = oneLine(e.payee);
    const narration = oneLine(e.narration);
    out.push(bean
      ? `${e.date} * ${quote(payee)} ${quote(narration)}`
      : `${e.date} ${[payee, narration].filter(Boolean).join(' | ') || 'Entry'}`);
    const list = [...legs.get(e.id)!].sort((x, y) => cmp(nameOf(x.accountId), nameOf(y.accountId)) || cmp(x.amount, y.amount));
    for (const p of list) out.push(leg(nameOf(p.accountId), p.amount));
    out.push('');
  }
  return out.join('\n');
}
