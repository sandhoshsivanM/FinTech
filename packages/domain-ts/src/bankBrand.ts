// Which bank an account belongs to, read from the account's own name, so a
// wallet card can show that bank's logo. Mirrors
// packages/khazana_domain/lib/services/bank_brand.dart; both suites run
// test/fixtures/bank_brand_cases.json.
//
// Offline by design. The logos ship inside the app (assets/banks/, copied to
// each web app's public/banks/); nothing is fetched at run time. A logo API
// would fail when its server is down, and every request would tell a third
// party which banks this person uses.
//
// Matching is on whole words of the name, never substrings: "sbi" must not hit
// inside another word, and "Bob" or "Yes" alone are ordinary words. Longer
// phrases are listed first, so "State Bank of India" and "Union Bank of India"
// are found before the shorter "Bank of India".

/** Bank ids are the same ids as `defaultBankProfiles` in notificationParser. */
export type BankId =
  | 'hdfc' | 'icici' | 'sbi' | 'axis' | 'kotak' | 'canara' | 'pnb' | 'bob' | 'union'
  | 'indusind' | 'yes' | 'idfc' | 'federal' | 'idbi' | 'boi' | 'au' | 'paytm';

export interface BankBrand {
  id: BankId;
  /** Short label for the fallback mark, e.g. "Kotak". */
  short: string;
  /** Brand colour, used only by the fallback mark. */
  color: string;
  /** A bundled logo exists at assets/banks/<id>.png. */
  hasLogo: boolean;
}

const BRANDS: Record<BankId, Omit<BankBrand, 'id'>> = {
  hdfc: { short: 'HDFC', color: '#004C8F', hasLogo: true },
  icici: { short: 'ICICI', color: '#F37E20', hasLogo: true },
  sbi: { short: 'SBI', color: '#22409A', hasLogo: true },
  axis: { short: 'Axis', color: '#97144D', hasLogo: true },
  // No freely licensed logo file was found for these three, so they keep the
  // drawn fallback mark: the brand colour, an initial and the short name.
  kotak: { short: 'Kotak', color: '#ED1C24', hasLogo: false },
  idbi: { short: 'IDBI', color: '#00836C', hasLogo: false },
  au: { short: 'AU', color: '#6D2077', hasLogo: false },
  canara: { short: 'Canara', color: '#0091D5', hasLogo: true },
  pnb: { short: 'PNB', color: '#A20A3A', hasLogo: true },
  bob: { short: 'BoB', color: '#F15A22', hasLogo: true },
  union: { short: 'Union', color: '#E31E24', hasLogo: true },
  indusind: { short: 'IndusInd', color: '#8B1D41', hasLogo: true },
  yes: { short: 'YES', color: '#00518F', hasLogo: true },
  idfc: { short: 'IDFC', color: '#9C1D26', hasLogo: true },
  federal: { short: 'Federal', color: '#1B3F93', hasLogo: true },
  boi: { short: 'BOI', color: '#F7941D', hasLogo: true },
  paytm: { short: 'Paytm', color: '#00BAF2', hasLogo: true },
};

/** Phrases, in match order: the first one found wins. */
const PHRASES: [string, BankId][] = [
  ['state bank of india', 'sbi'],
  ['union bank of india', 'union'],
  ['union bank', 'union'],
  ['punjab national bank', 'pnb'],
  ['punjab national', 'pnb'],
  ['bank of baroda', 'bob'],
  ['baroda', 'bob'],
  ['bank of india', 'boi'],
  ['au small finance', 'au'],
  ['au bank', 'au'],
  ['au sfb', 'au'],
  ['paytm payments bank', 'paytm'],
  ['paytm bank', 'paytm'],
  ['yes bank', 'yes'],
  ['indus ind', 'indusind'],
  ['idfc first', 'idfc'],
  ['federal bank', 'federal'],
  ['kotak mahindra', 'kotak'],
  ['hdfc', 'hdfc'],
  ['icici', 'icici'],
  ['sbi', 'sbi'],
  ['axis', 'axis'],
  ['kotak', 'kotak'],
  ['canara', 'canara'],
  ['pnb', 'pnb'],
  ['indusind', 'indusind'],
  ['idfc', 'idfc'],
  ['federal', 'federal'],
  ['idbi', 'idbi'],
  ['boi', 'boi'],
];

/** "HDFC-Savings (Joint)" → " hdfc savings joint ": lower case, words split on anything else. */
function words(name: string): string {
  return ` ${name.toLowerCase().replace(/[^a-z0-9]+/g, ' ').trim()} `;
}

/** The bank in an account's name, or null when none is recognised. */
export function bankForAccountName(name: string): BankBrand | null {
  // Account names are short; the cap keeps a pasted paragraph cheap.
  const w = words(name.slice(0, 120));
  for (const [phrase, id] of PHRASES) {
    if (w.includes(` ${phrase} `)) return { id, ...BRANDS[id] };
  }
  return null;
}

/**
 * Served path of a bundled logo (webapp/public/banks/). `card` is the copy
 * printed on a wallet card: still in colour, with the white background around
 * it see-through and dark parts lightened so they read on the card's colour.
 */
export function bankLogoPath(id: BankId, variant: 'color' | 'card' = 'color'): string {
  return variant === 'card' ? `/banks/${id}-card.png` : `/banks/${id}.png`;
}

/**
 * Width ÷ height of each bundled card logo. The asset test checks these
 * against the PNG files, so a replaced logo cannot drift from them.
 */
export const LOGO_RATIO: Partial<Record<BankId, number>> = {
  axis: 3.95,
  bob: 2.99,
  boi: 2.11,
  canara: 5.28,
  federal: 6.04,
  hdfc: 5.99,
  icici: 5.05,
  idfc: 2.82,
  indusind: 9.54,
  paytm: 5.79,
  pnb: 2.53,
  sbi: 2.93,
  union: 4.76,
  yes: 2.78,
};

/** Ink area each card logo gets, in px² (about 90 × 20). */
const LOGO_AREA = 1800;
const LOGO_MIN_H = 14;
const LOGO_MAX_H = 26;
const LOGO_MAX_W = 120;

/**
 * Size of a logo on a wallet card. Sized by area, not height: at one fixed
 * height a square mark (BOI) looks tiny and a long wordmark (IndusInd) fills
 * the card. Null when the bank has no bundled logo.
 */
export function cardLogoSize(id: BankId): { width: number; height: number } | null {
  const r = LOGO_RATIO[id];
  if (!r) return null;
  let h = Math.min(LOGO_MAX_H, Math.max(LOGO_MIN_H, Math.sqrt(LOGO_AREA / r)));
  let w = h * r;
  if (w > LOGO_MAX_W) {
    w = LOGO_MAX_W;
    h = w / r;
  }
  return { width: Math.round(w), height: Math.round(h) };
}

/** Every bank with a bundled logo, for the asset-drift test. */
export const BANKS_WITH_LOGOS: BankId[] = (Object.keys(BRANDS) as BankId[]).filter((id) => BRANDS[id].hasLogo);

/** Every known bank, for tests and pickers. */
export const BANK_BRANDS: BankBrand[] = (Object.keys(BRANDS) as BankId[]).map((id) => ({ id, ...BRANDS[id] }));
