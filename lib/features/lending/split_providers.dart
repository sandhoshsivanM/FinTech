import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khazana_domain/entities/account.dart';
import 'package:khazana_domain/entities/transaction.dart';
import 'package:khazana_domain/services/capture_router.dart' show LedgerMovement;
import 'package:uuid/uuid.dart';

import '../../core/di/data_providers.dart';
import '../../core/services/notification_sync_service.dart';
import '../../data/database/app_database.dart';
import '../accounts/providers/account_providers.dart';
import '../accounts/providers/transfer_providers.dart';
import '../accounts/services/ledger_writer.dart';

const _uuid = Uuid();

/// A bill you paid in full and split with friends.
class SplitBill {
  const SplitBill({
    required this.id,
    required this.title,
    required this.amount,
    required this.accountId,
    required this.txnId,
    required this.date,
    required this.createdAt,
  });

  factory SplitBill.fromRow(SplitBillRow r) => SplitBill(
    id: r.id,
    title: r.title,
    amount: r.amount,
    accountId: r.accountId,
    txnId: r.txnId,
    date: DateTime.fromMillisecondsSinceEpoch(r.date),
    createdAt: DateTime.fromMillisecondsSinceEpoch(r.createdAt),
  );

  final String id;
  final String title;
  final Decimal amount;
  final String accountId;
  final String txnId;
  final DateTime date;
  final DateTime createdAt;
}

/// Split bills, newest first.
final splitBillListProvider = StreamProvider<List<SplitBill>>((ref) {
  return ref
      .watch(databaseProvider)
      .splitBillDao
      .watchForVault(ref.watch(currentVaultIdProvider))
      .map((rows) => [for (final r in rows) SplitBill.fromRow(r)]);
});

/// One person you lend to, with what they owe now.
typedef PersonBalance = ({Account account, Decimal balance});

/// Everyone you lend to who is not archived: those who owe you first, largest
/// first, then the settled ones by name. Null while loading.
final peopleProvider = Provider<List<PersonBalance>?>((ref) {
  final accounts = ref.watch(accountListProvider).valueOrNull;
  final postings = ref.watch(postingListProvider).valueOrNull;
  if (accounts == null || postings == null) return null;
  final balances = ref
      .watch(accountLedgerProvider)
      .accountBalances(accounts, postings);
  return [
    for (final a in accounts)
      if (a.isPerson && !a.archived)
        (account: a, balance: balances[a.id] ?? Decimal.zero),
  ]..sort((a, b) {
    final c = b.balance.compareTo(a.balance);
    return c != 0 ? c : a.account.name.compareTo(b.account.name);
  });
});

/// The total still to get back, across everyone.
final toGetBackProvider = Provider<Decimal>((ref) {
  final accounts = ref.watch(accountListProvider).valueOrNull;
  final postings = ref.watch(postingListProvider).valueOrNull;
  if (accounts == null || postings == null) return Decimal.zero;
  return ref
      .watch(accountLedgerProvider)
      .receivables(accounts, postings)
      .fold(Decimal.zero, (s, r) => s + r.balance);
});

/// Why a bill cannot be saved, in words for the form.
class SplitInvalid implements Exception {
  const SplitInvalid(this.message);
  final String message;
  @override
  String toString() => message;
}

final splitActionsProvider = Provider<SplitActions>((ref) => SplitActions(ref));

/// Saves and deletes a split bill together with everything it is made of: your
/// own share as an ordinary expense, and one transfer to each friend, which is
/// what they owe you. All in one database write, so a bill is never half there.
class SplitActions {
  SplitActions(this._ref);
  final Ref _ref;

  /// Adds a person to lend to and returns their account id. An existing person
  /// with the same name is reused, and brought back if they were archived.
  Future<String> addPerson(String name) async {
    final label = name.trim();
    final vaultId = _ref.read(currentVaultIdProvider);
    final repo = _ref.read(accountRepositoryProvider);
    final same = (await repo.getAll(vaultId))
        .where(
          (a) => a.isPerson && a.name.toLowerCase() == label.toLowerCase(),
        )
        .firstOrNull;
    if (same != null) {
      if (same.archived) await repo.save(same.copyWith(archived: false));
      return same.id;
    }
    final id = 'acct-${_uuid.v4()}';
    await repo.save(
      Account(
        id: id,
        vaultId: vaultId,
        name: label,
        type: AccountType.asset,
        subtype: 'receivable',
      ),
    );
    return id;
  }

  /// Records a bill, or corrects [editing] in place.
  ///
  /// [shares] is what each friend owes, by person account id; [myShare] is
  /// yours, and zero when you only paid. Together they must be exactly
  /// [amount]. [from] is an expense already in the ledger that turns out to
  /// have been shared: it becomes your share, keeping its receipt and its link
  /// to the bank alert.
  Future<String> save({
    required String title,
    required Decimal amount,
    required DateTime date,
    required String accountId,
    required Decimal myShare,
    required Map<String, Decimal> shares,
    String? categoryId,
    SplitBill? editing,
    Txn? from,
  }) async {
    validate(
      title: title,
      amount: amount,
      myShare: myShare,
      shares: shares,
      categoryId: categoryId,
    );
    final db = _ref.read(databaseProvider);
    final vaultId = _ref.read(currentVaultIdProvider);
    final txns = _ref.read(transactionRepositoryProvider);
    final postings = _ref.read(postingRepositoryProvider);
    final writer = _ref.read(ledgerWriterProvider);
    final transfers = _ref.read(transferActionsProvider);

    final now = DateTime.now();
    final billId = editing?.id ?? _uuid.v4();
    final txnId = editing?.txnId ?? from?.id ?? _uuid.v4();
    final label = title.trim();

    await db.transaction(() async {
      final mine = await txns.getById(txnId) ?? from;
      if (myShare > Decimal.zero) {
        final category = await _ref
            .read(categoryRepositoryProvider)
            .getById(categoryId!);
        final txn = Txn(
          id: txnId,
          vaultId: vaultId,
          amount: myShare,
          type: TxnType.expense,
          categoryId: categoryId,
          date: date,
          merchant: label,
          note: mine?.note,
          createdAt: mine?.createdAt ?? now,
          accountId: accountId,
          attachmentRef: mine?.attachmentRef,
          source: mine?.source,
          captureId: mine?.captureId,
        );
        await txns.save(txn);
        await writer.writeEntry(txn, categoryName: category?.name);
      } else {
        await postings.deleteForEntry(txnId);
        await txns.delete(txnId);
      }

      // Keep each friend's entry (and its id) across an edit; drop the ones no
      // longer on the bill.
      final existing = {
        for (final r in await db.splitBillDao.sharesOf(billId))
          r.toAccountId: transferFromRow(r),
      };
      for (final gone in existing.entries) {
        if (!shares.containsKey(gone.key)) await transfers.delete(gone.value.id);
      }
      for (final s in shares.entries) {
        await transfers.save(
          amount: s.value,
          fromAccountId: accountId,
          toAccountId: s.key,
          date: date,
          note: label,
          editing: existing[s.key],
          splitBillId: billId,
        );
      }

      await db.splitBillDao.upsert(
        SplitBillsCompanion.insert(
          id: billId,
          vaultId: vaultId,
          title: label,
          amount: amount,
          accountId: accountId,
          txnId: txnId,
          date: date.millisecondsSinceEpoch,
          createdAt: (editing?.createdAt ?? now).millisecondsSinceEpoch,
          updatedAt: Value(
            editing == null ? null : now.millisecondsSinceEpoch,
          ),
        ),
      );
    });
    _ref.reconcileNotifications();
    return billId;
  }

  /// Throws [SplitInvalid] when the bill does not add up.
  static void validate({
    required String title,
    required Decimal amount,
    required Decimal myShare,
    required Map<String, Decimal> shares,
    String? categoryId,
  }) {
    if (title.trim().isEmpty) throw const SplitInvalid('Say what it was for.');
    if (amount <= Decimal.zero) {
      throw const SplitInvalid('Enter an amount above zero.');
    }
    if (shares.isEmpty) {
      throw const SplitInvalid('Add at least one friend to split with.');
    }
    final all = [amount, myShare, ...shares.values];
    if (all.any((v) => v.scale > 2)) {
      throw const SplitInvalid('Use at most two decimal places.');
    }
    if (myShare < Decimal.zero || shares.values.any((v) => v <= Decimal.zero)) {
      throw const SplitInvalid('Every friend on the bill needs a share.');
    }
    if (shares.values.fold(myShare, (s, v) => s + v) != amount) {
      throw const SplitInvalid('The shares do not add up to the bill.');
    }
    if (myShare > Decimal.zero && categoryId == null) {
      throw const SplitInvalid('Pick a category for your share.');
    }
  }

  /// Deletes the bill, your share and what every friend owed for it.
  Future<void> delete(String billId, String txnId) async {
    final db = _ref.read(databaseProvider);
    await db.transaction(() async {
      for (final s in await db.splitBillDao.sharesOf(billId)) {
        await _ref.read(transferActionsProvider).delete(s.id);
      }
      await _ref.read(postingRepositoryProvider).deleteForEntry(txnId);
      await _ref.read(transactionRepositoryProvider).delete(txnId);
      await db.splitBillDao.deleteById(billId);
    });
    _ref.reconcileNotifications();
  }

  /// Removes what transaction [id] has become: the whole bill when it is your
  /// share of one, or the loan it was re-recorded as. False when it is an
  /// ordinary transaction and the caller should delete it.
  Future<bool> removeLinked(String id) async {
    final db = _ref.read(databaseProvider);
    final bill = await db.splitBillDao.byTxn(id);
    if (bill != null) {
      await delete(bill.id, bill.txnId);
      return true;
    }
    if (await db.transferDao.byId(id) != null) {
      await _ref.read(transferActionsProvider).delete(id);
      return true;
    }
    return false;
  }

  /// Bills and transfers between [from] and [to], as their bank alerts would
  /// read. A friend's share is left out: the bank saw the whole bill, which is
  /// listed instead.
  Future<List<LedgerMovement>> movements(DateTime from, DateTime to) async {
    final db = _ref.read(databaseProvider);
    final vaultId = _ref.read(currentVaultIdProvider);
    final (a, b) = (from.millisecondsSinceEpoch, to.millisecondsSinceEpoch);
    final bills = await db.splitBillDao.between(vaultId, a, b);
    final transfers = await db.transferDao.between(vaultId, a, b);
    final people = {
      for (final p in await _ref.read(accountRepositoryProvider).getAll(vaultId))
        if (p.isPerson) p.id,
    };
    DateTime at(int ms) => DateTime.fromMillisecondsSinceEpoch(ms);
    return [
      for (final r in bills)
        LedgerMovement(r.amount, TxnType.expense, at(r.date)),
      for (final t in transfers)
        if (t.splitBillId == null) ...[
          if (!people.contains(t.fromAccountId))
            LedgerMovement(t.amount, TxnType.expense, at(t.date)),
          if (!people.contains(t.toAccountId))
            LedgerMovement(t.amount, TxnType.income, at(t.date)),
        ],
    ];
  }
}

/// The cash account's id when nothing else was picked.
String accountOrCash(WidgetRef ref, String? picked) =>
    picked ?? LedgerWriter.cashId(ref.read(currentVaultIdProvider));
