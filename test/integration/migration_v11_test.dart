import 'dart:io';

import 'package:decimal/decimal.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khazana/data/database/app_database.dart';
import 'package:khazana/data/repositories/drift_liability_repository.dart';
import 'package:khazana_domain/entities/liability.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

/// The v10 → v11 upgrade on a real file: a v10 file is built by opening a
/// current database, writing a loan, dropping the six v11 columns and winding
/// `user_version` back.
void main() {
  late Directory dir;
  late File file;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('khazana_mig11_');
    file = File('${dir.path}/vault.db');
  });
  tearDown(() => dir.deleteSync(recursive: true));

  const v11Columns = [
    'credit_limit', 'lender', 'emi_amount', 'due_day', 'instalments_left', 'statement_day',
  ];

  List<String> columns(sql.Database db) => db
      .select('PRAGMA table_info("liabilities")')
      .map((r) => r['name'] as String)
      .toList();

  test('upgrading adds due dates and pay-later fields and keeps loans', () async {
    final seed = AppDatabase(NativeDatabase(file));
    await seed.customStatement(
        "INSERT INTO liabilities (id, vault_id, name, kind, principal, apr_pct, term_months, created_at) "
        "VALUES ('l1', 'v1', 'Bike loan', 'loan', '50000', '11.5', 24, 1)");
    await seed.close();

    final raw = sql.sqlite3.open(file.path);
    for (final c in v11Columns) {
      raw.execute('ALTER TABLE liabilities DROP COLUMN $c');
    }
    raw.execute('PRAGMA user_version = 10');
    expect(columns(raw).toSet().intersection(v11Columns.toSet()), isEmpty,
        reason: 'the seed must really look like v10');
    raw.dispose();

    final db = AppDatabase(NativeDatabase(file));
    final repo = DriftLiabilityRepository(db.liabilityDao);
    final before = (await repo.getAll('v1')).single;
    expect(before.name, 'Bike loan');
    expect(before.termMonths, 24);
    expect(before.dueDay, isNull, reason: 'old loans have no due day yet');

    await repo.save(Liability(
      id: 's1',
      vaultId: 'v1',
      name: 'Phone',
      kind: LiabilityKind.bnpl,
      principal: Decimal.parse('2333'),
      aprPct: Decimal.zero,
      lender: 'Snapmint',
      emiAmount: Decimal.parse('1167'),
      dueDay: 5,
      instalmentsLeft: 2,
    ));
    final s = (await repo.getAll('v1')).firstWhere((l) => l.id == 's1');
    expect(s.kind, LiabilityKind.bnpl);
    expect([s.lender, s.emiAmount, s.dueDay, s.instalmentsLeft],
        ['Snapmint', Decimal.parse('1167'), 5, 2]);
    await db.close();

    final after = sql.sqlite3.open(file.path);
    expect(columns(after), containsAll(v11Columns));
    expect(after.select('PRAGMA user_version').single.values.single,
        greaterThanOrEqualTo(11));
    after.dispose();
  });
}
