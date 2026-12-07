import 'package:decimal/decimal.dart';

enum LiabilityKind {
  creditCard('credit_card'),
  loan('loan'),

  /// Pay-later: a small, usually interest-free, fixed-instalment loan.
  bnpl('bnpl');

  const LiabilityKind(this.key);
  final String key;
  static LiabilityKind fromKey(String k) =>
      LiabilityKind.values.firstWhere((e) => e.key == k,
          orElse: () => LiabilityKind.loan);
}

/// A debt: credit card balance or loan/EMI (PRD §14 liabilities ledger).
class Liability {
  const Liability({
    required this.id,
    required this.vaultId,
    required this.name,
    required this.kind,
    required this.principal,
    required this.aprPct,
    this.termMonths,
    this.creditLimit,
    this.lender,
    this.emiAmount,
    this.dueDay,
    this.instalmentsLeft,
    this.statementDay,
  });

  final String id;
  final String vaultId;
  final String name;
  final LiabilityKind kind;
  final Decimal principal; // outstanding balance
  final Decimal aprPct; // annual interest rate %
  final int? termMonths; // loan term (for EMI)
  final Decimal? creditLimit; // cards

  /// Who lent it, e.g. "Snapmint". Also used to spot a recurring rule that
  /// already covers it.
  final String? lender;

  /// The fixed monthly payment, when known. Otherwise derived with the EMI
  /// formula.
  final Decimal? emiAmount;

  /// Day of the month the payment (or card bill) is due, 1–31.
  final int? dueDay;

  /// Payments still to make, counting the next one. 0 = finished.
  final int? instalmentsLeft;

  /// Cards: day of the month the statement is generated.
  final int? statementDay;

  /// Loans and pay-later loans: an EMI. Not a card bill.
  bool get isInstalment =>
      kind == LiabilityKind.loan || kind == LiabilityKind.bnpl;
}
