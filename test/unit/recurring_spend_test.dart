import 'dart:convert';
import 'dart:io';

import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khazana_domain/entities/recurring_rule.dart';
import 'package:khazana_domain/entities/transaction.dart';
import 'package:khazana_domain/services/recurring_spend.dart';

/// The twin of `webapp/src/domain/recurringSpend.test.ts`.
void main() {
  test('the two copies of the fixture are byte-identical', () {
    // If this fails, copy test/fixtures/recurring_spend_cases.json over
    // webapp/src/domain/__fixtures__/recurring_spend_cases.json.
    expect(
      File(
        'webapp/src/domain/__fixtures__/recurring_spend_cases.json',
      ).readAsBytesSync(),
      File('test/fixtures/recurring_spend_cases.json').readAsBytesSync(),
    );
  });

  DateTime noon(String iso) {
    final p = iso.split('-').map(int.parse).toList();
    return DateTime(p[0], p[1], p[2], 12);
  }

  String iso(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  Txn txn(
    String id,
    String date,
    String amount,
    String merchant, {
    String categoryId = 'c',
    String? accountId,
    TxnType type = TxnType.expense,
  }) => Txn(
    id: id,
    vaultId: 'v',
    amount: Decimal.parse(amount),
    type: type,
    categoryId: categoryId,
    date: noon(date),
    merchant: merchant,
    createdAt: noon(date),
    accountId: accountId,
  );

  final fixture =
      jsonDecode(
            File('test/fixtures/recurring_spend_cases.json').readAsStringSync(),
          )
          as Map<String, dynamic>;

  group('detectRecurringSpend (shared cases)', () {
    for (final c in (fixture['cases'] as List).cast<Map<String, dynamic>>()) {
      test(c['name'] as String, () {
        final txns = [
          for (final t in (c['txns'] as List).cast<Map<String, dynamic>>())
            txn(
              t['id'] as String,
              t['date'] as String,
              t['amount'] as String,
              t['merchant'] as String,
              categoryId: t['categoryId'] as String,
              accountId: t['accountId'] as String?,
            ),
        ];
        var i = 0;
        final rules = [
          for (final r in (c['rules'] as List).cast<Map<String, dynamic>>())
            RecurringRule(
              id: 'r${i++}',
              vaultId: 'v',
              amount: Decimal.one,
              type: r['type'] == 'income' ? TxnType.income : TxnType.expense,
              categoryId: 'c',
              merchant: r['merchant'] as String,
              frequency: Frequency.monthly,
              nextRun: DateTime(2026),
            ),
        ];
        final found = [
          for (final s in detectRecurringSpend(
            txns,
            rules,
            noon(c['now'] as String),
          ))
            {
              'payerKey': s.payerKey,
              'merchant': s.merchant,
              'frequency': s.frequency.key,
              'typicalAmount': s.typicalAmount.toString(),
              'yearlyCost': s.yearlyCost.toString(),
              'categoryId': s.categoryId,
              'accountId': s.accountId,
              'lastDate': iso(s.lastDate),
              'nextDate': iso(s.nextDate),
              'txnIds': s.txnIds.toList()..sort(),
            },
        ];
        expect(found, c['expect']);
      });
    }
  });

  test('income is never offered as a repeating expense', () {
    final txns = [
      for (final (i, d) in ['2026-10-01', '2026-11-01', '2026-12-01'].indexed)
        txn('s$i', d, '85000', 'Acme salary', type: TxnType.income),
    ];
    expect(detectRecurringSpend(txns, const [], noon('2026-12-24')), isEmpty);
  });

  test('a find becomes a recurring expense due on the next expected date', () {
    final txns = [
      for (final (i, d) in ['2026-10-12', '2026-11-12', '2026-12-12'].indexed)
        txn('n$i', d, '649', 'Netflix', categoryId: 'c-subs', accountId: 'a1'),
    ];
    final s = detectRecurringSpend(txns, const [], noon('2026-12-24')).single;
    final r = ruleFromSpend(s, id: 'x', vaultId: 'v');
    expect(r.amount, Decimal.parse('649'));
    expect(r.type, TxnType.expense);
    expect(r.categoryId, 'c-subs');
    expect(r.merchant, 'Netflix');
    expect(r.accountId, 'a1');
    expect(r.frequency, Frequency.monthly);
    expect(r.nextRun, noon('2027-01-12'));
  });
}
