import 'package:decimal/decimal.dart';

/// Group bill split with settle-up: who paid, who owes what, and the fewest
/// payments that square everyone. The money core of Split; the screens sit on
/// top once the prototype is approved.
///
/// Mirrors `packages/domain-ts/src/split.ts`. Both suites run
/// `test/fixtures/split_cases.json`; change one twin, change the other. The
/// settle-up idea follows Spliit (MIT): net every member's balance, then pay
/// the largest debt into the largest credit until one of them is clear.
///
/// Money is exact to the paisa. When a bill does not divide evenly, the spare
/// paise go one each to whoever was closest to the next paisa (for an equal
/// split, in the order the bill lists people), so the shares always add up to
/// the bill.

/// How one bill is divided.
sealed class SplitRule {
  const SplitRule();
}

/// Everyone listed pays the same.
class EqualSplit extends SplitRule {
  const EqualSplit(this.among);
  final List<String> among;
}

/// Each listed member pays exactly this much; must add up to the bill.
class ExactSplit extends SplitRule {
  const ExactSplit(this.shares);
  final List<SplitPart> shares;
}

/// Each listed member pays this percentage; must add up to 100.
class PercentSplit extends SplitRule {
  const PercentSplit(this.shares);
  final List<SplitPart> shares;
}

class SplitPart {
  const SplitPart(this.member, this.value);
  final String member;
  final String value;
}

class SplitExpense {
  const SplitExpense({
    required this.id,
    required this.paidBy,
    required this.amount,
    required this.rule,
  });
  final String id;

  /// The member who paid the whole bill.
  final String paidBy;
  final String amount;
  final SplitRule rule;
}

class SplitSettlement {
  const SplitSettlement({
    required this.id,
    required this.from,
    required this.to,
    required this.amount,
  });
  final String id;

  /// Who paid back.
  final String from;
  final String to;
  final String amount;
}

class Transfer {
  const Transfer(this.from, this.to, this.amount);
  final String from;
  final String to;
  final String amount;

  @override
  bool operator ==(Object other) =>
      other is Transfer &&
      other.from == from &&
      other.to == to &&
      other.amount == amount;

  @override
  int get hashCode => Object.hash(from, to, amount);

  @override
  String toString() => '$from pays $to $amount';
}

class MemberBalance {
  const MemberBalance(this.member, this.balance);
  final String member;

  /// Positive is owed money, negative owes.
  final String balance;

  @override
  bool operator ==(Object other) =>
      other is MemberBalance &&
      other.member == member &&
      other.balance == balance;

  @override
  int get hashCode => Object.hash(member, balance);

  @override
  String toString() => '$member $balance';
}

class GroupBalances {
  const GroupBalances(this.balances, this.invalid);

  /// Every member, in group order.
  final List<MemberBalance> balances;

  /// Bills and repayments left out because they do not make sense.
  final List<String> invalid;
}

// Strict on purpose, and the same in both twins: plain digits with an optional
// fraction. No signs, exponents, commas or spaces.
final _plain = RegExp(r'^\d{1,15}(\.\d{1,4})?$');
final _hundred = Decimal.fromInt(100);

Decimal? _parse(String s) => _plain.hasMatch(s) ? Decimal.parse(s) : null;

Decimal? _positiveMoney(String s) {
  final d = _parse(s);
  return d != null && d > Decimal.zero && d.scale <= 2 ? d : null;
}

String _money(Decimal d) => d.toStringAsFixed(2);

bool _distinctKnown(List<String> ids, Set<String> known) =>
    ids.isNotEmpty &&
    ids.toSet().length == ids.length &&
    ids.every(known.contains);

/// Whole paise that add up to the bill: everyone gets the floor of their exact
/// share, then the spare paise go one each to the largest leftover fractions,
/// ties to the member listed first.
Map<String, String> _apportion(
  BigInt totalPaise,
  List<String> ids,
  List<Decimal> exact,
) {
  final floors = [for (final x in exact) x.floor()];
  var spare =
      (totalPaise - floors.fold(BigInt.zero, (s, x) => s + x.toBigInt()))
          .toInt();
  final byRemainder = List<int>.generate(ids.length, (i) => i)
    ..sort((a, b) {
      final c = (exact[b] - floors[b]).compareTo(exact[a] - floors[a]);
      return c != 0 ? c : a - b;
    });
  final paise = [for (final f in floors) f.toBigInt()];
  for (final i in byRemainder) {
    if (spare <= 0) break;
    paise[i] += BigInt.one;
    spare--;
  }
  return {
    for (var i = 0; i < ids.length; i++)
      ids[i]: _money((Decimal.fromBigInt(paise[i]) / _hundred).toDecimal()),
  };
}

/// Each member's share of one bill, or null when the bill does not make
/// sense: an amount that is not positive whole paise, someone not in the
/// group, a member listed twice, or exact shares or percentages that do not
/// add up.
Map<String, String>? splitShares(SplitExpense expense, List<String> members) {
  final amount = _positiveMoney(expense.amount);
  final known = members.toSet();
  if (amount == null || !known.contains(expense.paidBy)) return null;
  final paise = (amount * _hundred).toBigInt();

  switch (expense.rule) {
    case EqualSplit(:final among):
      if (!_distinctKnown(among, known)) return null;
      // Everyone's leftover is the same, so the spare paise go in list order.
      final each = Decimal.fromBigInt(paise ~/ BigInt.from(among.length));
      return _apportion(paise, among, [for (final _ in among) each]);
    case ExactSplit(:final shares) || PercentSplit(:final shares):
      final ids = [for (final p in shares) p.member];
      if (!_distinctKnown(ids, known)) return null;
      final values = <Decimal>[];
      for (final p in shares) {
        final v = _parse(p.value);
        if (v == null) return null;
        values.add(v);
      }
      final total = values.fold(Decimal.zero, (s, x) => s + x);
      if (expense.rule is ExactSplit) {
        if (total != amount || values.any((v) => v.scale > 2)) return null;
        return {for (var i = 0; i < ids.length; i++) ids[i]: _money(values[i])};
      }
      if (total != _hundred) return null;
      final p = Decimal.fromBigInt(paise);
      return _apportion(paise, ids, [
        for (final v in values) (p * v / _hundred).toDecimal(),
      ]);
  }
}

GroupBalances groupBalances(
  List<String> members,
  List<SplitExpense> expenses, [
  List<SplitSettlement> settlements = const [],
]) {
  final bal = {for (final m in members) m: Decimal.zero};
  final invalid = <String>[];
  for (final e in expenses) {
    final shares = splitShares(e, members);
    if (shares == null) {
      invalid.add(e.id);
      continue;
    }
    bal[e.paidBy] = bal[e.paidBy]! + Decimal.parse(e.amount);
    for (final s in shares.entries) {
      bal[s.key] = bal[s.key]! - Decimal.parse(s.value);
    }
  }
  for (final s in settlements) {
    final amount = _positiveMoney(s.amount);
    if (amount == null ||
        s.from == s.to ||
        !bal.containsKey(s.from) ||
        !bal.containsKey(s.to)) {
      invalid.add(s.id);
      continue;
    }
    bal[s.from] = bal[s.from]! + amount;
    bal[s.to] = bal[s.to]! - amount;
  }
  return GroupBalances([
    for (final m in members) MemberBalance(m, _money(bal[m]!)),
  ], invalid);
}

class _Side {
  _Side(this.member, this.left);
  final String member;
  Decimal left;
}

/// The payments that settle the group: the largest debt pays into the largest
/// credit until one side is cleared. Every payment clears at least one
/// person, so it never takes more than one payment fewer than the people with
/// a balance. Ties go to the member listed first.
List<Transfer> settleUp(List<MemberBalance> balances) {
  final order = {
    for (var i = 0; i < balances.length; i++) balances[i].member: i,
  };
  final debtors = <_Side>[];
  final creditors = <_Side>[];
  for (final b in balances) {
    final v = Decimal.parse(b.balance);
    if (v < Decimal.zero) debtors.add(_Side(b.member, -v));
    if (v > Decimal.zero) creditors.add(_Side(b.member, v));
  }
  _Side? biggest(List<_Side> xs) {
    _Side? best;
    for (final x in xs) {
      if (x.left <= Decimal.zero) continue;
      if (best == null ||
          x.left > best.left ||
          (x.left == best.left && order[x.member]! < order[best.member]!)) {
        best = x;
      }
    }
    return best;
  }

  final out = <Transfer>[];
  while (true) {
    final d = biggest(debtors);
    final c = biggest(creditors);
    if (d == null || c == null) break;
    final pay = d.left < c.left ? d.left : c.left;
    out.add(Transfer(d.member, c.member, _money(pay)));
    d.left -= pay;
    c.left -= pay;
  }
  return out;
}

/// What one member's share of the bills came to: their real spending.
String shareTotal(
  String member,
  List<String> members,
  List<SplitExpense> expenses,
) {
  var total = Decimal.zero;
  for (final e in expenses) {
    final s = splitShares(e, members)?[member];
    if (s != null) total += Decimal.parse(s);
  }
  return _money(total);
}
