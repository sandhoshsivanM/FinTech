// User-written category rules: "anything that says Swiggy is Food".
//
// Mirrors packages/khazana_domain/lib/services/category_rules.dart; both
// suites run test/fixtures/category_rule_cases.json.
//
// A rule matches when its words appear, whole and in order, in the merchant or
// note: "ola" files "Ola Cabs" but not "Coca Cola", because "ola" inside
// "cola" is not a whole word. When several rules match, the longest pattern
// wins, as the more specific one: "amazon prime" beats "amazon". Then the
// older rule, then the id, so the answer never depends on list order.
import type { CategoryRule, TxnType } from './types';

/** Longest pattern kept, in characters, after normalising. */
export const MAX_PATTERN = 60;
/** Text past this is not read: a merchant plus a note never needs more. */
const MAX_TEXT = 2000;

/** Lower case, every run of non-letters and non-digits to one space, trimmed. */
export function normalizeRuleText(s: string): string {
  return s.slice(0, MAX_TEXT).toLowerCase().replace(/[^\p{L}\p{N}]+/gu, ' ').trim();
}

/** The pattern as stored, or null when it is too short or too long to be a rule. */
export function cleanPattern(raw: string): string | null {
  const p = normalizeRuleText(raw);
  return p.length >= 2 && p.length <= MAX_PATTERN ? p : null;
}

export interface RuleSubject {
  merchant?: string | null;
  note?: string | null;
  type: TxnType;
}

const cmp = (x: string, y: string) => (x < y ? -1 : x > y ? 1 : 0);

/** The rule that decides this entry's category, or null when none matches. */
export function matchRule(rules: CategoryRule[], subject: RuleSubject): CategoryRule | null {
  const hay = ` ${normalizeRuleText(`${subject.merchant ?? ''} ${subject.note ?? ''}`)} `;
  if (hay.trim() === '') return null;
  let best: CategoryRule | null = null;
  let bestLen = -1;
  for (const r of rules) {
    if (r.appliesTo && r.appliesTo !== subject.type) continue;
    const p = cleanPattern(r.pattern);
    if (p === null || !hay.includes(` ${p} `)) continue;
    const better = best === null
      || p.length > bestLen
      || (p.length === bestLen && (r.createdAt < best.createdAt
        || (r.createdAt === best.createdAt && cmp(r.id, best.id) < 0)));
    if (better) { best = r; bestLen = p.length; }
  }
  return best;
}

/**
 * The past entries this rule would re-file: those it now decides (no longer
 * matching rule beats it) and that sit in a different category today.
 */
export function retroMatches<T extends RuleSubject & { id: string; categoryId: string }>(
  rules: CategoryRule[], rule: CategoryRule, txns: T[],
): T[] {
  const all = rules.some((r) => r.id === rule.id) ? rules : [...rules, rule];
  return txns.filter((t) => t.categoryId !== rule.categoryId && matchRule(all, t)?.id === rule.id);
}
