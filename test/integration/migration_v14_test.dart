import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khazana/data/database/app_database.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

/// The v13 → v14 upgrade on a real file: a v13 file is built by opening a
/// current database, writing a transaction, then dropping the transfers table
/// and winding `user_version` back, as in migration_v13_test.
void main() {
  late Directory dir;
  late File file;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('khazana_mig14_');
    file = File('${dir.path}/vault.db');
  });
  tearDown(() => dir.deleteSync(recursive: true));

  bool hasTransfers(sql.Database db) => db
      .select(
        "SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = 'transfers'",
      )
      .isNotEmpty;

  test(
    'upgrading adds an empty transfers table and keeps existing entries',
    () async {
      final seed = AppDatabase(NativeDatabase(file));
      await seed.customStatement(
        "INSERT INTO transactions (id, vault_id, amount, type, category_id, "
        "date, created_at) VALUES ('t1', 'v1', '250', 'expense', 'c1', 1, 1)",
      );
      await seed.close();

      final raw = sql.sqlite3.open(file.path);
      raw.execute('DROP TABLE transfers');
      raw.execute('PRAGMA user_version = 13');
      expect(hasTransfers(raw), isFalse);
      raw.dispose();

      final db = AppDatabase(NativeDatabase(file));
      expect(await db.transferDao.allForVault('v1'), isEmpty);
      expect(await db.select(db.transactions).get(), hasLength(1));
      await db.close();

      final after = sql.sqlite3.open(file.path);
      expect(hasTransfers(after), isTrue);
      expect(after.select('PRAGMA user_version').single.values.single,
          db.schemaVersion);
      after.dispose();
    },
  );

  test('a second open after the upgrade does not fail', () async {
    final db = AppDatabase(NativeDatabase(file));
    await db.transferDao.allForVault('v1');
    await db.close();
    final again = AppDatabase(NativeDatabase(file));
    expect(await again.transferDao.allForVault('v1'), isEmpty);
    await again.close();
  });
}
