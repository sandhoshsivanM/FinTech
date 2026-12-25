import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/default_categories.dart';
import '../../../core/di/data_providers.dart';
import 'package:khazana_domain/entities/account.dart';
import 'package:khazana_domain/entities/budget.dart';
import 'package:khazana_domain/entities/category.dart';
import 'package:khazana_domain/entities/goal.dart';
import 'package:khazana_domain/entities/holding.dart';
import 'package:khazana_domain/entities/portfolio.dart';
import 'package:khazana_domain/entities/liability.dart';
import 'package:khazana_domain/entities/recurring_rule.dart';
import 'package:khazana_domain/entities/transaction.dart';
import '../../accounts/providers/account_providers.dart';
import '../../accounts/providers/transfer_providers.dart';
import '../../accounts/services/ledger_writer.dart';
import '../../investments/providers/portfolio_providers.dart';

const _uuid = Uuid();

final sampleDataProvider =
    Provider<SampleDataLoader>((ref) => SampleDataLoader(ref));

/// Seeds the active vault with realistic demo data (PRD §14 "seed data option")
/// so every screen is populated for a first look.
class SampleDataLoader {
  SampleDataLoader(this._ref);
  final Ref _ref;

  Decimal _d(String s) => Decimal.parse(s);

  Future<void> load() async {
    final vaultId = _ref.read(currentVaultIdProvider);
    final db = _ref.read(databaseProvider);
    final catRepo = _ref.read(categoryRepositoryProvider);
    final txnRepo = _ref.read(transactionRepositoryProvider);
    // Sample transactions must go through the ledger for the same reason real
    // ones do. Writing straight to the transaction repo skips LedgerWriter,
    // which is what creates the chart of accounts and the balanced postings —
    // so a demo vault ended up with a full transaction history, no accounts at
    // all, and an account-derived net worth of zero sitting beside a
    // transaction-derived one of twenty-five lakh.
    final ledger = _ref.read(ledgerWriterProvider);
    // Wait for the bundled classification table before creating instruments:
    // `PortfolioActions` falls back to an empty master, and an instrument
    // created without it keeps a null sector for good, so the demo portfolio
    // would roll up entirely as "Unclassified".
    await _ref.read(instrumentMasterProvider.future);
    final portfolio = _ref.read(portfolioActionsProvider);
    final liabRepo = _ref.read(liabilityRepositoryProvider);
    final budgetRepo = _ref.read(budgetRepositoryProvider);
    final goalRepo = _ref.read(goalRepositoryProvider);
    final recRepo = _ref.read(recurringRepositoryProvider);

    final now = DateTime.now();
    DateTime daysAgo(int n) => now.subtract(Duration(days: n));

    // One transaction → one commit → the DB update stream fires once, so the
    // dashboard rebuilds once instead of ~40 times mid-seed (critical on web).
    await db.transaction(() async {
      // 1. Ensure categories exist, then map name -> id.
      var categories = await catRepo.getAll(vaultId);
      if (categories.isEmpty) {
        for (final c in kDefaultCategories) {
          await catRepo.save(Category(
            id: _uuid.v4(),
            vaultId: vaultId,
            name: c.name,
            iconCodepoint: c.icon.codePoint,
          ));
        }
        categories = await catRepo.getAll(vaultId);
      }
      String cat(String name) => categories
          .firstWhere((c) => c.name == name, orElse: () => categories.first)
          .id;

      // A salary account, so the demo has two accounts to move money between
      // (Transfer and every account picker offered only Cash) and the money
      // reads the way most people hold it: salary and bills in the bank, small
      // everyday spends in cash. Named like the web sample's.
      final bank = Account(
        id: 'acct-${_uuid.v4()}',
        vaultId: vaultId,
        name: 'HDFC Salary',
        type: AccountType.asset,
        subtype: 'bank',
        openingBalance: Decimal.zero,
      );
      await _ref.read(accountRepositoryProvider).save(bank);

      Future<void> txn(String amount, TxnType type, String category, int dAgo,
          {String? merchant, String? note, bool inBank = false}) async {
        final t = Txn(
          id: _uuid.v4(),
          vaultId: vaultId,
          accountId: inBank ? bank.id : null,
          amount: _d(amount),
          type: type,
          categoryId: cat(category),
          merchant: merchant,
          note: note ?? 'Sample',
          date: daysAgo(dAgo),
          createdAt: now,
        );
        await txnRepo.save(t);
        await ledger.writeEntry(t, categoryName: category);
      }

      // 2. Opening savings + 3 months of salary → healthy net worth.
      await txn('2400000', TxnType.income, 'Salary', 95,
          merchant: 'Opening balance', note: 'Accumulated savings', inBank: true);
      for (final dAgo in [60, 30, 1]) {
        await txn('90000', TxnType.income, 'Salary', dAgo,
            merchant: 'Employer', inBank: true);
      }

      // 3. Recurring-style expenses across ~3 months.
      for (final dAgo in [62, 32, 2]) {
        await txn('25000', TxnType.expense, 'Rent', dAgo,
            merchant: 'Landlord', inBank: true);
        await txn('1240', TxnType.expense, 'Utilities', dAgo,
            merchant: 'Electricity', inBank: true);
        await txn('649', TxnType.expense, 'Entertainment', dAgo,
            merchant: 'Netflix', inBank: true);
      }

      // 4. Everyday spending (variety for category breakdown + recent list).
      const spends = <List<dynamic>>[
        ['120', 'Food', 0, 'Coffee'],
        ['450', 'Food', 0, 'Swiggy'],
        ['280', 'Transport', 1, 'Uber'],
        ['1899', 'Shopping', 3, 'Amazon'],
        ['650', 'Food', 4, 'BigBasket'],
        ['320', 'Transport', 6, 'Ola'],
        ['1200', 'Health', 9, 'Pharmacy'],
        ['540', 'Entertainment', 12, 'BookMyShow'],
        ['2300', 'Shopping', 18, 'Myntra'],
        ['760', 'Food', 22, 'Zomato'],
        ['430', 'Transport', 27, 'Fuel'],
        ['980', 'Food', 40, 'Restaurant'],
        ['1500', 'Shopping', 52, 'Decathlon'],
        ['600', 'Health', 70, 'Clinic'],
      ];
      // Card and online buys are paid from the bank; the rest is cash.
      const fromBank = {'Amazon', 'Myntra', 'Decathlon', 'BigBasket'};
      for (final s in spends) {
        await txn(s[0] as String, TxnType.expense, s[1] as String, s[2] as int,
            merchant: s[3] as String, inBank: fromBank.contains(s[3]));
      }
      // The cash those spends came out of: two ATM withdrawals, as transfers
      // (money moved between your own accounts, not spending). Without them
      // Cash would sit below zero in the demo.
      for (final dAgo in [75, 20]) {
        await _ref.read(transferActionsProvider).save(
              amount: _d('4000'),
              fromAccountId: bank.id,
              toAccountId: LedgerWriter.cashId(vaultId),
              date: daysAgo(dAgo),
              note: 'ATM withdrawal',
            );
      }

      // 5. Investments — written to the lot model (instruments + trades +
      //    prices), which is what every screen reads.
      //
      //    This block used to write the legacy `Holdings` table instead. Since
      //    nothing read that table any more, "Load sample data" produced a
      //    vault with a healthy net worth on the Dashboard and a completely
      //    empty Investments screen.
      Future<Instrument> security(
        String name,
        String symbol,
        AssetType kind, {
        String? schemeCode,
        String? amcName,
      }) =>
          portfolio.ensureInstrument(
            name: name,
            kind: kind,
            symbol: schemeCode == null ? symbol : null,
            exchange: schemeCode == null ? 'NSE' : null,
            schemeCode: schemeCode,
            amcName: amcName,
          );

      Future<void> trade(Instrument i, TradeSide side, String qty, String price,
          int dAgo) {
        return portfolio.addTrade(Trade(
          id: _uuid.v4(),
          vaultId: vaultId,
          instrumentId: i.id,
          side: side,
          quantity: _d(qty),
          pricePerUnit: _d(price),
          tradeDate: daysAgo(dAgo),
          brokerage: _d('20'),
          // Sample data is not an import awaiting confirmation. Leaving these
          // unreviewed would light up the review badge on a demo vault, which
          // teaches people to ignore it.
          isReviewed: true,
        ));
      }

      Future<void> price(Instrument i, String p) => portfolio.recordManualPrice(
            instrumentId: i.id,
            price: _d(p),
            asOf: now,
          );

      final niftybees = await security('Nippon India ETF Nifty 50 BeES',
          'NIFTYBEES', AssetType.equityEtf);
      final goldbees =
          await security('Nippon India ETF Gold BeES', 'GOLDBEES', AssetType.goldEtf);
      final reliance =
          await security('Reliance Industries', 'RELIANCE', AssetType.equityEtf);
      final infy = await security('Infosys', 'INFY', AssetType.equityEtf);
      final sbin = await security('State Bank of India', 'SBIN', AssetType.equityEtf);

      // Two mutual funds, with real AMFI scheme codes, so the fund path and the
      // sunburst's non-equity ring have something real to render.
      final parag = await security('Parag Parikh Flexi Cap Fund - Direct Growth',
          '', AssetType.equityMf,
          schemeCode: '122639', amcName: 'PPFAS Mutual Fund');
      final iciciDebt = await security(
          'ICICI Prudential Corporate Bond Fund - Direct Growth', '',
          AssetType.debtMf,
          // 120692 is the Direct Plan GROWTH option. The code here was 120753,
          // which is a discontinued IDCW-reinvestment option of a different
          // scheme entirely — AMFI still lists it, so the lookup succeeded and
          // the demo portfolio quietly carried a NAV last published in
          // September 2022. A code that resolves is not the same as a code
          // that is right.
          schemeCode: '120692', amcName: 'ICICI Prudential Mutual Fund');

      await trade(niftybees, TradeSide.buy, '800', '235.10', 400);
      await trade(goldbees, TradeSide.buy, '500', '53.20', 300);
      await trade(reliance, TradeSide.buy, '60', '2250.00', 250);
      await trade(sbin, TradeSide.buy, '200', '560.00', 180);
      await trade(parag, TradeSide.buy, '1500.482', '58.42', 220);
      await trade(iciciDebt, TradeSide.buy, '4200.115', '26.83', 150);

      // Infosys gets two buy lots and a partial sell, so the demo actually
      // exercises FIFO matching, realised P&L, the disposal count and the
      // lot-level detail view — none of which a single-lot holding can show.
      await trade(infy, TradeSide.buy, '120', '1480.00', 500);
      await trade(infy, TradeSide.buy, '80', '1610.00', 210);
      await trade(infy, TradeSide.sell, '50', '1720.00', 45);

      await price(niftybees, '286.40');
      await price(goldbees, '62.80');
      await price(reliance, '2645.00');
      await price(infy, '1695.00');
      await price(sbin, '612.00');
      await price(parag, '71.19');
      await price(iciciDebt, '28.94');

      // 6. Liabilities.
      await liabRepo.save(Liability(
        id: _uuid.v4(),
        vaultId: vaultId,
        name: 'HDFC Credit Card',
        kind: LiabilityKind.creditCard,
        principal: _d('45000'),
        aprPct: _d('42'),
      ));
      await liabRepo.save(Liability(
        id: _uuid.v4(),
        vaultId: vaultId,
        name: 'Personal Loan',
        kind: LiabilityKind.loan,
        principal: _d('230000'),
        aprPct: _d('11.5'),
        termMonths: 36,
      ));

      // 7. Budgets (monthly limits).
      Future<void> budget(String category, String limit) => budgetRepo.save(Budget(
            id: _uuid.v4(),
            vaultId: vaultId,
            categoryId: cat(category),
            amountLimit: _d(limit),
            alertThresholdPct: 90,
          ));
      await budget('Food', '8000');
      await budget('Transport', '3000');
      await budget('Shopping', '5000');
      await budget('Entertainment', '2000');

      // 8. Goals.
      await goalRepo.saveGoal(Goal(
        id: _uuid.v4(),
        vaultId: vaultId,
        name: 'Emergency Fund',
        goalType: GoalType.emergencyFund,
        targetAmount: _d('300000'),
        currentAmount: _d('120000'),
      ));
      await goalRepo.saveGoal(Goal(
        id: _uuid.v4(),
        vaultId: vaultId,
        name: 'Goa Vacation',
        goalType: GoalType.vacation,
        targetAmount: _d('150000'),
        currentAmount: _d('45000'),
        targetDate: now.add(const Duration(days: 200)),
      ));

      // 9. Recurring bills (future-dated → shown as upcoming).
      Future<void> bill(String amount, String category, String merchant, int inDays) =>
          recRepo.save(RecurringRule(
            id: _uuid.v4(),
            vaultId: vaultId,
            amount: _d(amount),
            type: TxnType.expense,
            categoryId: cat(category),
            merchant: merchant,
            frequency: Frequency.monthly,
            nextRun: now.add(Duration(days: inDays)),
          ));
      await bill('45000', 'EMI', 'HDFC Credit Card', 3);
      await bill('649', 'Entertainment', 'Netflix', 5);
      await bill('1240', 'Utilities', 'Electricity Bill', 9);
    });
  }
}
