/// User-written category rules. Mirrors
/// `packages/domain-ts/src/categoryRules.ts`; both suites run
/// `test/fixtures/category_rule_cases.json`.
///
/// A rule matches when its words appear whole, in order, in the merchant or
/// note: "ola" files "Ola Cabs" but not "Coca Cola". When several match, the
/// longest pattern wins as the more specific ("amazon prime" beats "amazon"),
/// then the older rule, then the id, so list order never decides.
library;

import '../entities/category_rule.dart';
import '../entities/transaction.dart';

/// Longest pattern kept, in characters, after normalising.
const kMaxRulePattern = 60;
const _maxText = 2000;

final _nonWord = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

/// Lower case, every run of non-letters and non-digits to one space, trimmed.
String normalizeRuleText(String s) {
  final cut = s.length > _maxText ? s.substring(0, _maxText) : s;
  return cut.toLowerCase().replaceAll(_nonWord, ' ').trim();
}

/// The pattern as stored, or null when too short or too long to be a rule.
String? cleanPattern(String raw) {
  final p = normalizeRuleText(raw);
  return p.length >= 2 && p.length <= kMaxRulePattern ? p : null;
}

/// The rule that decides this entry's category, or null when none matches.
/// [type] is the entry's type; an investment (web only) is passed as null and
/// matches only rules that apply to either.
CategoryRule? matchRule(
  List<CategoryRule> rules, {
  String? merchant,
  String? note,
  required TxnType? type,
}) {
  final text = normalizeRuleText('${merchant ?? ''} ${note ?? ''}');
  if (text.isEmpty) return null;
  final hay = ' $text ';
  CategoryRule? best;
  var bestLen = -1;
  for (final r in rules) {
    if (r.appliesTo != null && r.appliesTo != type) continue;
    final p = cleanPattern(r.pattern);
    if (p == null || !hay.contains(' $p ')) continue;
    final b = best;
    final better =
        b == null ||
        p.length > bestLen ||
        (p.length == bestLen &&
            (r.createdAt < b.createdAt ||
                (r.createdAt == b.createdAt && r.id.compareTo(b.id) < 0)));
    if (better) {
      best = r;
      bestLen = p.length;
    }
  }
  return best;
}

/// The past entries [rule] would re-file: those it now decides and that sit
/// in a different category today.
List<Txn> retroMatches(
  List<CategoryRule> rules,
  CategoryRule rule,
  List<Txn> txns,
) {
  final all = rules.any((r) => r.id == rule.id) ? rules : [...rules, rule];
  return [
    for (final t in txns)
      if (t.categoryId != rule.categoryId &&
          matchRule(
                all,
                merchant: t.merchant,
                note: t.note,
                type: t.type,
              )?.id ==
              rule.id)
        t,
  ];
}
