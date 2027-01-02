import 'package:drift/drift.dart';

import '../models/tables.dart';
import 'app_database.dart';

part 'split_bill_dao.g.dart';

/// Bills split with friends (schema v15), newest first.
@DriftAccessor(tables: [SplitBills, Transfers])
class SplitBillDao extends DatabaseAccessor<AppDatabase>
    with _$SplitBillDaoMixin {
  SplitBillDao(super.db);

  Stream<List<SplitBillRow>> watchForVault(String vaultId) =>
      (select(splitBills)
            ..where((b) => b.vaultId.equals(vaultId))
            ..orderBy([
              (b) => OrderingTerm.desc(b.date),
              (b) => OrderingTerm.desc(b.createdAt),
            ]))
          .watch();

  Future<List<SplitBillRow>> between(String vaultId, int from, int to) =>
      (select(splitBills)..where(
            (b) => b.vaultId.equals(vaultId) & b.date.isBetweenValues(from, to),
          ))
          .get();

  /// The bill whose own share is transaction [txnId], if it is part of one.
  Future<SplitBillRow?> byTxn(String txnId) => (select(
    splitBills,
  )..where((b) => b.txnId.equals(txnId))).getSingleOrNull();

  /// The friends' shares of a bill.
  Future<List<TransferRow>> sharesOf(String billId) =>
      (select(transfers)
            ..where((t) => t.splitBillId.equals(billId))
            ..orderBy([(t) => OrderingTerm.asc(t.rowId)]))
          .get();

  Future<void> upsert(SplitBillsCompanion row) =>
      into(splitBills).insertOnConflictUpdate(row);

  Future<void> deleteById(String id) =>
      (delete(splitBills)..where((b) => b.id.equals(id))).go();
}
