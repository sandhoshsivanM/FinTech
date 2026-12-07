// Debt due dates, the double-count guard, reminders and the cost of a new
// loan, held to the same shared fixture as
// webapp/src/domain/liabilityDues.test.ts.
import 'dart:convert';
import 'dart:io';

import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khazana_domain/entities/liability.dart';
import 'package:khazana_domain/entities/recurring_rule.dart';
import 'package:khazana_domain/entities/transaction.dart';
import 'package:khazana_domain/services/liability_dues.dart';
import 'package:khazana_domain/services/notification_scheduler.dart';

import '../support/liability_fixture.dart';

const _fixturePath = 'test/fixtures/liability_dues_cases.json';
const _webFixturePath = 'webapp/src/domain/__fixtures__/liability_dues_cases.json';

Liability _l(String id,
        {LiabilityKind kind = LiabilityKind.loan,
        String principal = '0',
        String apr = '0',
        String name = 'Loan',
        String? lender,
        String? emi,
        int? dueDay,
        int? left,
        int? term}) =>
    Liability(
      id: id,
      vaultId: 'v',
      name: name,
      kind: kind,
      principal: Decimal.parse(principal),
      aprPct: Decimal.parse(apr),
      lender: lender,
      emiAmount: emi == null ? null : Decimal.parse(emi),
      dueDay: dueDay,
      instalmentsLeft: left,
      termMonths: term,
    );

void main() {
  final fixture =
      jsonDecode(File(_fixturePath).readAsStringSync()) as Map<String, dynamic>;
  final n = fixture['now'] as Map<String, dynamic>;
  final now = DateTime(
      n['year'] as int, n['month'] as int, n['day'] as int, n['hour'] as int);
  final window = Duration(days: fixture['windowDays'] as int);

  group('LiabilityDues.dues — shared fixture', () {
    test('the two copies of the fixture are byte-identical', () {
      expect(File(_webFixturePath).readAsBytesSync(),
          File(_fixturePath).readAsBytesSync());
    });

    for (final c in (fixture['cases'] as List).cast<Map<String, dynamic>>()) {
      test(c['name'] as String, () {
        final ls = [
          for (final l in c['liabilities'] as List)
            liabilityFromFixture((l as Map).cast<String, dynamic>()),
        ];
        final got = [
          for (final d in LiabilityDues.dues(ls, now, now.add(window)))
            {'id': d.liabilityId, 'amount': d.amount.toString(), 'dueAt': d.dueAt},
        ];
        final want = [
          for (final e in (c['expect'] as List).cast<Map<String, dynamic>>())
            {
              'id': e['id'],
              'amount': e['amount'],
              'dueAt': DateTime(now.year, now.month + (e['monthOffset'] as int),
                  e['day'] as int, 12),
            },
        ];
        expect(got, want);
      });
    }
  });

  test('a stated EMI wins; no end means no guessed payment', () {
    expect(
        LiabilityDues.monthlyPayment(_l('a',
                kind: LiabilityKind.bnpl, principal: '3499', emi: '1167', left: 9))
            .toString(),
        '1167');
    expect(
        LiabilityDues.monthlyPayment(_l('b', principal: '5000', apr: '18'))
            .toString(),
        '0');
  });

  test('a recurring rule for the same loan covers it; a bare EMI does not', () {
    RecurringRule rule(String? m, [TxnType t = TxnType.expense]) =>
        RecurringRule(
          id: 'r',
          vaultId: 'v',
          amount: Decimal.fromInt(1000),
          type: t,
          categoryId: 'c',
          frequency: Frequency.monthly,
          nextRun: now,
          merchant: m,
        );
    expect(
        LiabilityDues.coveredByRecurring(
            _l('x', name: 'Phone', lender: 'Snapmint'), [rule('SNAPMINT')]),
        isTrue);
    expect(
        LiabilityDues.coveredByRecurring(_l('y', name: 'Bike loan', lender: 'Bajaj'),
            [rule('EM'), rule('Bajaj', TxnType.income), rule('Netflix'), rule(null)]),
        isFalse);
  });

  test('one bills reminder per debt, for its next payment', () {
    final events = LiabilityDues.dueEvents([
      _l('c', kind: LiabilityKind.creditCard, name: 'Axis card', principal: '8000', dueDay: 25),
      _l('s', kind: LiabilityKind.bnpl, name: 'Snapmint', principal: '2333', emi: '1167', dueDay: 5, left: 2),
    ], now, '/app/liabilities');
    expect([for (final e in events) [e.id, e.category, e.label, e.amountText]], [
      ['c', NotifyCategory.bills, 'Pay Axis card in full', '8000.00'],
      ['s', NotifyCategory.bills, 'Snapmint EMI', '1167.00'],
    ]);
  });

  test('new loan impact matches the web', () {
    final r = LiabilityDues.newLoanImpact(
      [_l('a', kind: LiabilityKind.bnpl, principal: '1970', emi: '985', left: 2)],
      _l('new', kind: LiabilityKind.bnpl, principal: '3499', left: 3),
    );
    expect(r.monthly.toString(), '1166.33');
    expect(r.extraCost.toString(), '0');
    expect([r.emisBefore.toString(), r.emisAfter.toString()], ['985', '2151.33']);

    final i = LiabilityDues.newLoanImpact(
      [_l('c', kind: LiabilityKind.creditCard, principal: '9000')],
      _l('new', principal: '100000', apr: '12', term: 12),
    );
    expect(i.monthly.toString(), '8884.88');
    expect(i.extraCost.toString(), '6618.56');
    expect(i.emisBefore.toString(), '0');
  });
}
