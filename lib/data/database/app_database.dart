import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart';
import 'package:meta/meta.dart';

import '../models/tables.dart';
import 'account_dao.dart';
import 'budget_dao.dart';
import 'category_rule_dao.dart';
import 'category_dao.dart';
import 'converters.dart';
import 'fingerprint_dao.dart';
import 'fx_rate_dao.dart';
import 'goal_dao.dart';
import 'insurance_dao.dart';
import 'liability_dao.dart';
import 'merchant_alias_dao.dart';
import 'notification_delivery_dao.dart';
import 'pending_capture_dao.dart';
import 'portfolio_dao.dart';
import 'posting_dao.dart';
import 'recurring_dao.dart';
import 'sip_dao.dart';
import 'snapshot_dao.dart';
import 'split_bill_dao.dart';
import 'transaction_dao.dart';
import 'transfer_dao.dart';
import 'vault_executor.dart';

part 'app_database.g.dart';

/// The encrypted application database (PRD §2: Drift + SQLCipher AES-256).
///
/// The 32-byte vault key is supplied via `PRAGMA key` in the open setup
/// callback — see `openEncrypted`. A probe query immediately follows so an
/// incorrect key fails fast (PRD §16 encryption-at-rest, hard CI gate).
@DriftDatabase(
  tables: [
    Categories,
    Transactions,
    Budgets,
    MerchantAliases,
    Holdings,
    Liabilities,
    Goals,
    GoalContributions,
    RecurringRules,
    FxRates,
    TransactionFingerprints,
    Insurances,
    NetWorthSnapshots,
    Accounts,
    Postings,
    PendingCaptures,
    CaptureAccountLinks,
    Instruments,
    Trades,
    InstrumentPrices,
    Dividends,
    FundHoldings,
    BenchmarkSeries,
    NotificationDeliveries,
    AllocationTargets,
    SipPlans,
    SipInstalments,
    CategoryRules,
    Transfers,
    SplitBills,
  ],
  daos: [
    TransactionDao,
    CategoryDao,
    BudgetDao,
    MerchantAliasDao,
    LiabilityDao,
    FingerprintDao,
    FxRateDao,
    GoalDao,
    RecurringDao,
    InsuranceDao,
    SnapshotDao,
    AccountDao,
    PostingDao,
    PendingCaptureDao,
    NotificationDeliveryDao,
    PortfolioDao,
    SipDao,
    CategoryRuleDao,
    TransferDao,
    SplitBillDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// General constructor (also used by tests with an in-memory executor).
  AppDatabase(super.e);

  /// Opens (or creates) the encrypted database file at [path] using [key].
  factory AppDatabase.encrypted({
    required Uint8List key,
    required String path,
  }) {
    return AppDatabase(openVaultExecutor(key, path));
  }

  @override
  int get schemaVersion => 15;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _createFtsObjects();
          await _createCaptureIndexes();
        },
        onUpgrade: (m, from, to) async {
          // v2: insurance policies + daily net-worth snapshots.
          if (from < 2) {
            await m.createTable(insurances);
            await m.createTable(netWorthSnapshots);
          }
          // v3: double-entry accounting + receipt attachments + auto-capture.
          if (from < 3) {
            await _migrateToDoubleEntry(m);
          }
          // v4: lot-level portfolio model (cost basis, prices, sectors).
          if (from < 4) {
            await _migrateToLotLevelPortfolio(m);
          }
          // v5: the health score's daily history. Both columns are nullable and
          // start null — back-dating a score for days the app was not
          // computing one would invent history.
          if (from < 5) {
            await m.addColumn(netWorthSnapshots, netWorthSnapshots.healthScore);
            await m.addColumn(
                netWorthSnapshots, netWorthSnapshots.healthTrackedWeight);
          }
          // v6: the notification delivery log, so the cooldown survives a
          // restart. Purely additive and empty on creation — nothing existing is
          // read, rewritten or reinterpreted, which makes this the cheapest
          // migration in the ladder.
          if (from < 6) {
            await m.createTable(notificationDeliveries);
          }
          // v7: automatic capture — routing state on captures, provenance on
          // transactions, and remembered account links. Every column is
          // nullable or defaulted, so existing rows stay valid as they are.
          if (from < 7) {
            await _migrateToAutoCapture(m);
          }
          // v8: which account a recurring rule posts to. Nullable, so existing
          // rules keep landing on cash exactly as they did.
          if (from < 8) {
            final cols = await customSelect(
                    'PRAGMA table_info("${recurringRules.actualTableName}")')
                .get();
            // A trimmed-down legacy file may lack the table altogether; create
            // it whole (it already carries the column) rather than alter it.
            if (cols.isEmpty) {
              await m.createTable(recurringRules);
            } else {
              await _addColumnIfMissing(
                  m, recurringRules, recurringRules.accountId);
            }
          }
          // v9: SIP plans, their instalments and allocation targets. Three new
          // tables, nothing existing touched. Guarded so a vault that somehow
          // already has one (a partially applied upgrade) does not fail here.
          if (from < 9) {
            for (final t in <TableInfo>[allocationTargets, sipPlans, sipInstalments]) {
              final exists = await customSelect(
                "SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = ?",
                variables: [Variable.withString(t.actualTableName)],
              ).getSingleOrNull();
              if (exists == null) await m.createTable(t);
            }
          }
          // v10: need / want / save on categories. Nullable: an existing
          // category keeps reading its default from the name until changed.
          if (from < 10) {
            final cols = await customSelect(
                    'PRAGMA table_info("${categories.actualTableName}")')
                .get();
            // As in v8: a trimmed-down legacy file may lack the table.
            if (cols.isEmpty) {
              await m.createTable(categories);
            } else {
              await _addColumnIfMissing(m, categories, categories.kind);
            }
          }
          // v11: EMI due dates, pay-later loans and card limits on
          // liabilities. Every column is nullable: an existing loan keeps
          // working exactly as before until the user adds a due day.
          if (from < 11) {
            final cols = await customSelect(
                    'PRAGMA table_info("${liabilities.actualTableName}")')
                .get();
            if (cols.isEmpty) {
              await m.createTable(liabilities);
            } else {
              for (final c in <GeneratedColumn>[
                liabilities.creditLimit,
                liabilities.lender,
                liabilities.emiAmount,
                liabilities.dueDay,
                liabilities.instalmentsLeft,
                liabilities.statementDay,
              ]) {
                await _addColumnIfMissing(m, liabilities, c);
              }
            }
          }
          // v12: the user's category rules. Additive, and guarded the same way
          // as v9 so a half-upgraded file does not fail on a second open.
          if (from < 12) {
            final exists = await customSelect(
              "SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = ?",
              variables: [Variable.withString(categoryRules.actualTableName)],
            ).getSingleOrNull();
            if (exists == null) await m.createTable(categoryRules);
          }
          // v13: SIP step-up every N months, and a cap. Nullable columns, so
          // old plans read as "every April, no cap", which is what they were.
          if (from < 13) {
            for (final c in [sipPlans.stepUpEvery, sipPlans.stepUpCap]) {
              await _addColumnIfMissing(m, sipPlans, c);
            }
          }
          // v14: transfers between your own accounts. One new table, nothing
          // existing touched; guarded like v12 so a half-upgraded file does
          // not fail on a second open.
          if (from < 14) {
            final exists = await customSelect(
              "SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = ?",
              variables: [Variable.withString(transfers.actualTableName)],
            ).getSingleOrNull();
            if (exists == null) await m.createTable(transfers);
          }
          // v15: bills split with friends. One new table and one nullable
          // column, so existing transfers stay ordinary transfers.
          if (from < 15) {
            final exists = await customSelect(
              "SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = ?",
              variables: [Variable.withString(splitBills.actualTableName)],
            ).getSingleOrNull();
            if (exists == null) await m.createTable(splitBills);
            await _addColumnIfMissing(m, transfers, transfers.splitBillId);
          }
        },
      );

  /// v3 migration: adds the chart of accounts + balanced postings and converts
  /// every existing single-entry transaction into a two-leg journal entry, so
  /// net worth is preserved exactly (PRD §16). Deterministic account ids keep
  /// the migration idempotent.
  Future<void> _migrateToDoubleEntry(Migrator m) async {
    await m.createTable(accounts);
    await m.createTable(postings);
    await m.createTable(pendingCaptures);
    await m.addColumn(transactions, transactions.accountId);
    await m.addColumn(transactions, transactions.attachmentRef);
    // The select below goes through the generated table, which always knows the
    // *current* columns. Any column added to `transactions` by a later version
    // must exist before it runs, or upgrading an old vault fails mid-ladder.
    await _addColumnIfMissing(m, transactions, transactions.source);
    await _addColumnIfMissing(m, transactions, transactions.captureId);

    final now = DateTime.now().millisecondsSinceEpoch;
    final cats = await select(categories).get();
    final txns = await select(transactions).get();
    final vaults = <String>{
      ...cats.map((c) => c.vaultId),
      ...txns.map((t) => t.vaultId),
    };

    String cashId(String v) => 'acct-cash-$v';
    String openingId(String v) => 'acct-opening-$v';
    String incomeId(String v) => 'acct-income-$v';
    String expId(String categoryId) => 'acct-exp-$categoryId';

    await transaction(() async {
      for (final v in vaults) {
        await into(accounts).insertOnConflictUpdate(AccountsCompanion.insert(
          id: cashId(v), vaultId: v, name: 'Cash', type: 'asset',
          subtype: const Value('cash'), createdAt: now,
        ));
        await into(accounts).insertOnConflictUpdate(AccountsCompanion.insert(
          id: openingId(v), vaultId: v, name: 'Opening Balances',
          type: 'equity', subtype: const Value('equity'), createdAt: now,
        ));
        await into(accounts).insertOnConflictUpdate(AccountsCompanion.insert(
          id: incomeId(v), vaultId: v, name: 'Income', type: 'income',
          subtype: const Value('income'), createdAt: now,
        ));
      }
      for (final c in cats) {
        await into(accounts).insertOnConflictUpdate(AccountsCompanion.insert(
          id: expId(c.id), vaultId: c.vaultId, name: c.name, type: 'expense',
          subtype: const Value('expense'), createdAt: now,
        ));
      }
      for (final t in txns) {
        final cash = cashId(t.vaultId);
        final isIncome = t.type == 'income';
        final contra = isIncome ? incomeId(t.vaultId) : expId(t.categoryId);
        final debitAcct = isIncome ? cash : contra;
        final creditAcct = isIncome ? contra : cash;
        await into(postings).insertOnConflictUpdate(PostingsCompanion.insert(
          id: '${t.id}:dr', vaultId: t.vaultId, entryId: t.id,
          accountId: debitAcct, amount: t.amount,
        ));
        await into(postings).insertOnConflictUpdate(PostingsCompanion.insert(
          id: '${t.id}:cr', vaultId: t.vaultId, entryId: t.id,
          accountId: creditAcct, amount: -t.amount,
        ));
        await (update(transactions)..where((x) => x.id.equals(t.id)))
            .write(TransactionsCompanion(accountId: Value(cash)));
      }
    });
  }

  /// v4 migration: introduces the lot-level portfolio model.
  ///
  /// [Holdings] stores one aggregated row per symbol with a single `avgCost`, so
  /// profit-and-loss was not computable — no per-lot cost basis, no
  /// realised/unrealised split, no dated price, no sector to roll up by.
  ///
  /// Every existing holding is backfilled as one [Instruments] row plus one
  /// opening [Trades] buy at its recorded average cost, dated
  /// `firstPurchaseDate`. Those rows carry `isReviewed = false`, because an
  /// average is not a real lot: the quantity and total cost are right, but the
  /// purchase history behind them is not. Flagging beats silently presenting
  /// them as precise. Ids are derived from the holding id, so re-running the
  /// migration cannot duplicate anything.
  ///
  /// [Holdings] is intentionally left in place and untouched. Nothing reads it
  /// any more — its repository, DAO and providers are gone — but the table has
  /// to survive one more release: this backfill still selects from it for
  /// anyone upgrading from v3 or restoring a v3 backup, and keeping the rows on
  /// disk means the backfill can be re-run if the cutover turns out to have a
  /// defect. It gets dropped a release after the cutover has shipped clean —
  /// deliberately not bundled into v5, which only adds two nullable columns and
  /// so is a migration that cannot fail.
  Future<void> _migrateToLotLevelPortfolio(Migrator m) async {
    await m.createTable(instruments);
    await m.createTable(trades);
    await m.createTable(instrumentPrices);
    await m.createTable(dividends);
    await m.createTable(fundHoldings);
    await m.createTable(benchmarkSeries);
    await backfillLotsFromHoldings();
  }

  /// Backfills [Instruments], [Trades] and [InstrumentPrices] from legacy
  /// [Holdings] rows. Split out from the migration so it can be tested directly;
  /// idempotent, so running it twice changes nothing.
  @visibleForTesting
  Future<void> backfillLotsFromHoldings() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final existing = await select(holdings).get();
    if (existing.isEmpty) return;

    await transaction(() async {
      for (final h in existing) {
        final instrumentId = 'inst-${h.id}';
        await into(instruments).insertOnConflictUpdate(
          InstrumentsCompanion.insert(
            id: instrumentId,
            vaultId: h.vaultId,
            kind: h.assetType,
            name: h.symbol,
            symbol: Value(h.symbol),
            exchange: Value(h.exchange),
            currency: Value(h.currency),
            createdAt: now,
          ),
        );

        await into(trades).insertOnConflictUpdate(
          TradesCompanion.insert(
            id: 'trade-${h.id}',
            vaultId: h.vaultId,
            instrumentId: instrumentId,
            side: 'buy',
            quantity: h.quantity,
            pricePerUnit: h.avgCost,
            tradeDate: h.firstPurchaseDate,
            source: const Value('legacy'),
            isReviewed: const Value(false),
            createdAt: now,
          ),
        );

        // Carry the last known price across as the first point of the series,
        // so nothing that was already displayable stops being displayable.
        // Timestamped `now` because the old schema never recorded when the
        // price was fetched — which is precisely why staleness was unshowable.
        final price = h.lastPrice;
        if (price != null) {
          await into(instrumentPrices).insertOnConflictUpdate(
            InstrumentPricesCompanion.insert(
              id: 'price-${h.id}-legacy',
              vaultId: h.vaultId,
              instrumentId: instrumentId,
              asOf: now,
              price: price,
              source: 'legacy',
            ),
          );
        }
      }
    });
  }

  /// v7 migration: automatic capture. Guarded per column because v3 creates
  /// [pendingCaptures] from the *current* definition — a vault upgrading from
  /// v2 already has every v7 column by the time this runs, and an unguarded
  /// `addColumn` would fail with "duplicate column".
  Future<void> _migrateToAutoCapture(Migrator m) async {
    for (final c in [
      pendingCaptures.status,
      pendingCaptures.confidence,
      pendingCaptures.reasonCodes,
      pendingCaptures.accountId,
      pendingCaptures.categoryId,
      pendingCaptures.utr,
      pendingCaptures.accountLast4,
      pendingCaptures.availableBalance,
      pendingCaptures.instrument,
      pendingCaptures.kind,
      pendingCaptures.profileId,
      pendingCaptures.finalAmount,
      pendingCaptures.decidedAt,
      pendingCaptures.postedTxnId,
    ]) {
      await _addColumnIfMissing(m, pendingCaptures, c);
    }
    await _addColumnIfMissing(m, transactions, transactions.source);
    await _addColumnIfMissing(m, transactions, transactions.captureId);
    await m.createTable(captureAccountLinks);
    await _createCaptureIndexes();
  }

  Future<void> _addColumnIfMissing(
      Migrator m, TableInfo table, GeneratedColumn column) async {
    final info = await customSelect(
            'PRAGMA table_info("${table.actualTableName}")')
        .get();
    final exists = info.any((r) => r.read<String>('name') == column.name);
    if (!exists) await m.addColumn(table, column);
  }

  /// The dedupe check runs on every captured message, so it must be an index
  /// seek — O(log n) — not a scan of every capture the vault has ever seen.
  Future<void> _createCaptureIndexes() async {
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_pending_captures_fingerprint '
      'ON pending_captures (vault_id, fingerprint)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_pending_captures_status '
      'ON pending_captures (vault_id, status, captured_at)',
    );
  }

  /// Erase all user financial data (PRD §11 reset). Keeps categories, merchant
  /// aliases, FX rates and the vault itself so the app stays usable — mirrors
  /// the web app's wipe (a clean, empty vault).
  Future<void> eraseAllData() async {
    await transaction(() async {
      await delete(transactions).go();
      await delete(budgets).go();
      await delete(liabilities).go();
      await delete(goalContributions).go();
      await delete(goals).go();
      await delete(recurringRules).go();
      await delete(insurances).go();
      await delete(netWorthSnapshots).go();
      await delete(transactionFingerprints).go();
      // Postings hang off transactions; pending captures are transient drafts.
      // The chart of accounts is structural (like categories) and is kept.
      await delete(postings).go();
      // Transfers are entries like transactions; their postings went above.
      await delete(transfers).go();
      await delete(splitBills).go();
      // People who owe you are accounts, but unlike a bank account the name on
      // one is a real person's, so they are erased with the loans.
      await (delete(accounts)..where((a) => a.subtype.equals('receivable')))
          .go();
      await delete(pendingCaptures).go();
      // Masked account suffixes are identifying, so the links go too — unlike
      // the chart of accounts, they are learned from the user's own messages.
      await delete(captureAccountLinks).go();

      // The whole portfolio, children before parents. [holdings] is the legacy
      // aggregate table; the five v4 tables are where the portfolio actually
      // lives. Only [holdings] used to be erased here, which was invisible for
      // as long as the UI still read it — and would have become "Erase all data
      // leaves every holding on screen" the moment the UI moved to the lot
      // model. A privacy promise this app makes in writing, so it is tested:
      // see test/integration/erase_all_data_test.dart.
      // SIP answers point at trades and plans at instruments, so they go first.
      await delete(categoryRules).go();
      await delete(sipInstalments).go();
      await delete(sipPlans).go();
      await delete(allocationTargets).go();
      await delete(dividends).go();
      await delete(instrumentPrices).go();
      await delete(trades).go();
      await delete(instruments).go();
      await delete(holdings).go();

      await customStatement('DELETE FROM transactions_fts');
    });
  }

  /// FTS5 full-text index over transactions (PRD §5/§16 search ≤100ms/10k).
  /// Kept in sync by triggers (never `LIKE '%x%'`). The indexed content is
  /// merchant + note + the joined category name.
  Future<void> _createFtsObjects() async {
    await customStatement(
      "CREATE VIRTUAL TABLE transactions_fts USING fts5("
      "txn_id UNINDEXED, content, tokenize='porter unicode61');",
    );
    const contentExpr =
        "coalesce(new.merchant,'')||' '||coalesce(new.note,'')||' '||"
        "coalesce((SELECT name FROM categories WHERE id = new.category_id),'')";
    await customStatement(
      'CREATE TRIGGER transactions_ai AFTER INSERT ON transactions BEGIN '
      'INSERT INTO transactions_fts(txn_id, content) VALUES (new.id, $contentExpr); END;',
    );
    await customStatement(
      'CREATE TRIGGER transactions_ad AFTER DELETE ON transactions BEGIN '
      'DELETE FROM transactions_fts WHERE txn_id = old.id; END;',
    );
    await customStatement(
      'CREATE TRIGGER transactions_au AFTER UPDATE ON transactions BEGIN '
      'DELETE FROM transactions_fts WHERE txn_id = old.id; '
      'INSERT INTO transactions_fts(txn_id, content) VALUES (new.id, $contentExpr); END;',
    );
  }
}
