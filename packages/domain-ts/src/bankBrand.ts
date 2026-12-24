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
 * Served path of a bundled logo (webapp/public/banks/). `white` is the
 * one-colour version printed on a wallet card: every inked part white, the
 * logo's light parts see-through, as banks print on their own cards.
 */
export function bankLogoPath(id: BankId, variant: 'color' | 'white' = 'color'): string {
  return variant === 'white' ? `/banks/${id}-white.png` : `/banks/${id}.png`;
}

/** Every bank with a bundled logo, for the asset-drift test. */
export const BANKS_WITH_LOGOS: BankId[] = (Object.keys(BRANDS) as BankId[]).filter((id) => BRANDS[id].hasLogo);

/** Every known bank, for tests and pickers. */
export const BANK_BRANDS: BankBrand[] = (Object.keys(BRANDS) as BankId[]).map((id) => ({ id, ...BRANDS[id] }));
