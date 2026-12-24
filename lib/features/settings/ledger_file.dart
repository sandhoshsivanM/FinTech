import 'package:khazana_domain/entities/transfer.dart';
import 'package:khazana_domain/entities/transaction.dart';
import 'package:khazana_domain/services/ledger_export.dart';

import '../../data/database/app_database.dart';

/// Maps the vault's rows onto `toLedgerText`'s neutral input. The twin of
/// `packages/screens-ts/src/lib/ledgerFile.ts`.
///
/// Dates are the local calendar day the app shows, so an entry made at 00:30
/// belongs to that day, not to the UTC day before it.
String localDay(int epochMs) {
  final d = DateTime.fromMillisecondsSinceEpoch(epochMs);
  String p(int n) => n.toString().padLeft(2, '0');
  return '${d.year}-${p(d.month)}-${p(d.day)}';
}

const _typeLabel = {TxnType.income: 'Income', TxnType.expense: 'Expense'};

const ledgerExtension = {
  LedgerFormat.beancount: 'beancount',
  LedgerFormat.hledger: 'journal',
};

({String filename, String text}) ledgerFile({
  required List<AccountRow> accounts,
  required List<PostingRow> postings,
  required List<Txn> txns,
  List<Transfer> transfers = const [],
  required List<CategoryRow> categories,
  required String currency,
  required LedgerFormat format,
  required int nowMs,
}) {
  final category = {for (final c in categories) c.id: c.name};
  String payeeOf(Txn t) {
    final m = t.merchant?.trim() ?? '';
    if (m.isNotEmpty) return m;
    return category[t.categoryId] ?? _typeLabel[t.type] ?? 'Entry';
  }

  final text = toLedgerText(
    accounts: [
      for (final a in accounts)
        LedgerAccount(
          id: a.id,
          name: a.name,
          type: a.type,
          subtype: a.subtype,
          openingBalance: a.openingBalance.toString(),
        ),
    ],
    entries: [
      for (final t in txns)
        LedgerEntry(
          id: t.id,
          date: localDay(t.date.millisecondsSinceEpoch),
          payee: payeeOf(t),
          narration: t.note?.trim() ?? '',
        ),
      // The web export's shape: payee "Transfer", the note as narration.
      for (final t in transfers)
        LedgerEntry(
          id: t.id,
          date: localDay(t.date.millisecondsSinceEpoch),
          payee: 'Transfer',
          narration: t.note?.trim() ?? '',
        ),
    ],
    postings: [
      for (final p in postings)
        LedgerPosting(
          entryId: p.entryId,
          accountId: p.accountId,
          amount: p.amount.toString(),
        ),
    ],
    currency: currency,
    exportedOn: localDay(nowMs),
    format: format,
  );
  return (
    filename: 'khazana-ledger-${localDay(nowMs)}.${ledgerExtension[format]}',
    text: text,
  );
}
