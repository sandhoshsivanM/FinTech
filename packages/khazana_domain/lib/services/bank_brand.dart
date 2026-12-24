/// Which bank an account belongs to, read from the account's own name, so a
/// wallet card can show that bank's logo. Mirrors
/// `packages/domain-ts/src/bankBrand.ts`; both suites run
/// `test/fixtures/bank_brand_cases.json`.
///
/// Offline by design. The logos ship inside the app (`assets/banks/`); nothing
/// is fetched at run time. A logo API would fail when its server is down, and
/// every request would tell a third party which banks this person uses.
///
/// Matching is on whole words of the name, never substrings: "sbi" must not
/// hit inside another word, and "Bob" or "Yes" alone are ordinary words.
/// Longer phrases come first, so "State Bank of India" and "Union Bank of
/// India" are found before the shorter "Bank of India".
library;

import 'dart:math' as math;

class BankBrand {
  const BankBrand({
    required this.id,
    required this.short,
    required this.color,
    required this.hasLogo,
  });

  /// The same ids as `defaultBankProfiles` in notification_parser.dart.
  final String id;

  /// Short label for the fallback mark, e.g. "Kotak".
  final String short;

  /// Brand colour as 0xAARRGGBB, used only by the fallback mark.
  final int color;

  /// A bundled logo exists at `assets/banks/<id>.png`.
  final bool hasLogo;

  /// Asset path of the bundled full-colour logo.
  String get logoAsset => 'assets/banks/$id.png';

  /// The copy printed on a wallet card: still in colour, with the white
  /// background around it see-through and dark parts lightened so they read
  /// on the card's colour.
  String get cardLogoAsset => 'assets/banks/$id-card.png';
}

const Map<String, BankBrand> kBankBrands = {
  'hdfc': BankBrand(
    id: 'hdfc',
    short: 'HDFC',
    color: 0xFF004C8F,
    hasLogo: true,
  ),
  'icici': BankBrand(
    id: 'icici',
    short: 'ICICI',
    color: 0xFFF37E20,
    hasLogo: true,
  ),
  'sbi': BankBrand(id: 'sbi', short: 'SBI', color: 0xFF22409A, hasLogo: true),
  'axis': BankBrand(
    id: 'axis',
    short: 'Axis',
    color: 0xFF97144D,
    hasLogo: true,
  ),
  // No freely licensed logo file was found for these three, so they keep the
  // drawn fallback mark: the brand colour, an initial and the short name.
  'kotak': BankBrand(
    id: 'kotak',
    short: 'Kotak',
    color: 0xFFED1C24,
    hasLogo: false,
  ),
  'idbi': BankBrand(
    id: 'idbi',
    short: 'IDBI',
    color: 0xFF00836C,
    hasLogo: false,
  ),
  'au': BankBrand(id: 'au', short: 'AU', color: 0xFF6D2077, hasLogo: false),
  'canara': BankBrand(
    id: 'canara',
    short: 'Canara',
    color: 0xFF0091D5,
    hasLogo: true,
  ),
  'pnb': BankBrand(id: 'pnb', short: 'PNB', color: 0xFFA20A3A, hasLogo: true),
  'bob': BankBrand(id: 'bob', short: 'BoB', color: 0xFFF15A22, hasLogo: true),
  'union': BankBrand(
    id: 'union',
    short: 'Union',
    color: 0xFFE31E24,
    hasLogo: true,
  ),
  'indusind': BankBrand(
    id: 'indusind',
    short: 'IndusInd',
    color: 0xFF8B1D41,
    hasLogo: true,
  ),
  'yes': BankBrand(id: 'yes', short: 'YES', color: 0xFF00518F, hasLogo: true),
  'idfc': BankBrand(
    id: 'idfc',
    short: 'IDFC',
    color: 0xFF9C1D26,
    hasLogo: true,
  ),
  'federal': BankBrand(
    id: 'federal',
    short: 'Federal',
    color: 0xFF1B3F93,
    hasLogo: true,
  ),
  'boi': BankBrand(id: 'boi', short: 'BOI', color: 0xFFF7941D, hasLogo: true),
  'paytm': BankBrand(
    id: 'paytm',
    short: 'Paytm',
    color: 0xFF00BAF2,
    hasLogo: true,
  ),
};

/// Phrases, in match order: the first one found wins.
const List<(String, String)> _phrases = [
  ('state bank of india', 'sbi'),
  ('union bank of india', 'union'),
  ('union bank', 'union'),
  ('punjab national bank', 'pnb'),
  ('punjab national', 'pnb'),
  ('bank of baroda', 'bob'),
  ('baroda', 'bob'),
  ('bank of india', 'boi'),
  ('au small finance', 'au'),
  ('au bank', 'au'),
  ('au sfb', 'au'),
  ('paytm payments bank', 'paytm'),
  ('paytm bank', 'paytm'),
  ('yes bank', 'yes'),
  ('indus ind', 'indusind'),
  ('idfc first', 'idfc'),
  ('federal bank', 'federal'),
  ('kotak mahindra', 'kotak'),
  ('hdfc', 'hdfc'),
  ('icici', 'icici'),
  ('sbi', 'sbi'),
  ('axis', 'axis'),
  ('kotak', 'kotak'),
  ('canara', 'canara'),
  ('pnb', 'pnb'),
  ('indusind', 'indusind'),
  ('idfc', 'idfc'),
  ('federal', 'federal'),
  ('idbi', 'idbi'),
  ('boi', 'boi'),
];

final _nonWord = RegExp('[^a-z0-9]+');

/// The bank in an account's name, or null when none is recognised.
BankBrand? bankForAccountName(String name) {
  // Account names are short; the cap keeps a pasted paragraph cheap.
  final capped = name.length > 120 ? name.substring(0, 120) : name;
  final w = ' ${capped.toLowerCase().replaceAll(_nonWord, ' ').trim()} ';
  for (final (phrase, id) in _phrases) {
    if (w.contains(' $phrase ')) return kBankBrands[id];
  }
  return null;
}

/// Width ÷ height of each bundled card logo. The asset test checks these
/// against the PNG files, so a replaced logo cannot drift from them.
const Map<String, double> kLogoRatio = {
  'axis': 3.95,
  'bob': 2.99,
  'boi': 2.11,
  'canara': 5.28,
  'federal': 6.04,
  'hdfc': 5.99,
  'icici': 5.05,
  'idfc': 2.82,
  'indusind': 9.54,
  'paytm': 5.79,
  'pnb': 2.53,
  'sbi': 2.93,
  'union': 4.76,
  'yes': 2.78,
};

/// Ink area each card logo gets, in px² (about 90 × 20).
const double _logoArea = 1800;
const double _logoMinH = 14;
const double _logoMaxH = 26;
const double _logoMaxW = 120;

/// Size of a logo on a wallet card, as (width, height). Sized by area, not
/// height: at one fixed height a square mark (BOI) looks tiny and a long
/// wordmark (IndusInd) fills the card. Null when the bank has no bundled
/// logo. Mirrors `cardLogoSize` in bankBrand.ts.
({int width, int height})? cardLogoSize(String id) {
  final r = kLogoRatio[id];
  if (r == null) return null;
  var h = math.sqrt(_logoArea / r).clamp(_logoMinH, _logoMaxH).toDouble();
  var w = h * r;
  if (w > _logoMaxW) {
    w = _logoMaxW;
    h = w / r;
  }
  return (width: w.round(), height: h.round());
}
