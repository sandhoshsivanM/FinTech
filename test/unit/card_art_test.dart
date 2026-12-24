import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:khazana_domain/services/bank_brand.dart';
import 'package:khazana_domain/services/card_art.dart';

/// Twin of `webapp/src/domain/cardArt.test.ts`. Both run the cases in
/// `test/fixtures/card_art_cases.json`.
void main() {
  final fixture =
      jsonDecode(File('test/fixtures/card_art_cases.json').readAsStringSync())
          as Map<String, dynamic>;

  test('the two copies of the fixture are byte-identical', () {
    // If this fails, copy test/fixtures/card_art_cases.json over
    // webapp/src/domain/__fixtures__/card_art_cases.json.
    expect(
      File(
        'webapp/src/domain/__fixtures__/card_art_cases.json',
      ).readAsBytesSync(),
      File('test/fixtures/card_art_cases.json').readAsBytesSync(),
    );
  });

  String hex(int c) =>
      '#${(c & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
  const kinds = {
    'bank': WalletCardKind.bank,
    'cash': WalletCardKind.cash,
    'credit_card': WalletCardKind.creditCard,
  };

  group('card design and colour', () {
    for (final c in (fixture['cases'] as List).cast<Map<String, dynamic>>()) {
      test(c['name'], () {
        final kind = kinds[c['kind']]!;
        expect(defaultCardArt(kind).name, c['art']);
        final t = cardTint(
          kind,
          kind == WalletCardKind.cash
              ? null
              : bankForAccountName(c['account'] as String),
        );
        expect({
          'a': hex(t.a),
          'b': hex(t.b),
          'c': hex(t.c),
          'line': hex(t.line),
          'glow': hex(t.glow),
        }, c['tint']);
      });
    }
  });

  test('white card text stays readable on every colour', () {
    for (final b in kBankBrands.values) {
      expect(
        whiteContrast(cardTint(WalletCardKind.bank, b).a),
        greaterThanOrEqualTo(4.5),
        reason: b.id,
      );
    }
    for (final e in kCardTints.entries) {
      expect(
        whiteContrast(e.value.a),
        greaterThanOrEqualTo(4.5),
        reason: e.key,
      );
    }
  });
}
