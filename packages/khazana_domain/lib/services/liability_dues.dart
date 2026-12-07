import 'package:decimal/decimal.dart';

import '../entities/liability.dart';
import '../entities/recurring_rule.dart';
import '../entities/transaction.dart';
import 'debt_calculator.dart';
import 'notification_scheduler.dart';

/// One payment falling due. Mirrors `LiabilityDue` in `liabilityDues.ts`; the
/// two are held together by `test/fixtures/liability_dues_cases.json`.
class LiabilityDue {
  const LiabilityDue({
    required this.liabilityId,
    required this.name,
    required this.kind,
    required this.amount,
    required this.dueAt,
  });

  final String liabilityId;
  final String name;
  final LiabilityKind kind;
  final Decimal amount;

  /// Local noon on the due day.
  final DateTime dueAt;
}

/// What a new loan would add. Mirrors `LoanImpact`.
class LoanImpact {
  const LoanImpact({
    required this.monthly,
    required this.months,
    required this.extraCost,
    required this.emisBefore,
    required this.emisAfter,
  });

  final Decimal monthly;
  final int? months;

  /// Paid in total beyond the amount borrowed. Null when the loan has no end.
  final Decimal? extraCost;
  final Decimal emisBefore;
  final Decimal emisAfter;
}

/// When debts fall due, and what a new one would cost. See `liabilityDues.ts`
/// for the reasoning; the rules are identical.
///
/// A loan or pay-later EMI still due this month is money leaving this month, so
/// the savings guard counts it. A card bill is not: the swipes behind it were
/// counted as they happened. The card still gets a "pay in full" reminder.
abstract final class LiabilityDues {
  static const _calc = DebtCalculator();

  /// Card: the whole balance. Loan: the stated EMI, else the EMI that clears
  /// the balance over the instalments left (or the term). Zero when nothing
  /// says how long it runs.
  static Decimal monthlyPayment(Liability l) {
    if (l.principal <= Decimal.zero) return Decimal.zero;
    if (l.kind == LiabilityKind.creditCard) return l.principal;
    final stated = l.emiAmount;
    if (stated != null && stated > Decimal.zero) return stated;
    final n = l.instalmentsLeft ?? l.termMonths ?? 0;
    return n > 0 ? _calc.emi(l.principal, l.aprPct, n) : Decimal.zero;
  }

  static DateTime _dueOn(int year, int month, int day) {
    final last = DateTime(year, month + 1, 0).day;
    return DateTime(year, month, day.clamp(1, last), 12);
  }

  /// Every payment falling due in [from, to], oldest first.
  static List<LiabilityDue> dues(
      List<Liability> liabilities, DateTime from, DateTime to) {
    final out = <LiabilityDue>[];
    for (final l in liabilities) {
      final day = l.dueDay;
      if (day == null || day <= 0) continue;
      final amount = monthlyPayment(l);
      if (amount <= Decimal.zero) continue;
      var left = l.isInstalment ? (l.instalmentsLeft ?? 1 << 30) : 1 << 30;
      for (var m = 0; left > 0; m++) {
        final at = _dueOn(from.year, from.month + m, day);
        if (at.isAfter(to)) break;
        if (at.isBefore(from)) continue;
        out.add(LiabilityDue(
          liabilityId: l.id,
          name: l.name,
          kind: l.kind,
          amount: amount,
          dueAt: at,
        ));
        left--;
      }
    }
    out.sort((a, b) {
      final c = a.dueAt.compareTo(b.dueAt);
      return c != 0 ? c : a.liabilityId.compareTo(b.liabilityId);
    });
    return out;
  }

  static String _norm(String? s) => (s ?? '').trim().toLowerCase();

  /// True when an expense recurring rule already stands for this loan, matched
  /// on name or lender against the rule's merchant, either way round.
  static bool coveredByRecurring(Liability l, List<RecurringRule> recurring) {
    final keys = [_norm(l.name), _norm(l.lender)].where((k) => k.length >= 3);
    for (final r in recurring) {
      if (r.type != TxnType.expense) continue;
      final m = _norm(r.merchant);
      if (m.length < 3) continue;
      if (keys.any((k) => m.contains(k) || k.contains(m))) return true;
    }
    return false;
  }

  /// Instalments due after [now] up to [to] that no recurring rule covers.
  static Decimal uncoveredInstalmentsDue(List<Liability> liabilities,
      List<RecurringRule> recurring, DateTime now, DateTime to) {
    final live = liabilities
        .where((l) => l.isInstalment && !coveredByRecurring(l, recurring))
        .toList();
    return dues(live, now.add(const Duration(milliseconds: 1)), to)
        .fold(Decimal.zero, (s, d) => s + d.amount);
  }

  /// The next payment of each debt within [horizonDays], as `bills` reminders.
  static List<DueEvent> dueEvents(
      List<Liability> liabilities, DateTime now, String deepLink,
      {int horizonDays = 45}) {
    final seen = <String>{};
    final out = <DueEvent>[];
    for (final d
        in dues(liabilities, now, now.add(Duration(days: horizonDays)))) {
      if (!seen.add(d.liabilityId)) continue;
      out.add(DueEvent(
        id: d.liabilityId,
        category: NotifyCategory.bills,
        label: d.kind == LiabilityKind.creditCard
            ? 'Pay ${d.name} in full'
            : '${d.name} EMI',
        dueAt: d.dueAt.millisecondsSinceEpoch,
        deepLink: deepLink,
        amountText: d.amount.toStringAsFixed(2),
      ));
    }
    return out;
  }

  /// What taking [draft] would add, before it is saved.
  static LoanImpact newLoanImpact(List<Liability> existing, Liability draft) {
    final monthly = monthlyPayment(draft);
    final months = draft.instalmentsLeft ?? draft.termMonths;
    Decimal? extra;
    if (months != null && months > 0) {
      final e = monthly * Decimal.fromInt(months) - draft.principal;
      extra = e < Decimal.zero ? Decimal.zero : e;
    }
    Decimal emis(Iterable<Liability> ls) => ls
        .where((l) => l.isInstalment)
        .fold(Decimal.zero, (s, l) => s + monthlyPayment(l));
    final others = existing.where((l) => l.id != draft.id).toList();
    return LoanImpact(
      monthly: monthly,
      months: months,
      extraCost: extra,
      emisBefore: emis(others),
      emisAfter: emis([...others, draft]),
    );
  }
}
