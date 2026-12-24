/// Which design and colour a wallet card is drawn with. Mirrors
/// `packages/domain-ts/src/cardArt.ts`; both suites run
/// `test/fixtures/card_art_cases.json`.
///
/// Only the choice lives here; the app draws the designs itself
/// (`lib/features/home/widgets/card_art.dart`).
library;

import 'dart:math' as math;

import 'bank_brand.dart';

enum CardArtId { guilloche, topo, aurora, metal, facets, kolam, monogram, note }

/// The account kinds a wallet card can be.
enum WalletCardKind { bank, cash, creditCard }

/// The design a card gets until its owner picks another.
CardArtId defaultCardArt(WalletCardKind kind) => switch (kind) {
  WalletCardKind.creditCard => CardArtId.metal,
  WalletCardKind.cash => CardArtId.note,
  WalletCardKind.bank => CardArtId.guilloche,
};

/// A card's colours as 0xFFRRGGBB, lightest to deepest. White card text sits
/// on [a]..[c]; [line] draws the pattern and [glow] the soft light.
class CardTint {
  const CardTint({
    required this.a,
    required this.b,
    required this.c,
    required this.line,
    required this.glow,
  });

  final int a, b, c, line, glow;
}

const Map<String, CardTint> kCardTints = {
  'emerald': CardTint(
    a: 0xFF1F5C46,
    b: 0xFF0D3D2B,
    c: 0xFF06241A,
    line: 0xFFEBCB7C,
    glow: 0xFF2E7A5E,
  ),
  'sapphire': CardTint(
    a: 0xFF1E3F8F,
    b: 0xFF142A63,
    c: 0xFF0A1636,
    line: 0xFF9CC0FF,
    glow: 0xFF3D86FF,
  ),
  'plum': CardTint(
    a: 0xFF5A2A55,
    b: 0xFF3A1838,
    c: 0xFF1E0C1D,
    line: 0xFFFD8FBE,
    glow: 0xFFB2508F,
  ),
  'garnet': CardTint(
    a: 0xFF6E1E33,
    b: 0xFF4A1322,
    c: 0xFF260910,
    line: 0xFFEBCB7C,
    glow: 0xFFC23A55,
  ),
  'bronze': CardTint(
    a: 0xFF6B4A1E,
    b: 0xFF43301A,
    c: 0xFF22180C,
    line: 0xFFEBCB7C,
    glow: 0xFFC99A3D,
  ),
  'teal': CardTint(
    a: 0xFF1F5F63,
    b: 0xFF134246,
    c: 0xFF08252A,
    line: 0xFF9AF2C0,
    glow: 0xFF3E9498,
  ),
  'graphite': CardTint(
    a: 0xFF3A3C42,
    b: 0xFF1C1D21,
    c: 0xFF0E0E10,
    line: 0xFFB5B5BB,
    glow: 0xFF3D86FF,
  ),
};

/// Mix two opaque colours: [w] = 0 gives [x], 1 gives [y]. Rounds each
/// channel half away from zero, like JavaScript's Math.round on positives.
int mixColor(int x, int y, double w) {
  int ch(int c, int s) => (c >> s) & 0xFF;
  int m(int s) => (ch(x, s) * (1 - w) + ch(y, s) * w + 0.5).floor();
  return 0xFF000000 | (m(16) << 16) | (m(8) << 8) | m(0);
}

/// The card's colours: the bank's own colour, darkened so white text stays
/// readable, when the name names a bank; else a fixed tint for its kind.
CardTint cardTint(WalletCardKind kind, BankBrand? bank) {
  if (bank != null && kind != WalletCardKind.cash) {
    final k = bank.color;
    return CardTint(
      a: mixColor(k, 0xFF000000, 0.42),
      b: mixColor(k, 0xFF000000, 0.66),
      c: mixColor(k, 0xFF000000, 0.84),
      line: mixColor(k, 0xFFFFFFFF, 0.55),
      glow: k,
    );
  }
  return kCardTints[kind == WalletCardKind.creditCard
      ? 'graphite'
      : 'emerald']!;
}

/// Contrast ratio of white text on an opaque colour (WCAG 2).
double whiteContrast(int color) {
  double lin(int v) {
    final c = v / 255;
    return c <= 0.04045
        ? c / 12.92
        : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
  }

  final l =
      0.2126 * lin((color >> 16) & 0xFF) +
      0.7152 * lin((color >> 8) & 0xFF) +
      0.0722 * lin(color & 0xFF);
  return 1.05 / (l + 0.05);
}
