import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khazana/data/database/app_database.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

/// The v11 → v12 upgrade on a real file: a v11 file is built by opening a
/// current database, writing data, then dropping the rules table and winding
/// `user_version` back, as in migration_v9_test.
void main() {
  late Directory dir;
  late File file;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('khazana_mig12_');
    file = File('${dir.path}/vault.db');
  });
  tearDown(() => dir.deleteSync(recursive: true));

  Set<String> tables(sql.Database db) => db
      .select("SELECT name FROM sqlite_master WHERE type = 'table'")
      .map((r) => r['name'] as String)
      .toSet();

  test('upgrading adds category rules and keeps existing rows', () async {
    final seed = AppDatabase(NativeDatabase(file));
    await seed.customStatement(
      "INSERT INTO categories (id, vault_id, name) VALUES ('c1', 'v1', 'Food')",
    );
    await seed.close();

    final raw = sql.sqlite3.open(file.path);
    raw.execute('DROP TABLE category_rules');
    raw.execute('PRAGMA user_version = 11');
    expect(tables(raw), isNot(contains('category_rules')));
    raw.dispose();

    final db = AppDatabase(NativeDatabase(file));
    await db.categoryRuleDao.upsert(
      CategoryRulesCompanion.insert(
        id: 'r1',
        vaultId: 'v1',
        pattern: 'swiggy',
        categoryId: 'c1',
        appliesTo: const Value(null),
        createdAt: 1,
      ),
    );
    expect((await db.categoryRuleDao.allForVault('v1')).single.pattern,
        'swiggy');
    expect((await db.select(db.categories).get()).single.name, 'Food');

    // Erase all data clears rules too: they name the user's merchants.
    await db.eraseAllData();
    expect(await db.categoryRuleDao.allForVault('v1'), isEmpty);
    await db.close();

    final after = sql.sqlite3.open(file.path);
    expect(after.select('PRAGMA user_version').single.values.single,
        greaterThanOrEqualTo(12));
    after.dispose();
  });
}
