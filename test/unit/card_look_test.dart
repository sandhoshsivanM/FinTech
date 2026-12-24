import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:khazana_domain/services/card_art.dart';
import 'package:khazana_domain/services/card_look.dart';

/// Twin of `webapp/src/domain/cardLook.test.ts`. Both run the cases in
/// `test/fixtures/card_look_cases.json`.
void main() {
  final fixture =
      jsonDecode(File('test/fixtures/card_look_cases.json').readAsStringSync())
          as Map<String, dynamic>;

  test('the two copies of the fixture are byte-identical', () {
    // If this fails, copy test/fixtures/card_look_cases.json over
    // webapp/src/domain/__fixtures__/card_look_cases.json.
    expect(
      File(
        'webapp/src/domain/__fixtures__/card_look_cases.json',
      ).readAsBytesSync(),
      File('test/fixtures/card_look_cases.json').readAsBytesSync(),
    );
  });

  String hex(int c) =>
      '#${(c & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
  const kinds = {
    'bank': WalletCardKind.bank,
    'cash': WalletCardKind.cash,
    'credit_card': WalletCardKind.creditCard,
  };
  CardLook lookOf(Map<String, dynamic> m) =>
      parseCardLooks(jsonEncode({'x': m}))['x'] ?? const CardLook();

  group('resolveCardLook', () {
    for (final c in (fixture['resolve'] as List).cast<Map<String, dynamic>>()) {
      test(c['name'], () {
        final r = resolveCardLook(
          kinds[c['kind']]!,
          c['account'] as String,
          lookOf(c['look'] as Map<String, dynamic>),
        );
        expect({
          'bank': r.bank?.id,
          'art': r.art.name,
          'tintA': hex(r.tint.a),
        }, c['expect']);
      });
    }
  });

  group('parseCardLooks', () {
    for (final c in (fixture['parse'] as List).cast<Map<String, dynamic>>()) {
      test(c['name'], () {
        final looks = parseCardLooks(c['raw'] as String?);
        expect({
          for (final e in looks.entries) e.key: e.value.toJson(),
        }, c['expect']);
      });
    }

    test('round-trips through the stored form', () {
      final looks = {
        'a': const CardLook(bank: 'hdfc', art: CardArtId.metal, tint: 'teal'),
      };
      expect(parseCardLooks(encodeCardLooks(looks)), looks);
    });
  });

  group('withCardLook', () {
    test('sets one card and leaves the others', () {
      final next = withCardLook(
        {'a': const CardLook(art: CardArtId.metal)},
        'b',
        const CardLook(tint: 'teal'),
      );
      expect(next, {
        'a': const CardLook(art: CardArtId.metal),
        'b': const CardLook(tint: 'teal'),
      });
    });

    test('an empty look goes back to automatic', () {
      expect(
        withCardLook(
          {'a': const CardLook(art: CardArtId.metal)},
          'a',
          const CardLook(),
        ),
        isEmpty,
      );
    });
  });
}
