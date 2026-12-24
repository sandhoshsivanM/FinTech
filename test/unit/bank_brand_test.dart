import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:khazana_domain/services/bank_brand.dart';
import 'package:khazana_domain/services/notification_parser.dart';

/// Twin of `webapp/src/domain/bankBrand.test.ts`. Both run the cases in
/// `test/fixtures/bank_brand_cases.json`.
void main() {
  final fixture =
      jsonDecode(File('test/fixtures/bank_brand_cases.json').readAsStringSync())
          as Map<String, dynamic>;

  test('the two copies of the fixture are byte-identical', () {
    // If this fails, copy test/fixtures/bank_brand_cases.json over
    // webapp/src/domain/__fixtures__/bank_brand_cases.json.
    expect(
      File(
        'webapp/src/domain/__fixtures__/bank_brand_cases.json',
      ).readAsBytesSync(),
      File('test/fixtures/bank_brand_cases.json').readAsBytesSync(),
    );
  });

  group('bankForAccountName', () {
    for (final c in (fixture['cases'] as List).cast<Map<String, dynamic>>()) {
      test(c['name'], () {
        expect(bankForAccountName(c['account'] as String)?.id, c['expect']);
      });
    }
  });

  test('uses the same bank ids as the SMS parser', () {
    final ids = defaultBankProfiles.map((p) => p.id).toSet();
    expect(ids.containsAll(kBankBrands.keys), isTrue);
  });

  test('every bank marked with a logo has its asset file', () {
    // pubspec.yaml lists assets/banks/, so a file here is in the app bundle.
    for (final b in kBankBrands.values.where((b) => b.hasLogo)) {
      expect(File(b.logoAsset).existsSync(), isTrue, reason: b.logoAsset);
      expect(
        File(b.cardLogoAsset).existsSync(),
        isTrue,
        reason: b.cardLogoAsset,
      );
    }
  });

  group('cardLogoSize', () {
    // Same expectations as the TS twin, so both apps size a logo alike.
    const cases = {
      'hdfc': (104, 17),
      'boi': (55, 26),
      'indusind': (120, 13),
      'sbi': (73, 25),
      'axis': (84, 21),
    };
    cases.forEach((id, s) {
      test('$id is ${s.$1}x${s.$2}', () {
        expect(cardLogoSize(id), (width: s.$1, height: s.$2));
      });
    });

    test('banks without a logo get none', () {
      expect(cardLogoSize('kotak'), isNull);
    });

    test('every ratio matches its PNG', () {
      for (final b in kBankBrands.values.where((b) => b.hasLogo)) {
        // PNG header: width and height are big-endian at bytes 16 and 20.
        final d = ByteData.sublistView(File(b.cardLogoAsset).readAsBytesSync());
        final r = d.getUint32(16) / d.getUint32(20);
        expect(kLogoRatio[b.id], closeTo(r, 0.006), reason: b.id);
      }
    });
  });
}
