// Which design and colour a wallet card is drawn with. Mirrors
// packages/khazana_domain/lib/services/card_art.dart; both suites run
// test/fixtures/card_art_cases.json.
//
// Only the choice lives here. Each platform draws the designs itself
// (components/home/CardArt.tsx, lib/features/home/widgets/card_art.dart).
import type { BankBrand } from './bankBrand';

/** Contrast ratio of white text on a #RRGGBB colour (WCAG 2). */
export function whiteContrast(hex: string): number {
  const lin = (v: number) => { const c = v / 255; return c <= 0.04045 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4; };
  const [r, g, b] = [1, 3, 5].map((i) => lin(parseInt(hex.slice(i, i + 2), 16)));
  return 1.05 / (0.2126 * r + 0.7152 * g + 0.0722 * b + 0.05);
}

export type CardArtId =
  | 'guilloche' | 'topo' | 'aurora' | 'metal' | 'facets' | 'kolam' | 'monogram' | 'note';

export const CARD_ARTS: CardArtId[] = ['guilloche', 'topo', 'aurora', 'metal', 'facets', 'kolam', 'monogram', 'note'];

export type WalletKind = 'bank' | 'cash' | 'credit_card';

/** The design a card gets until its owner picks another. */
export function defaultCardArt(kind: WalletKind): CardArtId {
  return kind === 'credit_card' ? 'metal' : kind === 'cash' ? 'note' : 'guilloche';
}

/**
 * A card's colours, from lightest to deepest. White card text sits on
 * `a`..`c`, so each is dark enough for it; `line` draws the pattern and
 * `glow` the soft light.
 */
export interface CardTint {
  a: string;
  b: string;
  c: string;
  line: string;
  glow: string;
}

export type CardTintId = 'emerald' | 'sapphire' | 'plum' | 'garnet' | 'bronze' | 'teal' | 'graphite';

export const CARD_TINTS: Record<CardTintId, CardTint> = {
  emerald: { a: '#1F5C46', b: '#0D3D2B', c: '#06241A', line: '#EBCB7C', glow: '#2E7A5E' },
  sapphire: { a: '#1E3F8F', b: '#142A63', c: '#0A1636', line: '#9CC0FF', glow: '#3D86FF' },
  plum: { a: '#5A2A55', b: '#3A1838', c: '#1E0C1D', line: '#FD8FBE', glow: '#B2508F' },
  garnet: { a: '#6E1E33', b: '#4A1322', c: '#260910', line: '#EBCB7C', glow: '#C23A55' },
  bronze: { a: '#6B4A1E', b: '#43301A', c: '#22180C', line: '#EBCB7C', glow: '#C99A3D' },
  teal: { a: '#1F5F63', b: '#134246', c: '#08252A', line: '#9AF2C0', glow: '#3E9498' },
  graphite: { a: '#3A3C42', b: '#1C1D21', c: '#0E0E10', line: '#B5B5BB', glow: '#3D86FF' },
};

/** Mix two #RRGGBB colours: w = 0 gives `x`, w = 1 gives `y`. */
export function mixHex(x: string, y: string, w: number): string {
  const p = (h: string) => [1, 3, 5].map((i) => parseInt(h.slice(i, i + 2), 16));
  const a = p(x), b = p(y);
  return '#' + a.map((v, i) => Math.round(v * (1 - w) + b[i] * w).toString(16).padStart(2, '0').toUpperCase()).join('');
}

/**
 * The card's colours: the bank's own colour, darkened so white text stays
 * readable (at least 4.5:1 on the lightest shade, asserted by cardArt.test.ts),
 * when the name names a bank; else a fixed tint for its kind.
 */
export function cardTint(kind: WalletKind, bank: BankBrand | null): CardTint {
  if (bank && kind !== 'cash') {
    const k = bank.color;
    return {
      a: mixHex(k, '#000000', 0.42),
      b: mixHex(k, '#000000', 0.66),
      c: mixHex(k, '#000000', 0.84),
      line: mixHex(k, '#FFFFFF', 0.55),
      glow: k.toUpperCase(),
    };
  }
  return CARD_TINTS[kind === 'credit_card' ? 'graphite' : 'emerald'];
}
