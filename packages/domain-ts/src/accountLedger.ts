// Double-entry ledger math — mirrors packages/khazana_domain/lib/services/account_ledger.dart.
// Postings are debit-signed (debit +, credit −); each entry's postings sum to
// zero. An account's balance is its debit-signed opening balance plus the sum of
// its postings. Net worth is the debit-signed balance of asset + liability
// accounts plus market-priced holdings (PRD §16).
import Decimal from 'decimal.js';
import { D, ZERO } from './money';
import type { Account, AccountType, Holding, Posting, Transfer, TxnType } from './types';

export const isDebitNormal = (t: AccountType): boolean =>
  t === 'asset' || t === 'expense';

export const isNetWorthType = (t: AccountType): boolean =>
  t === 'asset' || t === 'liability';

export const openingDebitSigned = (a: Account): Decimal =>
  isDebitNormal(a.type) ? D(a.openingBalance) : D(a.openingBalance).neg();

export interface EntryArgs {
  entryId: string;
  vaultId: string;
  amount: string; // positive magnitude
  type: TxnType;
  moneyAccountId: string; // cash / bank / credit-card account
  categoryAccountId: string; // income or expense contra account
}

/**
 * Balanced two-leg postings for a simple transaction. Sum is always zero.
 *
 * All three kinds share one shape — money account on one side, contra account
 * on the other — and what makes an investment purchase different from a spend
 * is only which contra account the caller supplies: an `asset` account for an
 * investment, an `expense` account for a spend. That is the whole of §3.2 at
 * the ledger level, and it is why the balance sheet reports an investment as
 * something you still own rather than as money that left.
 */
export function postingsForEntry(args: EntryArgs): Posting[] {
  const mag = D(args.amount).abs();
  const debit = args.type === 'income' ? args.moneyAccountId : args.categoryAccountId;
  const credit = args.type === 'income' ? args.categoryAccountId : args.moneyAccountId;
  return [
    { id: `${args.entryId}:dr`, vaultId: args.vaultId, entryId: args.entryId, accountId: debit, amount: mag.toString() },
    { id: `${args.entryId}:cr`, vaultId: args.vaultId, entryId: args.entryId, accountId: credit, amount: mag.neg().toString() },
  ];
}

/**
 * Balanced postings for a transfer between two of your own accounts.
 *
 * Debit the destination, credit the source. Both are asset accounts, so the
 * two legs cancel in `netWorthFromAccounts` — moving money does not create or
 * destroy any, and the Accounts page must not imply otherwise.
 */
export function postingsForTransfer(t: Transfer): Posting[] {
  const mag = D(t.amount).abs();
  return [
    { id: `${t.id}:dr`, vaultId: t.vaultId, entryId: t.id, accountId: t.toAccountId, amount: mag.toString() },
    { id: `${t.id}:cr`, vaultId: t.vaultId, entryId: t.id, accountId: t.fromAccountId, amount: mag.neg().toString() },
  ];
}

/** Whether a set of postings (typically one entry's) is balanced. */
export function isBalanced(postings: Posting[]): boolean {
  return postings.reduce((s, p) => s.plus(D(p.amount)), ZERO).isZero();
}

/** Whether every entry in the ledger sums to zero. */
export function allEntriesBalanced(postings: Posting[]): boolean {
  const byEntry = new Map<string, Decimal>();
  for (const p of postings) {
    byEntry.set(p.entryId, (byEntry.get(p.entryId) ?? ZERO).plus(D(p.amount)));
  }
  return [...byEntry.values()].every((s) => s.isZero());
}

/** Debit-signed balance per account: opening balance + Σ postings. */
export function accountBalances(accounts: Account[], postings: Posting[]): Map<string, Decimal> {
  const balances = new Map<string, Decimal>();
  for (const a of accounts) balances.set(a.id, openingDebitSigned(a));
  for (const p of postings) {
    balances.set(p.accountId, (balances.get(p.accountId) ?? ZERO).plus(D(p.amount)));
  }
  return balances;
}

/** Subtypes that hold spendable money. Mirrors the Flutter accounts screen. */
export const MONEY_SUBTYPES = ['bank', 'cash'] as const;

/** Accounts a balance can meaningfully be shown for, newest naming first. */
export function moneyAccounts(accounts: Account[]): Account[] {
  return accounts.filter(
    (a) => !a.archived && a.type === 'asset' && (MONEY_SUBTYPES as readonly string[]).includes(a.subtype),
  );
}

/**
 * Everything liquid: the balance of every live bank and cash account.
 *
 * The figure the dashboard calls "cash". Distinct from `netWorthFromAccounts`,
 * which also counts manual assets, and from summing transactions, which misses
 * opening balances entirely.
 */
export function liquidBalance(accounts: Account[], postings: Posting[]): Decimal {
  const balances = accountBalances(accounts, postings);
  return moneyAccounts(accounts).reduce((s, a) => s.plus(balances.get(a.id) ?? ZERO), ZERO);
}

/**
 * Money other people owe you: asset accounts with subtype `receivable`
 * ("Saravana"), one row per person with something outstanding.
 *
 * Lending is a transfer from a bank or cash account into one of these, and
 * being paid back is the reverse, so a loan to a friend is never counted as
 * spending. These accounts are not MONEY_SUBTYPES, so they stay out of
 * `liquidBalance` (it is not cash you hold) and in net worth (it is yours).
 */
export function receivables(
  accounts: Account[],
  postings: Posting[],
): { account: Account; balance: Decimal }[] {
  const balances = accountBalances(accounts, postings);
  return accounts
    .filter((a) => !a.archived && a.type === 'asset' && a.subtype === 'receivable')
    .map((account) => ({ account, balance: balances.get(account.id) ?? ZERO }))
    .filter((r) => r.balance.gt(0))
    .sort((a, b) => b.balance.comparedTo(a.balance));
}

/** Net worth from the chart of accounts alone (asset + liability balances). */
export function netWorthFromAccounts(accounts: Account[], postings: Posting[]): Decimal {
  const balances = accountBalances(accounts, postings);
  let nw = ZERO;
  for (const a of accounts) {
    if (isNetWorthType(a.type)) nw = nw.plus(balances.get(a.id) ?? ZERO);
  }
  return nw;
}

/** Market value of a holding: quantity × (lastPrice ?? avgCost). */
export function holdingMarketValue(h: Holding): Decimal {
  return D(h.quantity).times(D(h.lastPrice ?? h.avgCost));
}

/**
 * Full net worth: account-tracked cash/bank/credit/loan/manual assets plus
 * market-priced securities. Holdings are not mirrored as asset accounts, so
 * nothing is double-counted (PRD §16 invariant).
 */
export function netWorth(accounts: Account[], postings: Posting[], holdings: Holding[]): Decimal {
  const fromAccounts = netWorthFromAccounts(accounts, postings);
  const fromHoldings = holdings.reduce((s, h) => s.plus(holdingMarketValue(h)), ZERO);
  return fromAccounts.plus(fromHoldings);
}
