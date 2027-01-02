import 'package:decimal/decimal.dart';

/// Money moved between two of your own accounts: salary account to cash, a
/// card bill paid from the bank, savings into the emergency fund.
///
/// The twin of the web client's `Transfer` (packages/domain-ts/src/types.ts).
/// Deliberately NOT a third [TxnType]: budgets, reports and the health score
/// read transactions, so a transfer kept apart can never be counted as
/// spending or income. Its postings move the money between the two accounts
/// and leave net worth unchanged, which is the truth.
class Transfer {
  const Transfer({
    required this.id,
    required this.vaultId,
    required this.amount,
    required this.fromAccountId,
    required this.toAccountId,
    required this.date,
    required this.createdAt,
    this.note,
    this.updatedAt,
    this.cleared = false,
    this.splitBillId,
  });

  final String id;
  final String vaultId;

  /// Positive magnitude.
  final Decimal amount;
  final String fromAccountId;
  final String toAccountId;
  final DateTime date;
  final String? note;
  final DateTime createdAt;

  /// When this entry was last corrected; null means never edited.
  final DateTime? updatedAt;

  /// Ticked off against a bank statement.
  final bool cleared;

  /// The split bill this is one person's share of; null otherwise.
  final String? splitBillId;
}
