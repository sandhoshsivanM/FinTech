/// The vault's double-entry ledger as plain text, for Beancount or hledger, so
/// a person can check their own books in tools Khazana does not control.
/// Mirrors `packages/domain-ts/src/ledgerExport.ts`; both suites run
/// `test/fixtures/ledger_export_cases.json`.
///
/// Input is neutral (dates already as YYYY-MM-DD, amounts as decimal strings) so each
/// app maps its own records and the two twins share every rule.
library;

import 'package:decimal/decimal.dart';

enum LedgerFormat { beancount, hledger }

class LedgerAccount {
  const LedgerAccount({
    required this.id,
    required this.name,
    required this.type,
    required this.subtype,
    required this.openingBalance,
  });

  final String id;
  final String name;

  /// asset | liability | income | expense | equity
  final String type;
  final String subtype;

  /// Natural magnitude as a decimal string, ≥ 0; the sign comes from the type.
  final String openingBalance;
}

class LedgerEntry {
  const LedgerEntry({
    required this.id,
    required this.date,
    required this.payee,
    required this.narration,
  });

  final String id;
  final String date; // YYYY-MM-DD
  final String payee;
  final String narration;
}

class LedgerPosting {
  const LedgerPosting({
    required this.entryId,
    required this.accountId,
    required this.amount,
  });

  final String entryId;
  final String accountId;

  /// Debit-signed decimal string: debit +, credit −.
  final String amount;
}

const _root = {
  'asset': 'Assets',
  'liability': 'Liabilities',
  'income': 'Income',
  'expense': 'Expenses',
  'equity': 'Equity',
};
const _group = {
  'bank': 'Bank',
  'cash': 'Cash',
  'investment': 'Investments',
  'receivable': 'Receivable',
  'credit_card': 'Cards',
  'loan': 'Loans',
  'manual_asset': 'Property',
};
const _opening = 'Equity:Opening-Balances';

// Common Latin accents, so "Café" reads "Cafe" rather than "Caf". The same
// table is in the TS twin.
const _accents = {
  'à': 'a',
  'á': 'a',
  'â': 'a',
  'ã': 'a',
  'ä': 'a',
  'å': 'a',
  'ç': 'c',
  'è': 'e',
  'é': 'e',
  'ê': 'e',
  'ë': 'e',
  'ì': 'i',
  'í': 'i',
  'î': 'i',
  'ï': 'i',
  'ñ': 'n',
  'ò': 'o',
  'ó': 'o',
  'ô': 'o',
  'õ': 'o',
  'ö': 'o',
  'ù': 'u',
  'ú': 'u',
  'û': 'u',
  'ü': 'u',
  'ý': 'y',
  'ÿ': 'y',
};

final _nonWord = RegExp(r'[^A-Za-z0-9]+');
final _currencyRe = RegExp(r"^[A-Z][A-Z0-9'._-]{0,22}[A-Z0-9]$");
final _breaks = RegExp(r'[\r\n]+');
final _breaksAndSeps = RegExp(r'[\r\n|;]+');
final _spaces = RegExp(r'\s+');

/// One account-name component: starts with a capital or digit, then letters,
/// digits and '-'.
String _component(String name) {
  final plain = name.runes.map((r) {
    final ch = String.fromCharCode(r);
    final lower = _accents[ch.toLowerCase()];
    if (lower == null) return ch;
    return ch == ch.toLowerCase() ? lower : lower.toUpperCase();
  }).join();
  final words = plain
      .replaceAll(_nonWord, ' ')
      .trim()
      .split(' ')
      .where((w) => w.isNotEmpty);
  final s = words.map((w) => w[0].toUpperCase() + w.substring(1)).join('-');
  return s.isEmpty ? 'Account' : s;
}

/// Two decimals at least, never fewer than the amount has, so entries still
/// balance.
String _money(Decimal d) {
  final scale = d.scale;
  return d.toStringAsFixed(scale > 2 ? scale : 2);
}

String _quote(String s) =>
    '"${s.replaceAll(_breaks, ' ').replaceAll(r'\', r'\\').replaceAll('"', r'\"')}"';

String _oneLine(String s) =>
    s.replaceAll(_breaksAndSeps, ' ').replaceAll(_spaces, ' ').trim();

String toLedgerText({
  required List<LedgerAccount> accounts,
  required List<LedgerEntry> entries,
  required List<LedgerPosting> postings,
  required String currency,
  required String exportedOn,
  required LedgerFormat format,
}) {
  final cur = _currencyRe.hasMatch(currency) ? currency : 'INR';
  final byId = [...accounts]..sort((x, y) => x.id.compareTo(y.id));

  final names = <String, String>{};
  final taken = <String>{_opening};
  for (final a in byId) {
    final root = _root[a.type] ?? 'Equity';
    final group = a.type == 'asset' || a.type == 'liability'
        ? _group[a.subtype]
        : null;
    final base = [root, ?group, _component(a.name)].join(':');
    var name = base;
    for (var n = 2; taken.contains(name); n++) {
      name = '$base-$n';
    }
    taken.add(name);
    names[a.id] = name;
  }
  String nameOf(String id) => names.putIfAbsent(id, () {
    final c = _component(id);
    return 'Equity:Unknown-${c.length > 12 ? c.substring(0, 12) : c}';
  });

  final entryIds = {for (final e in entries) e.id};
  final legs = <String, List<LedgerPosting>>{};
  for (final p in postings) {
    if (!entryIds.contains(p.entryId)) continue;
    legs.putIfAbsent(p.entryId, () => []).add(p);
  }

  final dated = entries.where((e) => legs.containsKey(e.id)).toList()
    ..sort((x, y) {
      final c = x.date.compareTo(y.date);
      return c != 0 ? c : x.id.compareTo(y.id);
    });
  final first = dated.isEmpty ? exportedOn : dated.first.date;

  final openings = <(String, Decimal)>[];
  for (final a in byId) {
    final o = Decimal.parse(a.openingBalance.isEmpty ? '0' : a.openingBalance);
    if (o == Decimal.zero) continue;
    if (a.type == 'asset') openings.add((nameOf(a.id), o));
    if (a.type == 'liability') openings.add((nameOf(a.id), -o));
  }

  for (final list in legs.values) {
    for (final p in list) {
      nameOf(p.accountId);
    }
  }
  final all = {...names.values, if (openings.isNotEmpty) _opening}.toList()
    ..sort();

  final bean = format == LedgerFormat.beancount;
  final out = <String>[
    '; Exported from Khazana on $exportedOn. Plain text: not encrypted.',
    if (bean) 'option "operating_currency" "$cur"',
    '',
    for (final n in all) bean ? '$first open $n $cur' : 'account $n',
    '',
  ];
  String leg(String account, Decimal amount) =>
      '  $account  ${_money(amount)} $cur';

  if (openings.isNotEmpty) {
    out.add(bean ? '$first * "Opening balances"' : '$first Opening balances');
    var sum = Decimal.zero;
    for (final (account, amount) in openings) {
      out.add(leg(account, amount));
      sum += amount;
    }
    out
      ..add(leg(_opening, -sum))
      ..add('');
  }
  for (final e in dated) {
    final payee = _oneLine(e.payee);
    final narration = _oneLine(e.narration);
    final head = [payee, narration].where((s) => s.isNotEmpty).join(' | ');
    out.add(
      bean
          ? '${e.date} * ${_quote(payee)} ${_quote(narration)}'
          : '${e.date} ${head.isEmpty ? 'Entry' : head}',
    );
    final list = [...legs[e.id]!]
      ..sort((x, y) {
        final c = nameOf(x.accountId).compareTo(nameOf(y.accountId));
        return c != 0 ? c : x.amount.compareTo(y.amount);
      });
    for (final p in list) {
      out.add(leg(nameOf(p.accountId), Decimal.parse(p.amount)));
    }
    out.add('');
  }
  return out.join('\n');
}
