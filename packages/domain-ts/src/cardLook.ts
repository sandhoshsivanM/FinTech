// What a wallet card looks like: its bank, design and colour, each either the
// owner's choice or worked out for them. Mirrors
// packages/khazana_domain/lib/services/card_look.dart; both suites run
// test/fixtures/card_look_cases.json.
//
// A display preference kept on the device (localStorage, SharedPreferences),
// never vault data: it is cosmetic, so it needs no migration, no sync and no
// encryption, and losing it only brings back the automatic look.
import { BANK_BRANDS, bankForAccountName, type BankBrand, type BankId } from './bankBrand';
import {
  CARD_ARTS, CARD_TINTS, cardTint, defaultCardArt,
  type CardArtId, type CardTint, type CardTintId, type WalletKind,
} from './cardArt';

/** The owner's choices for one card. A missing field means "work it out". */
export interface CardLook {
  /** A bank, or 'none' for no bank mark at all. */
  bank?: BankId | 'none';
  art?: CardArtId;
  tint?: CardTintId;
}

export interface ResolvedCardLook {
  bank: BankBrand | null;
  art: CardArtId;
  tint: CardTint;
}

/** Names for the design picker, in CARD_ARTS order. */
export const CARD_ART_LABELS: Record<CardArtId, string> = {
  guilloche: 'Guilloché',
  topo: 'Contour',
  aurora: 'Aurora',
  metal: 'Brushed metal',
  facets: 'Facets',
  kolam: 'Kolam',
  monogram: 'Monogram',
  note: 'Banknote',
};

/** Names for the colour picker. */
export const CARD_TINT_LABELS: Record<CardTintId, string> = {
  emerald: 'Emerald',
  sapphire: 'Sapphire',
  plum: 'Plum',
  garnet: 'Garnet',
  bronze: 'Bronze',
  teal: 'Teal',
  graphite: 'Graphite',
};

const BRAND_BY_ID = new Map(BANK_BRANDS.map((b) => [b.id, b]));

/**
 * The card as it is drawn. Without a choice: the bank read from the account
 * name (cash is nobody's bank), the kind's default design, and the bank's own
 * colour when there is a bank.
 */
export function resolveCardLook(kind: WalletKind, accountName: string, look?: CardLook): ResolvedCardLook {
  const bank = look?.bank === 'none'
    ? null
    : look?.bank !== undefined
      ? BRAND_BY_ID.get(look.bank) ?? null
      : kind === 'cash' ? null : bankForAccountName(accountName);
  return {
    bank,
    art: look?.art ?? defaultCardArt(kind),
    tint: look?.tint ? CARD_TINTS[look.tint] : cardTint(kind, bank),
  };
}

/** More than anyone has accounts; a bigger store is not one we wrote. */
const MAX_LOOKS = 500;
const ID_RE = /^[A-Za-z0-9_-]{1,64}$/;
// Keys that would reach Object.prototype through a plain object.
const RESERVED = new Set(['__proto__', 'constructor', 'prototype']);

/**
 * Reads the stored looks, keeping only values this version knows. The store
 * is plain localStorage that any script on the origin, an older or newer app
 * version, or a hand edit could have written, so nothing is trusted.
 */
export function parseCardLooks(raw: string | null): Record<string, CardLook> {
  if (!raw || raw.length > 100_000) return {};
  let data: unknown;
  try { data = JSON.parse(raw); } catch { return {}; }
  if (!data || typeof data !== 'object' || Array.isArray(data)) return {};
  const out: Record<string, CardLook> = {};
  let n = 0;
  for (const [id, v] of Object.entries(data as Record<string, unknown>)) {
    if (n >= MAX_LOOKS) break;
    if (!ID_RE.test(id) || RESERVED.has(id) || !v || typeof v !== 'object' || Array.isArray(v)) continue;
    const o = v as Record<string, unknown>;
    const look: CardLook = {};
    if (o.bank === 'none' || (typeof o.bank === 'string' && BRAND_BY_ID.has(o.bank as BankId))) look.bank = o.bank as CardLook['bank'];
    if (typeof o.art === 'string' && (CARD_ARTS as string[]).includes(o.art)) look.art = o.art as CardArtId;
    if (typeof o.tint === 'string' && Object.prototype.hasOwnProperty.call(CARD_TINTS, o.tint)) look.tint = o.tint as CardTintId;
    if (Object.keys(look).length === 0) continue;
    out[id] = look;
    n++;
  }
  return out;
}

/** Sets one card's look; an empty look removes it, back to automatic. */
export function withCardLook(looks: Record<string, CardLook>, accountId: string, look: CardLook): Record<string, CardLook> {
  const next = { ...looks };
  const clean: CardLook = {};
  if (look.bank !== undefined) clean.bank = look.bank;
  if (look.art !== undefined) clean.art = look.art;
  if (look.tint !== undefined) clean.tint = look.tint;
  if (Object.keys(clean).length === 0) delete next[accountId];
  else next[accountId] = clean;
  return next;
}
