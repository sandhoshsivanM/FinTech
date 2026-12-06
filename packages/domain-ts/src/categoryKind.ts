// Need / want / save for a category. Pure; mirrored in Dart by
// packages/khazana_domain/lib/services/category_kind.dart.
import type { Category, CategoryKind } from './types';

/**
 * Defaults for the built-in category names. Anything else — and Salary and
 * Other, which are not spending choices — stays unlabelled until the user says.
 *
 * Food defaults to want because in practice it is mostly eating out and
 * delivery; someone whose Food is groceries flips it to need once.
 */
export const DEFAULT_CATEGORY_KINDS: Readonly<Record<string, CategoryKind>> = {
  rent: 'need',
  utilities: 'need',
  health: 'need',
  emi: 'need',
  transport: 'need',
  food: 'want',
  shopping: 'want',
  entertainment: 'want',
  investment: 'save',
};

const KINDS: readonly string[] = ['need', 'want', 'save'];

/**
 * The category's kind: what the user set, else the default for its name, else
 * null. A stored value that is not one of the three (written by a newer build,
 * or garbage from an import) is ignored rather than trusted.
 */
export function categoryKind(cat: Pick<Category, 'name' | 'kind'>): CategoryKind | null {
  if (cat.kind && KINDS.includes(cat.kind)) return cat.kind;
  return DEFAULT_CATEGORY_KINDS[cat.name.trim().toLowerCase()] ?? null;
}
