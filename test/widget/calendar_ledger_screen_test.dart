import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khazana/core/di/data_providers.dart';
import 'package:khazana/data/database/app_database.dart';
import 'package:khazana/features/calendar/screens/calendar_ledger_screen.dart';

/// Lets drift's real async work complete between frames.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
  }
}

void main() {
  // Regression: the wide layout (> 600 px: every desktop window, tablets,
  // landscape) wrapped the calendar's shrink-wrapped GridView in an
  // IntrinsicHeight, which cannot measure it. And leaving the screen wrote to
  // a layout flag whose provider could already be disposed.
  for (final size in [const Size(1200, 900), const Size(390, 844)]) {
    testWidgets('Calendar lays out at ${size.width.toInt()} px and closes cleanly', (
      tester,
    ) async {
      final db = AppDatabase(NativeDatabase.memory());
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWith((ref) => db),
            databaseProvider.overrideWithValue(db),
            currentVaultIdProvider.overrideWithValue('v1'),
          ],
          child: const MaterialApp(home: CalendarLedgerScreen()),
        ),
      );
      await settle(tester);

      expect(tester.takeException(), isNull);
      expect(find.text('Budgets'), findsNothing); // no budgets in an empty vault
      expect(find.text('15'), findsWidgets); // the month grid is on screen

      // Drop the screen and its streams, then close the database.
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      var closed = false;
      db.close().then((_) => closed = true);
      while (!closed) {
        await settle(tester);
      }
    });
  }
}
