// The savings guard and need/want/save labels, held to the same shared fixture
// as webapp/src/domain/savingsGuard.test.ts.
import 'dart:convert';
import 'dart:io';

import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khazana_domain/entities/liability.dart';
import 'package:khazana_domain/entities/recurring_rule.dart';
import 'package:khazana_domain/entities/transaction.dart';
import 'package:khazana_domain/services/savings_guard.dart';

import '../support/liability_fixture.dart';

const _fixturePath = 'test/fixtures/savings_drawdown_cases.json';
const _webFixturePath = 'webapp/src/domain/__fixtures__/savings_drawdown_cases.json';

void main() {
  final fixture =
      jsonDecode(File(_fixturePath).readAsStringSync()) as Map<String, dynamic>;
  final n = fixture['now'] as Map<String, dynamic>;
  final now = DateTime(n['year'] as int, n['month'] as int, n['day'] as int, n['hour'] as int);
  DateTime at(int day, [int offset = 0]) => DateTime(now.year, now.month + offset, day, 12);

  SavingsDrawdown run(Map<String, dynamic> input) {
    var i = 0;
    final txns = [
      for (final t in (input['txns'] as List? ?? const []))
        Txn(
          id: 't${i++}',
          vaultId: 'v',
          amount: Decimal.fromInt(t['amount'] as int),
          // Flutter has no investment type: everything not income is outflow.
          type: t['type'] == 'income' ? TxnType.income : TxnType.expense,
          categoryId: 'c',
          date: at(t['day'] as int, t['monthOffset'] as int? ?? 0),
          createdAt: now,
          accountId: t['account'] as String? ?? 'bank',
        ),
    ];
    final rules = [
      for (final r in (input['recurring'] as List? ?? const []))
        RecurringRule(
          id: 'r${i++}',
          vaultId: 'v',
          amount: Decimal.fromInt(r['amount'] as int),
          type: r['type'] == 'income' ? TxnType.income : TxnType.expense,
          categoryId: 'c',
          frequency: Frequency.monthly,
          nextRun: at(r['day'] as int),
          merchant: r['merchant'] as String?,
        ),
    ];
    final List<Liability> liabilities = [
      for (final l in (input['liabilities'] as List? ?? const []))
        liabilityFromFixture((l as Map).cast<String, dynamic>()),
    ];
    return SavingsGuard.drawdown(txns, rules,
        emergencyAccountIds: {'ef'}, liabilities: liabilities, now: now);
  }

  group('SavingsGuard.drawdown — shared fixture', () {
    test('the two copies of the fixture are byte-identical', () {
      expect(File(_webFixturePath).readAsBytesSync(), File(_fixturePath).readAsBytesSync());
    });

    for (final c in (fixture['cases'] as List).cast<Map<String, dynamic>>()) {
      test(c['name'] as String, () {
        final r = run((c['input'] as Map).cast<String, dynamic>());
        expect({
          'status': r.status.key,
          'drawnSoFar': r.drawnSoFar.toString(),
          'projected': r.projected.toString(),
          'fromEmergencyFund': r.fromEmergencyFund.toString(),
        }, c['expect']);
      });
    }
  });

  group('categoryKind', () {
    test('defaults by built-in name', () {
      expect(categoryKind('Rent'), CategoryKind.need);
      expect(categoryKind(' shopping '), CategoryKind.want);
      expect(categoryKind('Investment'), CategoryKind.save);
      expect(categoryKind('Salary'), isNull);
    });
    test('stored value wins; unknown stored values are ignored', () {
      expect(categoryKind('Food', stored: 'need'), CategoryKind.need);
      expect(categoryKind('Food', stored: 'expense'), CategoryKind.want);
    });
  });
}
