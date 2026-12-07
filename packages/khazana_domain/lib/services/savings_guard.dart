import 'package:decimal/decimal.dart';

import '../entities/liability.dart';
import '../entities/recurring_rule.dart';
import '../entities/transaction.dart';
import 'liability_dues.dart';
import 'recurrence_calculator.dart';

/// Need / want / save for a category. Mirrors `categoryKind.ts`.
enum CategoryKind {
  need('need'),
  want('want'),
  save('save');

  const CategoryKind(this.key);
  final String key;

  /// Null for anything that is not one of the three — a stored value from a
  /// newer build, or garbage from an import, is ignored rather than trusted.
  static CategoryKind? fromKey(String? k) {
    for (final c in values) {
      if (c.key == k) return c;
    }
    return null;
  }
}

/// Defaults for the built-in category names. Salary, Other and custom names
/// stay unlabelled until the user says. Food defaults to want: in practice it
/// is mostly eating out and delivery.
const Map<String, CategoryKind> kDefaultCategoryKinds = {
  'rent': CategoryKind.need,
  'utilities': CategoryKind.need,
  'health': CategoryKind.need,
  'emi': CategoryKind.need,
  'transport': CategoryKind.need,
  'food': CategoryKind.want,
  'shopping': CategoryKind.want,
  'entertainment': CategoryKind.want,
  'investment': CategoryKind.save,
};

/// What the user set, else the default for the name, else null.
CategoryKind? categoryKind(String name, {String? stored}) =>
    CategoryKind.fromKey(stored) ??
    kDefaultCategoryKinds[name.trim().toLowerCase()];

enum DrawdownStatus {
  ok('ok'),
  atRisk('at_risk'),
  drawing('drawing');

  const DrawdownStatus(this.key);
  final String key;
}

/// Result of [SavingsGuard.drawdown]. Mirrors `SavingsDrawdown` in
/// `savingsGuard.ts`; the two are held together by the shared fixture
/// `test/fixtures/savings_drawdown_cases.json`.
class SavingsDrawdown {
  const SavingsDrawdown({
    required this.drawnSoFar,
    required this.projected,
    required this.fromEmergencyFund,
    required this.status,
  });

  /// Money out this month beyond the whole month's income (received plus
  /// still due). Measured against the full month so spending on the 1st,
  /// before a salary that lands on the 3rd, is not "using savings".
  final Decimal drawnSoFar;

  /// The same figure at month end if today's pace holds.
  final Decimal projected;

  /// Spent this month straight out of an emergency-fund account.
  final Decimal fromEmergencyFund;
  final DrawdownStatus status;
}

/// "Are you spending your savings?" See `savingsGuard.ts` for the reasoning;
/// the rules are identical.
///
/// Flutter's ledger has no investment type — everything that is not income is
/// an outflow — and goals do not link accounts yet, so the caller passes the
/// emergency-fund account ids it knows of (often none).
abstract final class SavingsGuard {
  static const _day = 86400000;
  static const _recurrence = RecurrenceCalculator();

  static SavingsDrawdown drawdown(
    List<Txn> txns,
    List<RecurringRule> recurring, {
    Set<String> emergencyAccountIds = const {},
    List<Liability> liabilities = const [],
    DateTime? now,
  }) {
    final at = now ?? DateTime.now();
    final nowMs = at.millisecondsSinceEpoch;
    final start = DateTime(at.year, at.month).millisecondsSinceEpoch;
    final end = DateTime(at.year, at.month + 1).millisecondsSinceEpoch - 1;

    var income = Decimal.zero, out = Decimal.zero, fromEf = Decimal.zero;
    final expenses = <Decimal>[];
    for (final t in txns) {
      final ms = t.date.millisecondsSinceEpoch;
      if (ms < start || ms > nowMs) continue;
      if (t.type == TxnType.income) {
        income += t.amount;
        continue;
      }
      out += t.amount;
      expenses.add(t.amount);
      if (t.accountId != null && emergencyAccountIds.contains(t.accountId)) {
        fromEf += t.amount;
      }
    }

    var dueIn = Decimal.zero, dueOut = Decimal.zero;
    for (final r in recurring) {
      if (!r.active) continue;
      var next = r.nextRun;
      var guard = 0;
      while (next.millisecondsSinceEpoch <= end && guard++ < 60) {
        if (next.millisecondsSinceEpoch > nowMs) {
          if (r.type == TxnType.income) {
            dueIn += r.amount;
          } else {
            dueOut += r.amount;
          }
        }
        next = _recurrence.next(next, r.frequency);
      }
    }
    // Loan and pay-later EMIs still due, unless a rule above already covers
    // them. Card bills are not added: their swipes were counted already.
    dueOut += LiabilityDues.uncoveredInstalmentsDue(
        liabilities, recurring, at, DateTime.fromMillisecondsSinceEpoch(end));

    var expected = income + dueIn;
    if (expected == Decimal.zero) {
      final ps = DateTime(at.year, at.month - 1).millisecondsSinceEpoch;
      for (final t in txns) {
        final ms = t.date.millisecondsSinceEpoch;
        if (t.type == TxnType.income && ms >= ps && ms < start) {
          expected += t.amount;
        }
      }
    }

    // Single expenses of a tenth of expected income or more are one-offs: they
    // say nothing about the rest of the month's pace.
    final oneOff = expected > Decimal.zero
        ? (expected / Decimal.fromInt(10)).toDecimal(scaleOnInfinitePrecision: 10)
        : null;
    var everyday = Decimal.zero;
    for (final a in expenses) {
      if (oneOff != null && a >= oneOff) continue;
      everyday += a;
    }
    final daysGone = ((nowMs - start + 1) / _day).ceil().clamp(1, 1 << 30);
    final daysLeft = ((end - nowMs) / _day).round().clamp(0, 1 << 30);
    final paceLeft = (everyday * Decimal.fromInt(daysLeft) / Decimal.fromInt(daysGone))
        .toDecimal(scaleOnInfinitePrecision: 10);

    Decimal floor0(Decimal d) => d < Decimal.zero ? Decimal.zero : d;
    final drawn = floor0(out - expected);
    final projected = floor0(out + paceLeft + dueOut - expected);

    final status = drawn > Decimal.zero || fromEf > Decimal.zero
        ? DrawdownStatus.drawing
        : projected > Decimal.zero
            ? DrawdownStatus.atRisk
            : DrawdownStatus.ok;
    return SavingsDrawdown(
      drawnSoFar: drawn.round(scale: 2),
      projected: projected.round(scale: 2),
      fromEmergencyFund: fromEf,
      status: status,
    );
  }
}
