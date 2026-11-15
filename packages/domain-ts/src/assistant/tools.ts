// Ask Khazana's retrieval layer (ADR 0009): read-only tools the model may call,
// which run here, on the device, over the decrypted store. Every number in an
// answer is computed by this file, never by the model. Pure: no network, no
// storage, no clock (callers pass `now`).
import Decimal from 'decimal.js';
import { D, ZERO } from '../money';
import type { Account, Budget, Category, Posting, RecurringRule, Txn } from '../types';
import { isSpending } from '../types';
import { accountBalances, moneyAccounts } from '../accountLedger';
import { budgetRollover, evaluateBudget, spentForCategory } from '../finance';
import { safeToSpend, spendingAnomalies } from '../insights';
import { contains, custom, forMonth, type DateRange } from '../period';
import { AccountAliases, MAX_ROWS, capResult, scrubText } from './redact';

/** The slice of the store the tools read. A subset of `KhazanaData`. */
export interface AssistantData {
  txns: Txn[];
  categories: Category[];
  budgets: Budget[];
  recurring: RecurringRule[];
  accounts: Account[];
  postings: Posting[];
}

export interface ToolContext {
  now: number;
  /** The separate "Include notes" consent. Off unless the user turned it on. */
  includeNotes: boolean;
}

/** One tool, in the Messages API shape. `strict` keeps model input schema-valid. */
export interface AssistantToolSchema {
  name: AssistantToolName;
  description: string;
  input_schema: {
    type: 'object';
    properties: Record<string, unknown>;
    required: string[];
    additionalProperties: false;
  };
  strict: true;
}

export const ASSISTANT_TOOL_NAMES = [
  'spend_by_category',
  'spend_by_merchant',
  'search_transactions',
  'balances',
  'recurring',
  'safe_to_spend',
  'anomalies',
  'budget_status',
] as const;
export type AssistantToolName = (typeof ASSISTANT_TOOL_NAMES)[number];

/** Raised for input the tool refuses. The message is safe to show the model. */
export class ToolInputError extends Error {}

const DATE = { type: 'string', description: 'Local calendar date, YYYY-MM-DD.' };
const MONTH = { type: 'string', description: 'Calendar month, YYYY-MM.' };

const schema = (
  name: AssistantToolName,
  description: string,
  properties: Record<string, unknown> = {},
): AssistantToolSchema => ({
  name,
  description,
  input_schema: { type: 'object', properties, required: Object.keys(properties), additionalProperties: false },
  strict: true,
});

/**
 * The allow-list. The relay accepts exactly these schemas and nothing else, so
 * the list is part of the contract with `backend/services/Assistant`.
 */
export const ASSISTANT_TOOLS: readonly AssistantToolSchema[] = [
  schema('spend_by_category', 'Total spending per category between two dates, largest first. Spending excludes income, investments and transfers.', { from: DATE, to: DATE }),
  schema('spend_by_merchant', 'Total spending per merchant between two dates, largest first. top_n is 1 to 25.', { from: DATE, to: DATE, top_n: { type: 'integer' } }),
  schema('search_transactions', 'Find transactions whose merchant or category matches the query (case-insensitive words), between two dates, newest first. Returns up to `limit` rows (1 to 25) plus the count and total of every match.', { query: { type: 'string' }, from: DATE, to: DATE, limit: { type: 'integer' } }),
  schema('balances', 'Current balance of each bank and cash account, and the amount owed on each card and loan. Accounts are aliased.'),
  schema('recurring', 'Recurring rules (subscriptions, rent, salary): amount, frequency and next date.'),
  schema('safe_to_spend', 'Cash left to spend this month after income, spending, investments and recurring bills still due, and the per-day amount.'),
  schema('anomalies', 'Categories where spending this month is at least 1.5x the previous three-month average.'),
  schema('budget_status', 'Each budget for a month: limit (with rollover), spent, remaining and status.', { month: MONTH }),
];

// ---- Input parsing --------------------------------------------------------

const MAX_SPAN_MS = 3 * 366 * 86_400_000;

function parseDate(v: unknown, field: string): number {
  const m = typeof v === 'string' ? /^(\d{4})-(\d{2})-(\d{2})$/.exec(v) : null;
  if (!m) throw new ToolInputError(`${field} must be YYYY-MM-DD`);
  const [y, mo, d] = [Number(m[1]), Number(m[2]), Number(m[3])];
  const ms = new Date(y, mo - 1, d).getTime();
  const back = new Date(ms);
  if (back.getFullYear() !== y || back.getMonth() !== mo - 1 || back.getDate() !== d) {
    throw new ToolInputError(`${field} is not a real date`);
  }
  return ms;
}

function parseRange(input: Record<string, unknown>): DateRange {
  const from = parseDate(input.from, 'from');
  const to = parseDate(input.to, 'to');
  if (Math.abs(to - from) > MAX_SPAN_MS) throw new ToolInputError('date range is longer than three years');
  return custom(from, to);
}

function parseMonth(v: unknown): DateRange {
  const m = typeof v === 'string' ? /^(\d{4})-(\d{2})$/.exec(v) : null;
  const mo = m ? Number(m[2]) : 0;
  if (!m || mo < 1 || mo > 12) throw new ToolInputError('month must be YYYY-MM');
  return forMonth(new Date(Number(m[1]), mo - 1, 1).getTime());
}

function parseCount(v: unknown, field: string): number {
  if (typeof v !== 'number' || !Number.isInteger(v) || v < 1 || v > MAX_ROWS) {
    throw new ToolInputError(`${field} must be an integer from 1 to ${MAX_ROWS}`);
  }
  return v;
}

function parseQuery(v: unknown): string[] {
  if (typeof v !== 'string') throw new ToolInputError('query must be a string');
  const words = v.toLowerCase().split(/\s+/).filter(Boolean);
  if (words.length === 0 || v.length > 100) throw new ToolInputError('query must be 1 to 100 characters');
  return words;
}

// ---- Output helpers -------------------------------------------------------

const money = (d: Decimal): string => d.toFixed(2);
const pad = (n: number) => String(n).padStart(2, '0');
const isoDate = (ms: number): string => {
  const d = new Date(ms);
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`;
};
const rangeOut = (r: DateRange) => ({ from: isoDate(r.start), to: isoDate(r.end) });

function sumBy<K>(items: Txn[], key: (t: Txn) => K): Map<K, Decimal> {
  const out = new Map<K, Decimal>();
  for (const t of items) out.set(key(t), (out.get(key(t)) ?? ZERO).plus(D(t.amount)));
  return out;
}

/** Bank and cash accounts, plus cards and loans: what "my balances" means to a person. */
const balanceAccounts = (accounts: Account[]): Account[] => [
  ...moneyAccounts(accounts),
  ...accounts.filter((a) => !a.archived && a.type === 'liability'),
];

const descByAmount = <T extends { total: Decimal }>(a: T, b: T) => b.total.comparedTo(a.total);

// ---- The tools ------------------------------------------------------------

/** A JSON-safe, redacted, size-capped result. Serialise it and send it as-is. */
export type ToolResult = Record<string, unknown>;

/**
 * Runs one tool. Throws `ToolInputError` for bad input; the caller sends its
 * message back to the model as an error result.
 */
export function runAssistantTool(
  name: string,
  rawInput: unknown,
  data: AssistantData,
  ctx: ToolContext,
): ToolResult {
  const input = (rawInput && typeof rawInput === 'object' ? rawInput : {}) as Record<string, unknown>;
  const catName = new Map(data.categories.map((c) => [c.id, c.name]));
  const category = (id: string) => scrubText(catName.get(id)) ?? 'Uncategorised';
  const aliases = new AccountAliases();
  // Alias in a fixed order (the accounts list) so "Account A" means the same
  // account in every result of one conversation.
  for (const a of balanceAccounts(data.accounts)) aliases.alias(a.id);

  switch (name as AssistantToolName) {
    case 'spend_by_category': {
      const range = parseRange(input);
      const spend = data.txns.filter((t) => isSpending(t.type) && contains(range, t.date));
      const rows = [...sumBy(spend, (t) => t.categoryId)]
        .map(([id, total]) => ({ category: category(id), total }))
        .sort(descByAmount)
        .slice(0, MAX_ROWS)
        .map((r) => ({ category: r.category, total: money(r.total) }));
      return capResult({ range: rangeOut(range), currency: 'INR', total: money(spend.reduce((s, t) => s.plus(D(t.amount)), ZERO)), rows });
    }

    case 'spend_by_merchant': {
      const range = parseRange(input);
      const topN = parseCount(input.top_n, 'top_n');
      const spend = data.txns.filter((t) => isSpending(t.type) && contains(range, t.date));
      const merchantKey = (t: Txn) => scrubText(t.merchant)?.toLowerCase() ?? '(no merchant)';
      const display = new Map<string, string>();
      for (const t of spend) if (!display.has(merchantKey(t))) display.set(merchantKey(t), scrubText(t.merchant) ?? '(no merchant)');
      const rows = [...sumBy(spend, merchantKey)]
        .map(([key, total]) => ({ key, total }))
        .sort(descByAmount)
        .slice(0, topN)
        .map((r) => ({ merchant: display.get(r.key), total: money(r.total) }));
      return capResult({ range: rangeOut(range), currency: 'INR', rows });
    }

    case 'search_transactions': {
      const words = parseQuery(input.query);
      const range = parseRange(input);
      const limit = parseCount(input.limit, 'limit');
      const haystack = (t: Txn) =>
        [t.merchant, catName.get(t.categoryId), ctx.includeNotes ? t.note : null]
          .filter(Boolean).join(' ').toLowerCase();
      const matches = data.txns
        .filter((t) => contains(range, t.date) && words.every((w) => haystack(t).includes(w)))
        .sort((a, b) => b.date - a.date);
      const rows = matches.slice(0, limit).map((t) => ({
        id: t.id,
        date: isoDate(t.date),
        type: t.type,
        amount: money(D(t.amount)),
        category: category(t.categoryId),
        merchant: scrubText(t.merchant),
        account: aliases.alias(t.accountId),
        ...(ctx.includeNotes ? { note: scrubText(t.note) } : {}),
      }));
      const totalOf = (type: Txn['type']) => matches.filter((t) => t.type === type).reduce((s, t) => s.plus(D(t.amount)), ZERO);
      return capResult({
        range: rangeOut(range),
        currency: 'INR',
        matchCount: matches.length,
        totals: { expense: money(totalOf('expense')), income: money(totalOf('income')), investment: money(totalOf('investment')) },
        rows,
      });
    }

    case 'balances': {
      const bal = accountBalances(data.accounts, data.postings);
      // Ledger balances are debit-signed; a card or loan shows what is owed as a positive `owed`.
      const rows = balanceAccounts(data.accounts)
        .slice(0, MAX_ROWS)
        .map((a) => {
          const b = bal.get(a.id) ?? ZERO;
          return a.type === 'liability'
            ? { account: aliases.alias(a.id), kind: a.subtype, owed: money(b.neg()) }
            : { account: aliases.alias(a.id), kind: a.subtype, balance: money(b) };
        });
      return capResult({ asOf: isoDate(ctx.now), currency: 'INR', rows });
    }

    case 'recurring': {
      const rows = [...data.recurring]
        .sort((a, b) => a.nextRun - b.nextRun)
        .slice(0, MAX_ROWS)
        .map((r) => ({
          type: r.type,
          amount: money(D(r.amount)),
          frequency: r.frequency,
          nextDate: isoDate(r.nextRun),
          category: category(r.categoryId),
          merchant: scrubText(r.merchant),
          account: aliases.alias(r.accountId),
        }));
      return capResult({ currency: 'INR', rows });
    }

    case 'safe_to_spend': {
      const s = safeToSpend(data.txns, data.recurring, ctx.now);
      return { asOf: isoDate(ctx.now), currency: 'INR', remaining: money(s.remaining), perDay: money(s.perDay), daysLeft: s.daysLeft };
    }

    case 'anomalies': {
      const rows = spendingAnomalies(data.txns, ctx.now).slice(0, MAX_ROWS).map((a) => ({
        category: category(a.categoryId),
        thisMonth: money(a.current),
        threeMonthAverage: money(a.avg),
        ratio: Math.round(a.ratio * 100) / 100,
      }));
      return capResult({ asOf: isoDate(ctx.now), currency: 'INR', rows });
    }

    case 'budget_status': {
      const range = parseMonth(input.month);
      const rows = data.budgets.slice(0, MAX_ROWS).map((b) => {
        const p = evaluateBudget(b, spentForCategory(data.txns, b.categoryId, range), budgetRollover(b, data.txns, range));
        return { category: category(b.categoryId), limit: money(p.limit), spent: money(p.spent), remaining: money(p.remaining), status: p.status };
      });
      return capResult({ month: input.month, currency: 'INR', rows });
    }

    default:
      throw new ToolInputError(`unknown tool: ${String(name).slice(0, 40)}`);
  }
}
