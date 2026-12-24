import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:khazana_domain/services/time_weighted_return.dart';

/// Twin of `webapp/src/domain/twr.test.ts`. Both run the cases in
/// `test/fixtures/twr_cases.json`.
void main() {
  final fixture =
      jsonDecode(File('test/fixtures/twr_cases.json').readAsStringSync())
          as Map<String, dynamic>;

  test('the two copies of the fixture are byte-identical', () {
    // If this fails, copy test/fixtures/twr_cases.json over
    // webapp/src/domain/__fixtures__/twr_cases.json.
    expect(
      File('webapp/src/domain/__fixtures__/twr_cases.json').readAsBytesSync(),
      File('test/fixtures/twr_cases.json').readAsBytesSync(),
    );
  });

  double n(Object? v) => (v as num).toDouble();

  void same(TwrResult? got, Object? want) {
    if (want == null) {
      expect(got, isNull);
      return;
    }
    final w = want as Map<String, dynamic>;
    expect(got, isNotNull);
    expect(got!.total, closeTo(n(w['total']), 1e-9));
    if (w['annualised'] == null) {
      expect(got.annualised, isNull);
    } else {
      expect(got.annualised, closeTo(n(w['annualised']), 1e-9));
    }
    expect([got.from, got.to, got.periods], [w['from'], w['to'], w['periods']]);
  }

  group('timeWeightedReturn', () {
    for (final c in (fixture['twr'] as List).cast<Map<String, dynamic>>()) {
      test(c['name'], () {
        final values = [
          for (final v in (c['values'] as List).cast<Map<String, dynamic>>())
            Valuation(v['date'] as int, n(v['value'])),
        ];
        final flows = [
          for (final f in (c['flows'] as List).cast<Map<String, dynamic>>())
            TwrFlow(f['date'] as int, n(f['amount'])),
        ];
        same(timeWeightedReturn(values, flows), c['expect']);
      });
    }
  });

  group('flowsFromInvested + chainedReturn', () {
    for (final c
        in (fixture['invested'] as List).cast<Map<String, dynamic>>()) {
      test(c['name'], () {
        final snaps = [
          for (final s in (c['snaps'] as List).cast<Map<String, dynamic>>())
            InvestedSnapshot(
              s['date'] as int,
              n(s['value']),
              s['invested'] == null ? null : n(s['invested']),
            ),
        ];
        final r = flowsFromInvested(snaps);
        same(chainedReturn(r.values, r.flows), c['expect']);
      });
    }
  });
}
