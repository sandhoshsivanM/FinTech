import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:khazana_domain/services/split.dart';

/// Twin of `webapp/src/domain/split.test.ts`. Both run the cases in
/// `test/fixtures/split_cases.json`.
void main() {
  final fixture =
      jsonDecode(File('test/fixtures/split_cases.json').readAsStringSync())
          as Map<String, dynamic>;

  List<SplitPart> parts(List raw) => [
    for (final p in raw.cast<Map>())
      SplitPart(p['member'] as String, p['value'] as String),
  ];

  SplitRule rule(Map r) => switch (r['kind']) {
    'equal' => EqualSplit((r['among'] as List).cast<String>()),
    'exact' => ExactSplit(parts(r['shares'] as List)),
    'percent' => PercentSplit(parts(r['shares'] as List)),
    _ => throw ArgumentError(r['kind']),
  };

  test('the two copies of the fixture are byte-identical', () {
    // If this fails, copy test/fixtures/split_cases.json over
    // webapp/src/domain/__fixtures__/split_cases.json.
    expect(
      File('webapp/src/domain/__fixtures__/split_cases.json').readAsBytesSync(),
      File('test/fixtures/split_cases.json').readAsBytesSync(),
    );
  });

  for (final c in (fixture['cases'] as List).cast<Map<String, dynamic>>()) {
    test(c['name'], () {
      final members = (c['members'] as List).cast<String>();
      final expenses = [
        for (final e in (c['expenses'] as List).cast<Map>())
          SplitExpense(
            id: e['id'] as String,
            paidBy: e['paidBy'] as String,
            amount: e['amount'] as String,
            rule: rule(e['rule'] as Map),
          ),
      ];
      final settlements = [
        for (final s in (c['settlements'] as List).cast<Map>())
          SplitSettlement(
            id: s['id'] as String,
            from: s['from'] as String,
            to: s['to'] as String,
            amount: s['amount'] as String,
          ),
      ];
      final want = c['expect'] as Map<String, dynamic>;
      final shares = want['shares'] as Map;
      for (final e in expenses) {
        final w = shares[e.id] as Map?;
        expect(
          splitShares(e, members),
          w?.cast<String, String>(),
          reason: e.id,
        );
      }
      final b = groupBalances(members, expenses, settlements);
      expect(b.balances, [
        for (final x in (want['balances'] as List).cast<Map>())
          MemberBalance(x['member'] as String, x['balance'] as String),
      ]);
      expect(b.invalid, (want['invalid'] as List).cast<String>());
      expect(settleUp(b.balances), [
        for (final t in (want['transfers'] as List).cast<Map>())
          Transfer(
            t['from'] as String,
            t['to'] as String,
            t['amount'] as String,
          ),
      ]);
      final totals = want['shareTotals'] as Map;
      for (final m in members) {
        expect(shareTotal(m, members, expenses), totals[m], reason: m);
      }
    });
  }
}
