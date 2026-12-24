import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:khazana_domain/services/ledger_export.dart';

/// Twin of `webapp/src/domain/ledgerExport.test.ts`. Both run the case in
/// `test/fixtures/ledger_export_cases.json`.
void main() {
  final fixture =
      jsonDecode(
            File('test/fixtures/ledger_export_cases.json').readAsStringSync(),
          )
          as Map<String, dynamic>;
  final input = fixture['input'] as Map<String, dynamic>;
  List<Map<String, dynamic>> list(String k) =>
      (input[k] as List).cast<Map<String, dynamic>>();

  String run(LedgerFormat f) => toLedgerText(
    accounts: [
      for (final a in list('accounts'))
        LedgerAccount(
          id: a['id'],
          name: a['name'],
          type: a['type'],
          subtype: a['subtype'],
          openingBalance: a['openingBalance'],
        ),
    ],
    entries: [
      for (final e in list('entries'))
        LedgerEntry(
          id: e['id'],
          date: e['date'],
          payee: e['payee'],
          narration: e['narration'],
        ),
    ],
    postings: [
      for (final p in list('postings'))
        LedgerPosting(
          entryId: p['entryId'],
          accountId: p['accountId'],
          amount: p['amount'],
        ),
    ],
    currency: input['currency'],
    exportedOn: input['exportedOn'],
    format: f,
  );

  test('the two copies of the fixture are byte-identical', () {
    // If this fails, copy test/fixtures/ledger_export_cases.json over
    // webapp/src/domain/__fixtures__/ledger_export_cases.json.
    expect(
      File(
        'webapp/src/domain/__fixtures__/ledger_export_cases.json',
      ).readAsBytesSync(),
      File('test/fixtures/ledger_export_cases.json').readAsBytesSync(),
    );
  });

  test('beancount', () {
    expect(run(LedgerFormat.beancount), fixture['beancount']);
  });

  test('hledger', () {
    expect(run(LedgerFormat.hledger), fixture['hledger']);
  });

  test('an empty vault still makes a valid file', () {
    expect(
      toLedgerText(
        accounts: const [],
        entries: const [],
        postings: const [],
        currency: 'INR',
        exportedOn: '2026-12-24',
        format: LedgerFormat.beancount,
      ),
      '; Exported from Khazana on 2026-12-24. Plain text: not encrypted.\n'
      'option "operating_currency" "INR"\n\n',
    );
  });

  test('a bad currency code falls back to INR', () {
    final text = toLedgerText(
      accounts: const [],
      entries: const [],
      postings: const [],
      currency: 'rupees; drop',
      exportedOn: '2026-12-24',
      format: LedgerFormat.beancount,
    );
    expect(text, contains('"INR"'));
  });
}
