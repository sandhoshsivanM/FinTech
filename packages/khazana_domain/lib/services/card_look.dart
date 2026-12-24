/// What a wallet card looks like: its bank, design and colour, each either the
/// owner's choice or worked out for them. Mirrors
/// `packages/domain-ts/src/cardLook.ts`; both suites run
/// `test/fixtures/card_look_cases.json`.
///
/// A display preference kept on the device (SharedPreferences), never vault
/// data: it is cosmetic, so it needs no migration, no sync and no encryption,
/// and losing it only brings back the automatic look.
library;

import 'dart:convert';

import 'bank_brand.dart';
import 'card_art.dart';

/// The owner's choices for one card. A null field means "work it out".
class CardLook {
  const CardLook({this.bank, this.art, this.tint});

  /// A bank id, or 'none' for no bank mark at all.
  final String? bank;
  final CardArtId? art;

  /// A key of [kCardTints].
  final String? tint;

  bool get isEmpty => bank == null && art == null && tint == null;

  Map<String, String> toJson() => {
    'bank': ?bank,
    if (art != null) 'art': art!.name,
    'tint': ?tint,
  };

  @override
  bool operator ==(Object other) =>
      other is CardLook &&
      other.bank == bank &&
      other.art == art &&
      other.tint == tint;

  @override
  int get hashCode => Object.hash(bank, art, tint);
}

class ResolvedCardLook {
  const ResolvedCardLook({
    required this.bank,
    required this.art,
    required this.tint,
  });

  final BankBrand? bank;
  final CardArtId art;
  final CardTint tint;
}

/// Names for the design picker, in [CardArtId] order.
const Map<CardArtId, String> kCardArtLabels = {
  CardArtId.guilloche: 'Guilloché',
  CardArtId.topo: 'Contour',
  CardArtId.aurora: 'Aurora',
  CardArtId.metal: 'Brushed metal',
  CardArtId.facets: 'Facets',
  CardArtId.kolam: 'Kolam',
  CardArtId.monogram: 'Monogram',
  CardArtId.note: 'Banknote',
};

/// Names for the colour picker.
const Map<String, String> kCardTintLabels = {
  'emerald': 'Emerald',
  'sapphire': 'Sapphire',
  'plum': 'Plum',
  'garnet': 'Garnet',
  'bronze': 'Bronze',
  'teal': 'Teal',
  'graphite': 'Graphite',
};

/// The card as it is drawn. Without a choice: the bank read from the account
/// name (cash is nobody's bank), the kind's default design, and the bank's own
/// colour when there is a bank.
ResolvedCardLook resolveCardLook(
  WalletCardKind kind,
  String accountName, [
  CardLook? look,
]) {
  final chosen = look?.bank;
  final BankBrand? bank = chosen == 'none'
      ? null
      : chosen != null
      ? kBankBrands[chosen]
      : kind == WalletCardKind.cash
      ? null
      : bankForAccountName(accountName);
  final tint = look?.tint == null ? null : kCardTints[look!.tint];
  return ResolvedCardLook(
    bank: bank,
    art: look?.art ?? defaultCardArt(kind),
    tint: tint ?? cardTint(kind, bank),
  );
}

/// More than anyone has accounts; a bigger store is not one we wrote.
const _maxLooks = 500;
final _idRe = RegExp(r'^[A-Za-z0-9_-]{1,64}$');
// Kept the same as the TS twin, where these would reach Object.prototype.
const _reserved = {'__proto__', 'constructor', 'prototype'};

/// Reads the stored looks, keeping only values this version knows: an older
/// or newer app version, or a hand edit, could have written the store.
Map<String, CardLook> parseCardLooks(String? raw) {
  if (raw == null || raw.isEmpty || raw.length > 100000) return {};
  Object? data;
  try {
    data = jsonDecode(raw);
  } on FormatException {
    return {};
  }
  if (data is! Map<String, dynamic>) return {};
  final out = <String, CardLook>{};
  for (final e in data.entries) {
    if (out.length >= _maxLooks) break;
    final v = e.value;
    if (!_idRe.hasMatch(e.key) || _reserved.contains(e.key)) continue;
    if (v is! Map<String, dynamic>) continue;
    final b = v['bank'];
    final a = v['art'];
    final t = v['tint'];
    final look = CardLook(
      bank: b == 'none' || (b is String && kBankBrands.containsKey(b))
          ? b as String
          : null,
      art: a is String
          ? CardArtId.values.where((x) => x.name == a).firstOrNull
          : null,
      tint: t is String && kCardTints.containsKey(t) ? t : null,
    );
    if (look.isEmpty) continue;
    out[e.key] = look;
  }
  return out;
}

String encodeCardLooks(Map<String, CardLook> looks) =>
    jsonEncode({for (final e in looks.entries) e.key: e.value.toJson()});

/// Sets one card's look; an empty look removes it, back to automatic.
Map<String, CardLook> withCardLook(
  Map<String, CardLook> looks,
  String accountId,
  CardLook look,
) {
  final next = {...looks};
  if (look.isEmpty) {
    next.remove(accountId);
  } else {
    next[accountId] = look;
  }
  return next;
}
