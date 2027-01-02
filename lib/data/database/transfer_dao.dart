import 'package:drift/drift.dart';

import '../models/tables.dart';
import 'app_database.dart';

part 'transfer_dao.g.dart';

/// Transfers between your own accounts (schema v14). Newest first, as the
/// ledger lists them.
@DriftAccessor(tables: [Transfers])
class TransferDao extends DatabaseAccessor<AppDatabase>
    with _$TransferDaoMixin {
  TransferDao(super.db);

  SimpleSelectStatement<$TransfersTable, TransferRow> _forVault(
    String vaultId,
  ) => select(transfers)
    ..where((t) => t.vaultId.equals(vaultId))
    ..orderBy([
      (t) => OrderingTerm.desc(t.date),
      (t) => OrderingTerm.desc(t.createdAt),
    ]);

  Stream<List<TransferRow>> watchForVault(String vaultId) =>
      _forVault(vaultId).watch();

  Future<List<TransferRow>> allForVault(String vaultId) =>
      _forVault(vaultId).get();

  Future<List<TransferRow>> between(String vaultId, int from, int to) =>
      (_forVault(vaultId)..where((t) => t.date.isBetweenValues(from, to)))
          .get();

  Future<TransferRow?> byId(String id) =>
      (select(transfers)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<void> upsert(TransfersCompanion row) =>
      into(transfers).insertOnConflictUpdate(row);

  Future<void> deleteById(String id) =>
      (delete(transfers)..where((t) => t.id.equals(id))).go();
}
