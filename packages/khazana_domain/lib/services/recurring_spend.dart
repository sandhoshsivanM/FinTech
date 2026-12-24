import 'package:decimal/decimal.dart';

import '../entities/recurring_rule.dart';
import '../entities/transaction.dart';
import 'recurring_income.dart' show payerKey;

/// How often a repeating expense comes round.
enum SpendFrequency {
  monthly('monthly'),
  yearly('yearly');

  const SpendFrequency(this.key);
  final String key;
}

/// Repeating spending found in the ledger: a subscription, a membership, a
/// monthly gym fee, a yearly app renewal.
class RecurringSpend {
  const RecurringSpend({
    required this.payerKey,
    required this.merchant,
    required this.frequency,
    required this.typicalAmount,
    required this.yearlyCost,
    required this.categoryId,
    required this.accountId,
    required this.lastDate,
    required this.nextDate,
    required this.txnIds,
  });

  /// The cleaned payee name the entries were grouped by.
  final String payerKey;

  /// The payee as written on the latest entry, for display.
  final String merchant;
  final SpendFrequency frequency;

  /// The median amount of the matching entries.
  final Decimal typicalAmount;

  /// What it costs in a year: 12 × or 1 × the typical amount.
  final Decimal yearlyCost;

  /// Category and account of the latest entry, so scheduling needs no typing.
  final String categoryId;
  final String? accountId;
  final DateTime lastDate;
  final DateTime nextDate;
  final Set<String> txnIds;
}

const _monthlyMin = 3;
const _yearlyMin = 2;

/// Finds repeating expenses in [txns], the most costly per year first.
///
/// The twin of `packages/domain-ts/src/recurringSpend.ts`, which explains the
/// rules: payee groups, ±10% amount bands, monthly (3+ entries, 25–35 or
/// 55–65 day gaps) or yearly (2+ entries, 350–380 day gaps), still running
/// (last entry within 45 or 400 days of [now]), and no payee that [rules]
/// already schedules.
List<RecurringSpend> detectRecurringSpend(
  Iterable<Txn> txns,
  Iterable<RecurringRule> rules,
  DateTime now,
) {
  final scheduled = <String>{
    for (final r in rules)
      if (r.type == TxnType.expense && payerKey(r.merchant).isNotEmpty)
        payerKey(r.merchant),
  };

  final byPayer = <String, List<Txn>>{};
  for (final t in txns) {
    if (t.type != TxnType.expense) continue;
    final key = payerKey(t.merchant);
    if (key.isEmpty || scheduled.contains(key)) continue;
    (byPayer[key] ??= []).add(t);
  }

  final out = <RecurringSpend>[];
  byPayer.forEach((key, group) {
    if (group.length < _yearlyMin) return;
    for (final band in _bands(group)) {
      final entries = [...band]..sort((a, b) => a.date.compareTo(b.date));
      final frequency = _frequencyOf(entries);
      if (frequency == null) continue;
      final latest = entries.last;
      final age = _daysBetween(latest.date, now);
      if (age > (frequency == SpendFrequency.monthly ? 45 : 400)) continue;
      final typical = _median([for (final t in entries) t.amount]);
      out.add(
        RecurringSpend(
          payerKey: key,
          merchant: latest.merchant ?? key,
          frequency: frequency,
          typicalAmount: typical,
          yearlyCost: frequency == SpendFrequency.monthly
              ? typical * Decimal.fromInt(12)
              : typical,
          categoryId: latest.categoryId,
          accountId: latest.accountId,
          lastDate: latest.date,
          nextDate: _addMonths(
            latest.date,
            frequency == SpendFrequency.monthly ? 1 : 12,
          ),
          txnIds: {for (final t in entries) t.id},
        ),
      );
    }
  });
  out.sort((a, b) {
    final c = b.yearlyCost.compareTo(a.yearlyCost);
    return c != 0 ? c : a.payerKey.compareTo(b.payerKey);
  });
  return out;
}

/// Converts a find into the recurring entry the user schedules from it.
RecurringRule ruleFromSpend(
  RecurringSpend s, {
  required String id,
  required String vaultId,
}) => RecurringRule(
  id: id,
  vaultId: vaultId,
  amount: s.typicalAmount,
  type: TxnType.expense,
  categoryId: s.categoryId,
  merchant: s.merchant,
  accountId: s.accountId,
  frequency: s.frequency == SpendFrequency.monthly
      ? Frequency.monthly
      : Frequency.yearly,
  nextRun: s.nextDate,
);

final _band = Decimal.parse('1.1');

/// Splits entries into amount bands: each band's largest is within 10% of its
/// smallest.
List<List<Txn>> _bands(List<Txn> group) {
  final sorted = [...group]
    ..sort((a, b) {
      final c = a.amount.compareTo(b.amount);
      return c != 0 ? c : a.date.compareTo(b.date);
    });
  final out = <List<Txn>>[];
  Decimal? floor;
  for (final t in sorted) {
    if (floor == null || t.amount > floor * _band) {
      out.add([t]);
      floor = t.amount;
    } else {
      out.last.add(t);
    }
  }
  return out;
}

SpendFrequency? _frequencyOf(List<Txn> entries) {
  final gaps = [
    for (var i = 1; i < entries.length; i++)
      _daysBetween(entries[i - 1].date, entries[i].date),
  ];
  if (entries.length >= _monthlyMin && gaps.every(_isMonthlyGap)) {
    return SpendFrequency.monthly;
  }
  if (entries.length >= _yearlyMin && gaps.every(_isYearlyGap)) {
    return SpendFrequency.yearly;
  }
  return null;
}

bool _isMonthlyGap(int d) => (d >= 25 && d <= 35) || (d >= 55 && d <= 65);
bool _isYearlyGap(int d) => d >= 350 && d <= 380;

/// Whole calendar days, counted in UTC so a DST change cannot shift it.
int _daysBetween(DateTime a, DateTime b) => DateTime.utc(
  b.year,
  b.month,
  b.day,
).difference(DateTime.utc(a.year, a.month, a.day)).inDays;

/// The lower middle value, so the result is always one of the inputs.
Decimal _median(List<Decimal> values) {
  final sorted = [...values]..sort();
  return sorted[(sorted.length - 1) ~/ 2];
}

/// [months] later on the same day, or the month's last day when it is shorter.
DateTime _addMonths(DateTime at, int months) {
  final first = DateTime(at.year, at.month + months, 1, at.hour, at.minute);
  final last = DateTime(first.year, first.month + 1, 0).day;
  return DateTime(
    first.year,
    first.month,
    at.day < last ? at.day : last,
    at.hour,
    at.minute,
  );
}
