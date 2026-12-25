import 'package:decimal/decimal.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khazana/core/di/data_providers.dart';
import 'package:khazana/data/database/app_database.dart';
import 'package:khazana/features/accounts/providers/account_providers.dart';
import 'package:khazana/features/accounts/services/ledger_writer.dart';
import 'package:khazana/features/settings/providers/sample_data_provider.dart';

/// The demo vault had only Cash, so Transfer and every account picker had
/// nothing to choose between, and the whole balance read as cash in hand.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('sample data puts salary and bills in a bank account, small spends in cash', () async {
    final db = AppDatabase(NativeDatabase.memory());
    final c = ProviderContainer(overrides: [
      appDatabaseProvider.overrideWith((ref) async => db),
      currentVaultIdProvider.overrideWithValue('v1'),
    ]);
    addTearDown(() async {
      c.dispose();
      await db.close();
    });
    await c.read(appDatabaseProvider.future);

    await c.read(sampleDataProvider).load();

    final accounts = await c.read(accountRepositoryProvider).getAll('v1');
    final postings = await c.read(postingRepositoryProvider).getAll('v1');
    final balances = c.read(accountLedgerProvider).accountBalances(accounts, postings);
    final bank = accounts.singleWhere((a) => a.name == 'HDFC Salary');
    expect(bank.subtype, 'bank');
    // Opening savings 24,00,000 + 3 salaries - rent, power, Netflix x3 - online buys.
    expect(balances[bank.id], Decimal.parse('2400000') + Decimal.parse('270000')
        - Decimal.parse('3') * Decimal.parse('26889')
        - Decimal.parse('1899') - Decimal.parse('2300') - Decimal.parse('1500') - Decimal.parse('650')
        - Decimal.parse('8000')); // two ATM withdrawals
    // Small spends (5,680) come out of the 8,000 withdrawn, so Cash never shows
    // a negative balance in the demo.
    expect(balances[LedgerWriter.cashId('v1')], Decimal.parse('2320'));
  });
}
