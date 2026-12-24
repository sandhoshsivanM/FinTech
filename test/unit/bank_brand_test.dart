import 'dart:convert';
import 'dart:io';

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
        File(b.whiteLogoAsset).existsSync(),
        isTrue,
        reason: b.whiteLogoAsset,
      );
    }
  });
}
