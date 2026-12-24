import 'package:drift/drift.dart';

import '../models/tables.dart';
import 'app_database.dart';

part 'category_rule_dao.g.dart';

/// The user's category rules (schema v12).
@DriftAccessor(tables: [CategoryRules])
class CategoryRuleDao extends DatabaseAccessor<AppDatabase>
    with _$CategoryRuleDaoMixin {
  CategoryRuleDao(super.db);

  SimpleSelectStatement<$CategoryRulesTable, CategoryRuleRow> _forVault(
    String vaultId,
  ) => select(categoryRules)
    ..where((r) => r.vaultId.equals(vaultId))
    ..orderBy([(r) => OrderingTerm.asc(r.createdAt)]);

  Stream<List<CategoryRuleRow>> watchForVault(String vaultId) =>
      _forVault(vaultId).watch();

  Future<List<CategoryRuleRow>> allForVault(String vaultId) =>
      _forVault(vaultId).get();

  Future<void> upsert(CategoryRulesCompanion row) =>
      into(categoryRules).insertOnConflictUpdate(row);

  Future<void> deleteById(String id) =>
      (delete(categoryRules)..where((r) => r.id.equals(id))).go();
}
