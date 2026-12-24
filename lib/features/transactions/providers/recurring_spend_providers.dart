import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khazana_domain/entities/transaction.dart';
import 'package:khazana_domain/services/recurring_spend.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'recurring_providers.dart';
import 'transaction_providers.dart';

/// The same key as the web client's `NOT_RECURRING_KEY`.
const kNotRecurringKey = 'khazana-not-recurring';

/// Payees the user said are not regular payments. A display choice kept on
/// this device, like the card design, so it does not sync.
final notRecurringProvider =
    StateNotifierProvider<NotRecurringNotifier, Set<String>>(
      (ref) => NotRecurringNotifier(),
    );

class NotRecurringNotifier extends StateNotifier<Set<String>> {
  NotRecurringNotifier() : super(const {}) {
    _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList(kNotRecurringKey);
      if (saved != null && mounted) state = {...state, ...saved};
    } on Object {
      // An unreadable preference only means a dismissed find shows again.
    }
  }

  Future<void> dismiss(String payerKey) async {
    state = {...state, payerKey};
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(kNotRecurringKey, state.toList()..sort());
    } on Object {
      // Kept for this session even if it cannot be saved.
    }
  }
}

/// Repeating expenses in the ledger that are not scheduled yet, most costly
/// per year first. Recomputed when the ledger or the rules change.
final recurringSpendProvider = Provider<List<RecurringSpend>>((ref) {
  final state = ref.watch(transactionListProvider);
  final txns = state is TransactionData ? state.transactions : const <Txn>[];
  final rules = ref.watch(recurringListProvider).valueOrNull ?? const [];
  final dismissed = ref.watch(notRecurringProvider);
  return [
    for (final s in detectRecurringSpend(txns, rules, DateTime.now()))
      if (!dismissed.contains(s.payerKey)) s,
  ];
});
