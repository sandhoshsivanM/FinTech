import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khazana/data/database/app_database.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

/// The v14 → v15 upgrade on a real file, as in migration_v14_test: a v14 file
/// is a current one with the new table and column taken back out.
void main() {
  late Directory dir;
  late File file;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('khazana_mig15_');
    file = File('${dir.path}/vault.db');
  });
  tearDown(() => dir.deleteSync(recursive: true));

  test('adds split bills and keeps existing transfers as ordinary ones', () async {
    final seed = AppDatabase(NativeDatabase(file));
    await seed.customStatement(
      "INSERT INTO transfers (id, vault_id, amount, from_account_id, "
      "to_account_id, date, created_at) VALUES ('tf', 'v1', '2000', 'a', 'b', 1, 1)",
    );
    await seed.close();

    final raw = sql.sqlite3.open(file.path)
      ..execute('DROP TABLE split_bills')
      ..execute('ALTER TABLE transfers DROP COLUMN split_bill_id')
      ..execute('PRAGMA user_version = 14');
    expect(
      raw.select('PRAGMA table_info(transfers)').map((r) => r['name']),
      isNot(contains('split_bill_id')),
    );
    raw.dispose();

    // Twice: a second open after the upgrade must not fail.
    for (var i = 0; i < 2; i++) {
      final db = AppDatabase(NativeDatabase(file));
      final kept = (await db.transferDao.allForVault('v1')).single;
      expect(kept.amount.toString(), '2000');
      expect(kept.splitBillId, isNull);
      expect(await db.select(db.splitBills).get(), isEmpty);
      await db.close();
    }

    final after = sql.sqlite3.open(file.path);
    expect(after.select('PRAGMA user_version').single.values.single, 15);
    after.dispose();
  });
}
