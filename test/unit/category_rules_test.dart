import 'dart:convert';
import 'dart:io';

import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khazana_domain/entities/category_rule.dart';
import 'package:khazana_domain/entities/transaction.dart';
import 'package:khazana_domain/services/category_rules.dart';

/// Twin of `webapp/src/domain/categoryRules.test.ts`. Both run the cases in
/// `test/fixtures/category_rule_cases.json`.
void main() {
  final fixture =
      jsonDecode(
            File('test/fixtures/category_rule_cases.json').readAsStringSync(),
          )
          as Map<String, dynamic>;

  test('the two copies of the fixture are byte-identical', () {
    // If this fails, copy test/fixtures/category_rule_cases.json over
    // webapp/src/domain/__fixtures__/category_rule_cases.json.
    expect(
      File(
        'webapp/src/domain/__fixtures__/category_rule_cases.json',
      ).readAsBytesSync(),
      File('test/fixtures/category_rule_cases.json').readAsBytesSync(),
    );
  });

  // The web's 'investment' has no Dart TxnType; it is passed as null.
  TxnType? typeOf(String t) => switch (t) {
    'income' => TxnType.income,
    'expense' => TxnType.expense,
    _ => null,
  };
  CategoryRule ruleOf(Map<String, dynamic> m) => CategoryRule(
    id: m['id'],
    vaultId: m['vaultId'],
    pattern: m['pattern'],
    categoryId: m['categoryId'],
    appliesTo: m['appliesTo'] == null ? null : typeOf(m['appliesTo']),
    createdAt: m['createdAt'],
  );
  List<CategoryRule> rulesOf(Object? l) => [
    for (final m in (l as List).cast<Map<String, dynamic>>()) ruleOf(m),
  ];
  final rules = rulesOf(fixture['rules']);

  group('matchRule', () {
    for (final c in (fixture['match'] as List).cast<Map<String, dynamic>>()) {
      test(c['name'], () {
        final r = matchRule(
          rules,
          merchant: c['merchant'],
          note: c['note'],
          type: typeOf(c['type']),
        );
        expect(r?.id, c['expect']);
      });
    }
    test('same length and age: the lower id wins, whatever the order', () {
      final t = fixture['tie'] as Map<String, dynamic>;
      final rs = rulesOf(t['rules']);
      for (final list in [rs, rs.reversed.toList()]) {
        expect(
          matchRule(list, merchant: t['merchant'], type: TxnType.expense)?.id,
          t['expect'],
        );
      }
    });
    test('a hostile, very long text returns quickly', () {
      final sw = Stopwatch()..start();
      matchRule(rules, merchant: 'swiggy ' * 50000, type: TxnType.expense);
      expect(sw.elapsedMilliseconds, lessThan(200));
    });
  });

  test('normalizeRuleText', () {
    for (final c
        in (fixture['normalize'] as List).cast<Map<String, dynamic>>()) {
      expect(normalizeRuleText(c['in']), c['out']);
    }
  });

  test('cleanPattern', () {
    for (final c in (fixture['clean'] as List).cast<Map<String, dynamic>>()) {
      expect(cleanPattern(c['in']), c['out']);
    }
  });

  test('retroMatches re-files only what this rule now decides', () {
    final r = fixture['retro'] as Map<String, dynamic>;
    final rs = rulesOf(r['rules']);
    final txns = [
      for (final t in (r['txns'] as List).cast<Map<String, dynamic>>())
        Txn(
          id: t['id'],
          vaultId: 'v',
          amount: Decimal.one,
          type: typeOf(t['type'])!,
          categoryId: t['categoryId'],
          merchant: t['merchant'],
          note: t['note'],
          date: DateTime(2026),
          createdAt: DateTime(2026),
        ),
    ];
    final got = retroMatches(rs, rs.firstWhere((x) => x.id == r['rule']), txns);
    expect(got.map((t) => t.id).toList(), r['expect']);
  });
}
