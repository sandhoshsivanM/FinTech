import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khazana/data/database/app_database.dart';
import 'package:khazana/data/repositories/drift_sip_repository.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

/// The v12 → v13 upgrade on a real file: a v12 file is built by opening a
/// current database, writing a SIP, then dropping the two step-up columns and
/// winding `user_version` back, as in migration_v12_test.
void main() {
  late Directory dir;
  late File file;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('khazana_mig13_');
    file = File('${dir.path}/vault.db');
  });
  tearDown(() => dir.deleteSync(recursive: true));

  Set<String> columns(sql.Database db) => db
      .select('PRAGMA table_info("sip_plans")')
      .map((r) => r['name'] as String)
      .toSet();

  test('upgrading adds the step-up columns; an old plan still steps up each April',
      () async {
    final seed = AppDatabase(NativeDatabase(file));
    await seed.customStatement(
      "INSERT INTO instruments (id, vault_id, kind, name, created_at) "
      "VALUES ('i1', 'v1', 'equity_mf', 'PPFAS', 1)",
    );
    await seed.customStatement(
      "INSERT INTO sip_plans (id, vault_id, instrument_id, name, asset_type, "
      "amount, day_of_month, start_date, step_up_pct, created_at) "
      "VALUES ('s1', 'v1', 'i1', 'PPFAS', 'equity_mf', '8000', 23, "
      "'2026-01-23', 10, 1)",
    );
    await seed.close();

    final raw = sql.sqlite3.open(file.path);
    raw.execute('ALTER TABLE sip_plans DROP COLUMN step_up_every');
    raw.execute('ALTER TABLE sip_plans DROP COLUMN step_up_cap');
    raw.execute('PRAGMA user_version = 12');
    expect(columns(raw), isNot(contains('step_up_every')));
    raw.dispose();

    final db = AppDatabase(NativeDatabase(file));
    final plan = (await DriftSipRepository(db.sipDao).plans('v1')).single;
    expect(plan.stepUpPct, 10);
    expect(plan.stepUpEvery, isNull);
    expect(plan.stepUpCap, isNull);
    await db.close();

    final after = sql.sqlite3.open(file.path);
    expect(columns(after), containsAll(['step_up_every', 'step_up_cap']));
    expect(after.select('PRAGMA user_version').single.values.single,
        greaterThanOrEqualTo(13));
    after.dispose();
  });
}
