import 'dart:convert';
import 'dart:io';

import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khazana_domain/services/tax_harvest.dart';

/// Twin of `webapp/src/domain/taxHarvest.test.ts`. Both run the cases in
/// `test/fixtures/tax_harvest_cases.json`.
void main() {
  final fixture =
      jsonDecode(
            File('test/fixtures/tax_harvest_cases.json').readAsStringSync(),
          )
          as Map<String, dynamic>;

  test('the two copies of the fixture are byte-identical', () {
    // If this fails, copy test/fixtures/tax_harvest_cases.json over
    // webapp/src/domain/__fixtures__/tax_harvest_cases.json.
    expect(
      File(
        'webapp/src/domain/__fixtures__/tax_harvest_cases.json',
      ).readAsBytesSync(),
      File('test/fixtures/tax_harvest_cases.json').readAsBytesSync(),
    );
  });

  double? rate(Object? v) => v == null ? null : (v as num).toDouble();
  final rules = {
    for (final e in (fixture['rules'] as Map<String, dynamic>).entries)
      e.key: HarvestRule(
        stcgRate: rate(e.value['stcgRate']),
        ltcgRate: rate(e.value['ltcgRate']),
        ltcgThresholdMonths: e.value['ltcgThresholdMonths'] as int,
        ltcgExemption: Decimal.parse(e.value['ltcgExemption'] as String),
      ),
  };
  String money(Decimal d) => d.toStringAsFixed(2);
  String term(HarvestTerm t) =>
      t == HarvestTerm.shortTerm ? 'short_term' : 'long_term';

  for (final c in (fixture['cases'] as List).cast<Map<String, dynamic>>()) {
    test(c['name'], () {
      final r = harvestHints(
        [
          for (final p in (c['positions'] as List).cast<Map<String, dynamic>>())
            HarvestPosition(
              id: p['id'],
              label: p['label'],
              assetType: p['assetType'],
              bought: p['bought'],
              invested: Decimal.parse(p['invested']),
              current: Decimal.parse(p['current']),
            ),
        ],
        c['asOf'],
        rules,
        horizonDays: c['horizonDays'] as int,
      );
      final got = {
        'losses': [
          for (final l in r.losses)
            {
              'id': l.id,
              'label': l.label,
              'term': term(l.term),
              'loss': money(l.loss),
            },
        ],
        'shortTermLoss': money(r.shortTermLoss),
        'longTermLoss': money(r.longTermLoss),
        'exempt': [
          for (final e in r.exempt)
            {
              'allowance': money(e.allowance),
              'longTermGain': money(e.longTermGain),
              'bookable': money(e.bookable),
              'ids': e.ids,
            },
        ],
        'soon': [
          for (final s in r.soon)
            {
              'id': s.id,
              'label': s.label,
              'days': s.days,
              'gain': money(s.gain),
              'taxNow': s.taxNow == null ? null : money(s.taxNow!),
              'taxLater': s.taxLater == null ? null : money(s.taxLater!),
            },
        ],
      };
      expect(got, c['expect']);
    });
  }
}
