import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khazana/data/database/app_database.dart';
import 'package:khazana/data/repositories/drift_category_repository.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

/// The v9 → v10 upgrade on a real file: a v9 file is built by opening a
/// current database, writing a category, dropping the `kind` column and
/// winding `user_version` back.
void main() {
  late Directory dir;
  late File file;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('khazana_mig10_');
    file = File('${dir.path}/vault.db');
  });
  tearDown(() => dir.deleteSync(recursive: true));

  List<String> columns(sql.Database db) => db
      .select('PRAGMA table_info("categories")')
      .map((r) => r['name'] as String)
      .toList();

  test('upgrading adds category kind and keeps existing categories', () async {
    final seed = AppDatabase(NativeDatabase(file));
    await seed.customStatement(
        "INSERT INTO categories (id, vault_id, name, icon_codepoint) "
        "VALUES ('c1', 'v1', 'Food', 57946)");
    await seed.close();

    final raw = sql.sqlite3.open(file.path);
    raw.execute('ALTER TABLE categories DROP COLUMN kind');
    raw.execute('PRAGMA user_version = 9');
    expect(columns(raw), isNot(contains('kind')),
        reason: 'the seed must really look like v9');
    raw.dispose();

    final db = AppDatabase(NativeDatabase(file));
    final repo = DriftCategoryRepository(db.categoryDao);
    final before = (await repo.getAll('v1')).single;
    expect(before.name, 'Food');
    expect(before.iconCodepoint, 57946);
    expect(before.kind, isNull, reason: 'old rows fall back to the default');

    await repo.save(before.copyWith(kind: 'need'));
    expect((await repo.getById('c1'))!.kind, 'need');
    await db.close();

    final after = sql.sqlite3.open(file.path);
    expect(columns(after), contains('kind'));
    expect(after.select('PRAGMA user_version').single.values.single,
        greaterThanOrEqualTo(10));
    after.dispose();
  });
}
