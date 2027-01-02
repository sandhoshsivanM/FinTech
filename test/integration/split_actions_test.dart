import 'package:decimal/decimal.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khazana/core/di/data_providers.dart';
import 'package:khazana/data/database/app_database.dart';
import 'package:khazana/features/accounts/providers/account_providers.dart';
import 'package:khazana/features/accounts/providers/transfer_providers.dart';
import 'package:khazana/features/capture/providers/capture_providers.dart';
import 'package:khazana/features/capture/services/capture_channel.dart';
import 'package:khazana/features/capture/services/capture_pipeline.dart';
import 'package:khazana/features/lending/split_providers.dart';
import 'package:khazana/features/transactions/providers/transaction_providers.dart';
import 'package:khazana_domain/entities/account.dart';
import 'package:khazana_domain/entities/category.dart';
import 'package:khazana_domain/entities/pending_capture.dart';
import 'package:khazana_domain/repositories/pending_capture_repository.dart';
import 'package:khazana_domain/entities/transaction.dart';
import 'package:khazana_domain/services/split.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Money lent and bills split, against a real database: every balance moves
/// together, only your own share is spending, and nothing is left half done.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;
  late ProviderContainer c;
  late String ravi, priya;
  const vault = 'v1';
  final day = DateTime(2027, 1, 2);
  Decimal d(String s) => Decimal.parse(s);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    c = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWith((ref) async => db),
        currentVaultIdProvider.overrideWithValue(vault),
      ],
    );
    await c.read(appDatabaseProvider.future);
    await c.read(accountRepositoryProvider).save(
      Account(
        id: 'bank',
        vaultId: vault,
        name: 'HDFC',
        type: AccountType.asset,
        subtype: 'bank',
        openingBalance: d('10000'),
      ),
    );
    await c
        .read(categoryRepositoryProvider)
        .save(const Category(id: 'food', vaultId: vault, name: 'Food'));
    final split = c.read(splitActionsProvider);
    ravi = await split.addPerson('Ravi');
    priya = await split.addPerson('Priya');
  });
  tearDown(() async {
    c.dispose();
    await db.close();
  });

  Future<Decimal> balance(String id) async {
    final accounts = await c.read(accountRepositoryProvider).getAll(vault);
    final postings = await c.read(postingRepositoryProvider).getAll(vault);
    final ledger = c.read(accountLedgerProvider);
    expect(ledger.allEntriesBalanced(postings), isTrue);
    return ledger.accountBalances(accounts, postings)[id] ?? Decimal.zero;
  }

  Future<Decimal> netWorth() async => c
      .read(accountLedgerProvider)
      .netWorthFromAccounts(
        await c.read(accountRepositoryProvider).getAll(vault),
        await c.read(postingRepositoryProvider).getAll(vault),
      );

  Future<List<Txn>> txns() => c.read(transactionRepositoryProvider).getAll(vault);

  Future<String> dinner({
    String total = '3000',
    String mine = '1000',
    Map<String, String>? shares,
    SplitBill? editing,
    Txn? from,
  }) => c.read(splitActionsProvider).save(
    title: 'Dinner',
    amount: d(total),
    date: day,
    accountId: 'bank',
    myShare: d(mine),
    shares: {
      for (final e in (shares ?? {ravi: '1000', priya: '1000'}).entries)
        e.key: d(e.value),
    },
    categoryId: 'food',
    editing: editing,
    from: from,
  );

  Future<SplitBill> bill() async =>
      SplitBill.fromRow((await db.select(db.splitBills).get()).single);

  Future<void> gotBack(String person, String amount) => c
      .read(transferActionsProvider)
      .save(
        amount: d(amount),
        fromAccountId: person,
        toAccountId: 'bank',
        date: day,
      );

  test('the bank pays the whole bill and only my share is spending', () async {
    await dinner();
    expect(await balance('bank'), d('7000'));
    expect(await balance(ravi), d('1000'));
    expect(await balance(priya), d('1000'));
    expect((await txns()).single.amount, d('1000'));
    // ₹1,000 eaten; the other ₹2,000 is still mine.
    expect(await netWorth(), d('9000'));
  });

  test('₹100 split three ways adds up to the paisa', () async {
    final shares = splitShares(
      SplitExpense(
        id: 'x',
        paidBy: 'me',
        amount: '100',
        rule: EqualSplit(['me', ravi, priya]),
      ),
      ['me', ravi, priya],
    )!;
    await dinner(
      total: '100',
      mine: shares['me']!,
      shares: {ravi: shares[ravi]!, priya: shares[priya]!},
    );
    expect(await balance('bank'), d('9900'));
    expect(
      (await txns()).single.amount + await balance(ravi) + await balance(priya),
      d('100'),
    );
  });

  test('part payments come off what the friend owes, and are not income', () async {
    await dinner();
    final before = await netWorth();
    await gotBack(ravi, '400');
    expect(await balance(ravi), d('600'));
    expect(await balance('bank'), d('7400'));
    expect(await netWorth(), before);
    expect((await txns()).where((t) => t.type == TxnType.income), isEmpty);
  });

  test('a friend cannot pay back more than they owe', () async {
    await dinner();
    await expectLater(
      gotBack(ravi, '1000.01'),
      throwsA(isA<TransferInvalid>()),
    );
    await gotBack(ravi, '1000');
    await expectLater(gotBack(ravi, '1'), throwsA(isA<TransferInvalid>()));
    expect(await balance(ravi), Decimal.zero);
  });

  test('correcting a repayment measures it against the rest, not itself', () async {
    await dinner();
    await gotBack(ravi, '1000');
    final row = (await db.transferDao.allForVault(vault))
        .singleWhere((t) => t.fromAccountId == ravi);
    await c.read(transferActionsProvider).save(
      amount: d('900'),
      fromAccountId: ravi,
      toAccountId: 'bank',
      date: day,
      editing: transferFromRow(row),
    );
    expect(await balance(ravi), d('100'));
  });

  test('editing a bill replaces its parts and keeps their ids', () async {
    await dinner();
    final b = await bill();
    final raviEntry = (await db.splitBillDao.sharesOf(b.id))
        .singleWhere((t) => t.toAccountId == ravi)
        .id;
    await dinner(total: '2400', mine: '1200', shares: {ravi: '1200'}, editing: b);
    expect(await balance('bank'), d('7600'));
    expect(await balance(ravi), d('1200'));
    expect(await balance(priya), Decimal.zero);
    final shares = await db.splitBillDao.sharesOf(b.id);
    expect(shares.single.id, raviEntry);
    expect((await txns()).single.id, b.txnId);
    expect((await bill()).createdAt, b.createdAt);
  });

  test('a bill I only paid for is no spending at all', () async {
    await dinner(mine: '0', shares: {ravi: '1500', priya: '1500'});
    expect(await txns(), isEmpty);
    expect(await netWorth(), d('10000'));
  });

  test('an expense already recorded becomes my share, keeping its alert', () async {
    final notifier = c.read(transactionListProvider.notifier);
    final id = await notifier.add(
      amount: d('3000'),
      type: TxnType.expense,
      categoryId: 'food',
      date: day,
      accountId: 'bank',
      source: 'sms',
      captureId: 'cap1',
      attachmentRef: 'receipt',
    );
    final t = (await txns()).single;
    await dinner(from: t);
    final mine = (await txns()).single;
    expect(mine.id, id);
    expect(mine.amount, d('1000'));
    expect(mine.captureId, 'cap1');
    expect(mine.attachmentRef, 'receipt');
    expect(await balance('bank'), d('7000'));
  });

  test('deleting my share (or undoing its alert) removes the whole bill', () async {
    await dinner();
    await c
        .read(transactionListProvider.notifier)
        .remove((await txns()).single.id);
    expect(await txns(), isEmpty);
    expect(await db.transferDao.allForVault(vault), isEmpty);
    expect(await db.select(db.splitBills).get(), isEmpty);
    expect(await balance('bank'), d('10000'));
    expect(await balance(ravi), Decimal.zero);
  });

  test('an expense that was a loan becomes one, and can still be undone', () async {
    final notifier = c.read(transactionListProvider.notifier);
    final id = await notifier.add(
      amount: d('2700'),
      type: TxnType.expense,
      categoryId: 'food',
      date: day,
      accountId: 'bank',
    );
    await c.read(transferActionsProvider).save(
      amount: d('2700'),
      fromAccountId: 'bank',
      toAccountId: ravi,
      date: day,
      replacing: (await txns()).single,
    );
    expect(await txns(), isEmpty);
    expect(await balance(ravi), d('2700'));
    expect(await balance('bank'), d('7300'));
    await notifier.remove(id);
    expect(await balance(ravi), Decimal.zero);
    expect(await balance('bank'), d('10000'));
  });

  test('a bill that does not add up writes nothing', () async {
    await expectLater(dinner(mine: '999'), throwsA(isA<SplitInvalid>()));
    await expectLater(dinner(shares: {}), throwsA(isA<SplitInvalid>()));
    await expectLater(
      dinner(mine: '2000', shares: {ravi: '1000', priya: '0'}),
      throwsA(isA<SplitInvalid>()),
    );
    expect(await db.select(db.splitBills).get(), isEmpty);
    expect(await txns(), isEmpty);
  });

  test('adding the same name twice gives the same person', () async {
    expect(await c.read(splitActionsProvider).addPerson(' ravi '), ravi);
  });

  group('a bank alert for money already recorded', () {
    // Teach the account and the merchant, so only the duplicate check can hold
    // an alert back.
    Future<IngestOutcome> alert(String verb, String amount) async {
      await db.customStatement('DELETE FROM pending_captures');
      await c.read(captureAccountLinkRepositoryProvider).save(
        CaptureAccountLink(
          id: 'link',
          vaultId: vault,
          profileId: 'hdfc',
          last4: '1234',
          instrument: CaptureInstrument.account,
          accountId: 'bank',
          createdAt: day,
        ),
      );
      await c
          .read(merchantAliasRepositoryProvider)
          .learn(vault, 'swiggy@icici', 'food');
      return c.read(capturePipelineProvider).ingest(
        CapturedMessage(
          text: verb == 'out'
              ? 'Sent Rs.$amount from HDFC Bank A/C *1234 to swiggy@icici on 02/01/27. Ref 412345678901.'
              : 'Rs $amount credited to A/c XX1234 on 02-01-27 by UPI. Ref 412345678902',
          sender: 'VM-HDFCBK',
          source: CaptureSource.sms,
          postedAt: DateTime(2027, 1, 2, 20),
        ),
      );
    }

    test('the whole bill, a loan and a repayment are all sent to review', () async {
      await dinner();
      final whole = await alert('out', '3000.00');
      expect(whole.result, IngestResult.queued);
      expect(whole.capture!.reasons, contains(ReviewReason.possibleDuplicate));

      await c.read(transferActionsProvider).save(
        amount: d('2700'),
        fromAccountId: 'bank',
        toAccountId: ravi,
        date: day,
      );
      final loan = await alert('out', '2700.00');
      expect(loan.capture!.reasons, contains(ReviewReason.possibleDuplicate));

      await gotBack(ravi, '400');
      final back = await alert('in', '400.00');
      expect(back.capture!.reasons, contains(ReviewReason.possibleDuplicate));
    });

    test('an unrelated amount is not mistaken for one', () async {
      await dinner();
      final other = await alert('out', '555.00');
      expect(
        other.capture!.reasons,
        isNot(contains(ReviewReason.possibleDuplicate)),
      );
    });
  });
}
