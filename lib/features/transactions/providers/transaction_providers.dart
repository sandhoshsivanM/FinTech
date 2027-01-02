import 'dart:async';

import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/services/notification_sync_service.dart';
import '../../../core/di/data_providers.dart';
import 'package:khazana_domain/entities/transaction.dart';
import 'package:khazana_domain/repositories/transaction_repository.dart';
import '../../accounts/providers/account_providers.dart';
import '../../accounts/services/ledger_writer.dart';
import '../../lending/split_providers.dart';

const _uuid = Uuid();

/// Sealed transaction state (PRD §3C: Loading / Data / Error).
sealed class TransactionState {
  const TransactionState();
}

class TransactionLoading extends TransactionState {
  const TransactionLoading();
}

class TransactionData extends TransactionState {
  const TransactionData(this.transactions);
  final List<Txn> transactions;
}

class TransactionError extends TransactionState {
  const TransactionError(this.message);
  final String message;
}

/// Streams the vault's transactions and exposes CRUD (PRD §3C naming). Every
/// save/delete also maintains the double-entry postings via [LedgerWriter] so
/// the chart of accounts stays in step with the transaction header (PRD §16).
class TransactionNotifier extends StateNotifier<TransactionState> {
  TransactionNotifier(this._repo, this._vaultId,
      {LedgerWriter? ledger,
      void Function()? onWrite,
      Future<bool> Function(String id)? removeLinked})
      : _ledger = ledger,
        _onWrite = onWrite,
        _removeLinked = removeLinked,
        super(const TransactionLoading()) {
    _sub = _repo.watch(_vaultId).listen(
          (txns) => state = TransactionData(txns),
          onError: (Object e) => state = TransactionError(e.toString()),
        );
  }

  final ITransactionRepository _repo;
  final String _vaultId;
  final LedgerWriter? _ledger;
  final void Function()? _onWrite;

  /// Removes whatever else [id] stands for, and says whether it did: a split
  /// bill goes as a whole, and a payment re-recorded as money lent is a
  /// transfer now. Here rather than in the screens, because undoing a captured
  /// payment removes by id too.
  final Future<bool> Function(String id)? _removeLinked;
  late final StreamSubscription<List<Txn>> _sub;

  /// Records a transaction and its postings. Returns the new entry's id.
  ///
  /// [accountId] is the money account it moves; manual entries leave it null
  /// and land on the vault's cash account. Auto-capture passes the account it
  /// matched, plus [source] and [captureId] so Undo can find what it wrote.
  Future<String> add({
    required Decimal amount,
    required TxnType type,
    required String categoryId,
    required DateTime date,
    String? merchant,
    String? note,
    String? categoryName,
    String? attachmentRef,
    String? accountId,
    String? source,
    String? captureId,
  }) async {
    final now = DateTime.now();
    final txn = Txn(
      id: _uuid.v4(),
      vaultId: _vaultId,
      amount: amount,
      type: type,
      categoryId: categoryId,
      date: date,
      merchant: merchant,
      note: note,
      createdAt: now,
      accountId: accountId ?? _ledger?.defaultCashId,
      attachmentRef: attachmentRef,
      source: source,
      captureId: captureId,
    );
    await _repo.save(txn);
    await _ledger?.writeEntry(txn, categoryName: categoryName);
    _onWrite?.call();
    return txn.id;
  }

  Future<void> update(Txn txn, {String? categoryName}) async {
    await _repo.save(txn);
    await _ledger?.writeEntry(txn, categoryName: categoryName);
    _onWrite?.call();
  }

  Future<void> remove(String id) async {
    if (!(await _removeLinked?.call(id) ?? false)) {
      await _ledger?.deleteEntry(id);
      await _repo.delete(id);
    }
    _onWrite?.call();
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

final transactionListProvider =
    StateNotifierProvider<TransactionNotifier, TransactionState>((ref) {
  final repo = ref.watch(transactionRepositoryProvider);
  final vaultId = ref.watch(currentVaultIdProvider);
  return TransactionNotifier(repo, vaultId,
      ledger: ref.watch(ledgerWriterProvider),
      removeLinked: (id) => ref.read(splitActionsProvider).removeLinked(id),
      // The evening digest quotes today's spending; keep it current.
      onWrite: ref.reconcileNotifications);
});
