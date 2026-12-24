import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khazana_domain/entities/category_rule.dart';
import 'package:khazana_domain/entities/transaction.dart';
import 'package:khazana_domain/services/category_rules.dart';
import 'package:uuid/uuid.dart';

import '../../../core/di/data_providers.dart';
import '../../../data/database/app_database.dart';
import 'category_providers.dart';
import 'transaction_providers.dart';

/// The user's category rules: "anything that says Swiggy is Food". Twin of
/// the web's Rules page. Consulted before the learned merchant and the keyword
/// guess wherever a category is suggested.
final categoryRulesProvider = StreamProvider<List<CategoryRule>>((ref) {
  final db = ref.watch(databaseProvider);
  final vaultId = ref.watch(currentVaultIdProvider);
  return db.categoryRuleDao
      .watchForVault(vaultId)
      .map((rows) => [for (final r in rows) ruleFromRow(r)]);
});

CategoryRule ruleFromRow(CategoryRuleRow r) => CategoryRule(
  id: r.id,
  vaultId: r.vaultId,
  pattern: r.pattern,
  categoryId: r.categoryId,
  appliesTo: switch (r.appliesTo) {
    'expense' => TxnType.expense,
    'income' => TxnType.income,
    _ => null,
  },
  createdAt: r.createdAt,
);

/// The category id a rule gives this merchant, or null. Rules whose category
/// has been deleted are passed over. Read once per suggestion, so a rule added
/// a moment ago applies to the next capture.
Future<String?> ruledCategoryId(
  Ref ref, {
  String? merchant,
  String? note,
  required TxnType type,
}) async {
  final db = ref.read(databaseProvider);
  final vaultId = ref.read(currentVaultIdProvider);
  final rows = await db.categoryRuleDao.allForVault(vaultId);
  if (rows.isEmpty) return null;
  final known = {
    for (final c in await ref.read(categoryRepositoryProvider).getAll(vaultId))
      c.id,
  };
  final rules = [
    for (final r in rows)
      if (known.contains(r.categoryId)) ruleFromRow(r),
  ];
  return matchRule(
    rules,
    merchant: merchant,
    note: note,
    type: type,
  )?.categoryId;
}

final categoryRuleActionsProvider = Provider<CategoryRuleActions>(
  CategoryRuleActions.new,
);

class CategoryRuleActions {
  CategoryRuleActions(this._ref);
  final Ref _ref;

  /// Saves a rule; returns null on success or a message saying why not.
  Future<String?> add({
    required String pattern,
    required String categoryId,
    TxnType? appliesTo,
  }) async {
    final clean = cleanPattern(pattern);
    if (clean == null) {
      return 'Use 2 to $kMaxRulePattern letters or digits.';
    }
    final db = _ref.read(databaseProvider);
    final vaultId = _ref.read(currentVaultIdProvider);
    final existing = await db.categoryRuleDao.allForVault(vaultId);
    final dup = existing.any(
      (r) => cleanPattern(r.pattern) == clean && r.appliesTo == appliesTo?.name,
    );
    if (dup) {
      return 'There is already a rule for “$clean”. Delete it first to change '
          'its category.';
    }
    await db.categoryRuleDao.upsert(
      CategoryRulesCompanion.insert(
        id: 'rule-${const Uuid().v4()}',
        vaultId: vaultId,
        pattern: clean,
        categoryId: categoryId,
        appliesTo: Value(appliesTo?.name),
        createdAt: DateTime.now().millisecondsSinceEpoch,
      ),
    );
    return null;
  }

  Future<void> delete(String id) =>
      _ref.read(databaseProvider).categoryRuleDao.deleteById(id);

  /// Moves the past entries [rule] now decides into its category, through
  /// the same path as an edit so their ledger postings move too. Returns how
  /// many moved.
  Future<int> applyToPast(CategoryRule rule, List<Txn> hits) async {
    final cats = await _ref.read(categoryListProvider.future);
    final name = cats
        .where((c) => c.id == rule.categoryId)
        .map((c) => c.name)
        .firstOrNull;
    final notifier = _ref.read(transactionListProvider.notifier);
    for (final t in hits) {
      await notifier.update(
        t.copyWith(categoryId: rule.categoryId),
        categoryName: name,
      );
    }
    return hits.length;
  }
}
