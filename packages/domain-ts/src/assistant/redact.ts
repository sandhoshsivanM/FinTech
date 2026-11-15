// What a tool result may carry off the device (ADR 0009). Pure; no network.
//
// The model needs merchant and category names to answer at all, so those go,
// but with anything that identifies an account or a person scrubbed out. Real
// account names never go: they become stable aliases ("Account A").

/** Hard cap on one serialised tool result, well under the gateway's 64 KB body limit. */
export const MAX_RESULT_BYTES = 16 * 1024;
/** Hard cap on rows in any list a tool returns. */
export const MAX_ROWS = 25;
const MAX_TEXT = 60;

// Order matters: emails before UPI (both contain "@"), long digit runs last.
const EMAIL = /[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+\.[A-Za-z0-9.-]+/g;
const UPI = /[A-Za-z0-9._-]{2,}@[A-Za-z][A-Za-z0-9]{1,}/g;
// Card, account and phone numbers: 6+ digits, optionally broken by spaces or dashes.
const LONG_NUMBER = /\+?\d(?:[\s-]?\d){5,}/g;
// Already-masked numbers ("XXXX1234", "**** 1234") still point at one account.
const MASKED_NUMBER = /[Xx*•]{2,}[\s-]?\d{2,}/g;

/** Strips emails, UPI IDs and account/card/phone numbers, then trims. */
export function scrubText(input: string | null | undefined): string | null {
  if (input == null) return null;
  const out = input
    .replace(EMAIL, '[email]')
    .replace(UPI, '[upi]')
    .replace(MASKED_NUMBER, '[number]')
    .replace(LONG_NUMBER, '[number]')
    .replace(/\s+/g, ' ')
    .trim();
  if (!out) return null;
  return out.length > MAX_TEXT ? `${out.slice(0, MAX_TEXT - 1)}…` : out;
}

/** Stable "Account A", "Account B"… per account id, in the order first asked for. */
export class AccountAliases {
  private readonly map = new Map<string, string>();

  alias(accountId: string | null | undefined): string | null {
    if (!accountId) return null;
    let a = this.map.get(accountId);
    if (!a) {
      a = `Account ${toLetters(this.map.size)}`;
      this.map.set(accountId, a);
    }
    return a;
  }
}

function toLetters(n: number): string {
  let s = '';
  let i = n;
  do {
    s = String.fromCharCode(65 + (i % 26)) + s;
    i = Math.floor(i / 26) - 1;
  } while (i >= 0);
  return s;
}

const byteLength = (v: unknown): number => new TextEncoder().encode(JSON.stringify(v)).length;

/**
 * Enforces `MAX_RESULT_BYTES`. If the result is too big, rows are dropped from
 * the end of its `rows` array (results are sorted most-relevant first) and
 * `truncated` is set, so the model knows it is looking at a partial list.
 */
export function capResult<T extends { rows?: unknown[] }>(result: T): T & { truncated?: true } {
  if (byteLength(result) <= MAX_RESULT_BYTES) return result;
  if (!Array.isArray(result.rows)) throw new Error('assistant: tool result too large and not truncatable');
  const rows = [...result.rows];
  let capped: T & { truncated?: true } = { ...result, rows, truncated: true };
  while (rows.length > 0 && byteLength(capped) > MAX_RESULT_BYTES) {
    rows.pop();
    capped = { ...result, rows, truncated: true };
  }
  if (byteLength(capped) > MAX_RESULT_BYTES) throw new Error('assistant: tool result too large');
  return capped;
}
