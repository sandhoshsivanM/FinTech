import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khazana/data/database/app_database.dart';
import 'package:khazana/features/settings/ledger_file.dart';
import 'package:khazana_domain/entities/transaction.dart';
import 'package:khazana_domain/services/ledger_export.dart';

/// Twin of `webapp/src/lib/ledgerFile.test.ts`: the row → ledger mapping.
void main() {
  const v = 'v1';
  // Local noon and local 00:30, so the test holds in any time zone.
  final noon = DateTime(2026, 12, 3, 12).millisecondsSinceEpoch;
  final justAfterMidnight = DateTime(2026, 12, 4, 0, 30).millisecondsSinceEpoch;

  AccountRow acct(String id, String name, String type, String sub, String o) =>
      AccountRow(
        id: id,
        vaultId: v,
        name: name,
        type: type,
        subtype: sub,
        currency: 'INR',
        openingBalance: Decimal.parse(o),
        archived: false,
        createdAt: 0,
      );
  PostingRow leg(String id, String entry, String account, String amount) =>
      PostingRow(
        id: id,
        vaultId: v,
        entryId: entry,
        accountId: account,
        amount: Decimal.parse(amount),
      );

  final accounts = [
    acct('a-bank', 'HDFC', 'asset', 'bank', '1000'),
    acct('a-cash', 'Cash', 'asset', 'cash', '0'),
    acct('e-food', 'Food', 'expense', 'expense', '0'),
  ];
  final txns = [
    Txn(
      id: 't1',
      vaultId: v,
      amount: Decimal.parse('250'),
      type: TxnType.expense,
      categoryId: 'c-food',
      merchant: '  ',
      date: DateTime.fromMillisecondsSinceEpoch(justAfterMidnight),
      createdAt: DateTime(2026),
    ),
    Txn(
      id: 't2',
      vaultId: v,
      amount: Decimal.parse('90'),
      type: TxnType.expense,
      categoryId: 'c-gone',
      merchant: 'Swiggy',
      note: 'dinner',
      date: DateTime.fromMillisecondsSinceEpoch(noon),
      createdAt: DateTime(2026),
    ),
  ];
  final postings = [
    leg('t1:dr', 't1', 'e-food', '250'),
    leg('t1:cr', 't1', 'a-bank', '-250'),
    leg('t2:dr', 't2', 'e-food', '90'),
    leg('t2:cr', 't2', 'a-cash', '-90'),
  ];

  ({String filename, String text}) run(LedgerFormat f) => ledgerFile(
    accounts: accounts,
    postings: postings,
    txns: txns,
    categories: const [CategoryRow(id: 'c-food', vaultId: v, name: 'Food')],
    currency: 'INR',
    format: f,
    nowMs: noon,
  );

  test('dates entries by the local calendar day', () {
    expect(localDay(justAfterMidnight), '2026-12-04');
    expect(run(LedgerFormat.hledger).text, contains('2026-12-04 Food\n'));
  });

  test('payee from the merchant, then the category; note as narration', () {
    final text = run(LedgerFormat.hledger).text;
    expect(text, contains('2026-12-03 Swiggy | dinner\n'));
    expect(text, contains('  Assets:Bank:HDFC  -250.00 INR'));
  });

  test('names the file by format and day', () {
    expect(
      run(LedgerFormat.beancount).filename,
      'khazana-ledger-2026-12-03.beancount',
    );
    expect(
      run(LedgerFormat.hledger).filename,
      'khazana-ledger-2026-12-03.journal',
    );
  });
}
