import 'package:decimal/decimal.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khazana/core/di/data_providers.dart';
import 'package:khazana/data/database/app_database.dart';
import 'package:khazana/features/accounts/providers/account_providers.dart';
import 'package:khazana/features/accounts/providers/transfer_providers.dart';
import 'package:khazana/features/accounts/services/ledger_writer.dart';
import 'package:khazana_domain/entities/account.dart';

/// Saving, correcting and deleting a transfer keeps its two postings in step,
/// and never writes a transaction.
void main() {
  late AppDatabase db;
  late ProviderContainer c;
  const vault = 'v1';
  final cash = LedgerWriter.cashId(vault);
  Decimal d(String s) => Decimal.parse(s);

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    c = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWith((ref) async => db),
        currentVaultIdProvider.overrideWithValue(vault),
      ],
    );
    await c.read(appDatabaseProvider.future);
    await c
        .read(accountRepositoryProvider)
        .save(
          Account(
            id: 'bank',
            vaultId: vault,
            name: 'HDFC',
            type: AccountType.asset,
            subtype: 'bank',
          ),
        );
  });
  tearDown(() async {
    c.dispose();
    await db.close();
  });

  Future<Map<String, Decimal>> balances() async {
    final accounts = await c.read(accountRepositoryProvider).getAll(vault);
    final postings = await c.read(postingRepositoryProvider).getAll(vault);
    return {
      for (final e
          in c
              .read(accountLedgerProvider)
              .accountBalances(accounts, postings)
              .entries)
        e.key: e.value,
    };
  }

  test('a transfer to Cash creates Cash and moves both balances', () async {
    final id = await c
        .read(transferActionsProvider)
        .save(
          amount: d('2000'),
          fromAccountId: 'bank',
          toAccountId: cash,
          date: DateTime(2026, 12, 24),
          note: '  ATM  ',
        );
    final b = await balances();
    expect(b['bank'], d('-2000'));
    expect(b[cash], d('2000'));
    final row = (await db.transferDao.allForVault(vault)).single;
    expect(row.id, id);
    expect(row.note, 'ATM');
    expect(
      await db.select(db.transactions).get(),
      isEmpty,
      reason: 'a transfer must never be a transaction',
    );
  });

  test(
    'correcting the amount replaces the postings, not adds to them',
    () async {
      final actions = c.read(transferActionsProvider);
      await actions.save(
        amount: d('2000'),
        fromAccountId: 'bank',
        toAccountId: cash,
        date: DateTime(2026, 12, 24),
      );
      final saved = transferFromRow(
        (await db.transferDao.allForVault(vault)).single,
      );
      await actions.save(
        amount: d('500'),
        fromAccountId: 'bank',
        toAccountId: cash,
        date: saved.date,
        editing: saved,
      );
      final b = await balances();
      expect(b['bank'], d('-500'));
      expect(b[cash], d('500'));
      final after = (await db.transferDao.allForVault(vault)).single;
      expect(after.updatedAt, isNotNull);
      expect(after.createdAt, saved.createdAt.millisecondsSinceEpoch);
    },
  );

  test('deleting removes the transfer and puts both balances back', () async {
    final actions = c.read(transferActionsProvider);
    final id = await actions.save(
      amount: d('2000'),
      fromAccountId: 'bank',
      toAccountId: cash,
      date: DateTime(2026, 12, 24),
    );
    await actions.delete(id);
    expect(await db.transferDao.allForVault(vault), isEmpty);
    expect(await c.read(postingRepositoryProvider).getAll(vault), isEmpty);
  });

  test('the same account on both sides, or no amount, is refused', () async {
    final actions = c.read(transferActionsProvider);
    await expectLater(
      actions.save(
        amount: d('10'),
        fromAccountId: 'bank',
        toAccountId: 'bank',
        date: DateTime(2026),
      ),
      throwsA(isA<TransferInvalid>()),
    );
    await expectLater(
      actions.save(
        amount: Decimal.zero,
        fromAccountId: 'bank',
        toAccountId: cash,
        date: DateTime(2026),
      ),
      throwsA(isA<TransferInvalid>()),
    );
    expect(await db.transferDao.allForVault(vault), isEmpty);
  });
}
