import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khazana_domain/entities/account.dart';
import 'package:khazana_domain/entities/transaction.dart';
import 'package:khazana_domain/entities/transfer.dart';
import 'package:uuid/uuid.dart';

import '../../../core/di/data_providers.dart';
import '../../../core/utils/money_format.dart';
import '../../../data/database/app_database.dart';
import '../services/ledger_writer.dart';
import 'account_providers.dart';

const _uuid = Uuid();

/// Transfers between your own accounts, newest first. The twin of the web's
/// `transfers` store.
final transferListProvider = StreamProvider<List<Transfer>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.transferDao
      .watchForVault(ref.watch(currentVaultIdProvider))
      .map((rows) => [for (final r in rows) transferFromRow(r)]);
});

Transfer transferFromRow(TransferRow r) => Transfer(
  id: r.id,
  vaultId: r.vaultId,
  amount: r.amount,
  fromAccountId: r.fromAccountId,
  toAccountId: r.toAccountId,
  date: DateTime.fromMillisecondsSinceEpoch(r.date),
  note: r.note,
  createdAt: DateTime.fromMillisecondsSinceEpoch(r.createdAt),
  updatedAt: r.updatedAt == null
      ? null
      : DateTime.fromMillisecondsSinceEpoch(r.updatedAt!),
  cleared: r.cleared,
  splitBillId: r.splitBillId,
);

final transferActionsProvider = Provider<TransferActions>(
  (ref) => TransferActions(ref),
);

/// Why a transfer cannot be saved, in words for the form.
class TransferInvalid implements Exception {
  const TransferInvalid(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Saves and deletes transfers together with their two postings, so account
/// balances move in the same write. Nothing here touches transactions:
/// budgets, reports and the health score never see a transfer.
class TransferActions {
  TransferActions(this._ref);
  final Ref _ref;

  /// Records a new transfer, or corrects [editing] in place (same id, so its
  /// postings are replaced rather than added). Returns the transfer's id.
  ///
  /// [replacing] is a transaction this turns out to be: an "expense" that was
  /// money lent, or "income" that was a friend paying you back. The transfer
  /// takes over its id, so undoing the bank alert that created it still finds
  /// the entry, and the transaction goes in the same write.
  ///
  /// [splitBillId] marks it as one person's share of that bill.
  Future<String> save({
    required Decimal amount,
    required String fromAccountId,
    required String toAccountId,
    required DateTime date,
    String? note,
    Transfer? editing,
    Txn? replacing,
    String? splitBillId,
  }) async {
    validate(amount, fromAccountId, toAccountId);
    final db = _ref.read(databaseProvider);
    final vaultId = _ref.read(currentVaultIdProvider);
    await _ensureCash(vaultId, [fromAccountId, toAccountId]);
    await _checkOwed(vaultId, amount, fromAccountId, editing);

    final now = DateTime.now();
    final trimmed = note?.trim();
    final t = Transfer(
      id: editing?.id ?? replacing?.id ?? _uuid.v4(),
      vaultId: vaultId,
      amount: amount,
      fromAccountId: fromAccountId,
      toAccountId: toAccountId,
      date: date,
      note: trimmed == null || trimmed.isEmpty ? null : trimmed,
      createdAt: editing?.createdAt ?? now,
      updatedAt: editing == null ? null : now,
      cleared: editing?.cleared ?? false,
      splitBillId: splitBillId ?? editing?.splitBillId,
    );
    await db.transaction(() async {
      if (replacing != null) {
        await _ref.read(transactionRepositoryProvider).delete(replacing.id);
      }
      await db.transferDao.upsert(
        TransfersCompanion.insert(
          id: t.id,
          vaultId: t.vaultId,
          amount: t.amount,
          fromAccountId: t.fromAccountId,
          toAccountId: t.toAccountId,
          date: t.date.millisecondsSinceEpoch,
          note: Value(t.note),
          createdAt: t.createdAt.millisecondsSinceEpoch,
          updatedAt: Value(t.updatedAt?.millisecondsSinceEpoch),
          cleared: Value(t.cleared),
          splitBillId: Value(t.splitBillId),
        ),
      );
      await _ref
          .read(postingRepositoryProvider)
          .replaceForEntry(
            t.id,
            _ref.read(accountLedgerProvider).postingsForTransfer(t),
          );
    });
    return t.id;
  }

  /// Throws [TransferInvalid] when the transfer cannot be saved.
  static void validate(
    Decimal amount,
    String fromAccountId,
    String toAccountId,
  ) {
    if (amount <= Decimal.zero) {
      throw const TransferInvalid('Enter an amount above zero.');
    }
    if (fromAccountId == toAccountId) {
      throw const TransferInvalid('Pick two different accounts.');
    }
  }

  /// A person cannot pay back more than they owe: the extra would leave their
  /// balance below zero, which reads as you owing them.
  Future<void> _checkOwed(
    String vaultId,
    Decimal amount,
    String fromAccountId,
    Transfer? editing,
  ) async {
    final accounts = await _ref.read(accountRepositoryProvider).getAll(vaultId);
    final person = accounts
        .where((a) => a.id == fromAccountId && a.isPerson)
        .firstOrNull;
    if (person == null) return;
    final postings = await _ref.read(postingRepositoryProvider).getAll(vaultId);
    final owed =
        _ref.read(accountLedgerProvider).accountBalances(
          [person],
          [
            for (final p in postings)
              if (p.accountId == person.id && p.entryId != editing?.id) p,
          ],
        )[person.id] ??
        Decimal.zero;
    if (amount > owed) {
      throw TransferInvalid(
        owed <= Decimal.zero
            ? '${person.name} does not owe you anything.'
            : '${person.name} owes you ${Money.format(owed)}. Enter that much or less.',
      );
    }
  }

  Future<void> delete(String id) async {
    final db = _ref.read(databaseProvider);
    await db.transaction(() async {
      await db.transferDao.deleteById(id);
      await _ref.read(postingRepositoryProvider).deleteForEntry(id);
    });
  }

  /// The default Cash account is created lazily by the first transaction. A
  /// transfer can be the first entry, so it makes sure Cash exists too.
  Future<void> _ensureCash(String vaultId, List<String> ids) async {
    final cash = LedgerWriter.cashId(vaultId);
    if (!ids.contains(cash)) return;
    final repo = _ref.read(accountRepositoryProvider);
    final existing = await repo.getAll(vaultId);
    if (existing.any((a) => a.id == cash)) return;
    await repo.save(
      Account(
        id: cash,
        vaultId: vaultId,
        name: 'Cash',
        type: AccountType.asset,
        subtype: 'cash',
      ),
    );
  }
}
