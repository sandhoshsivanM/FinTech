import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:khazana/core/router/app_router.dart';
import 'package:khazana/core/router/nav_sections.dart';
import 'package:khazana/features/reports/providers/dashboard_providers.dart';
import 'package:khazana_domain/services/ledger_export.dart';
import 'package:khazana/features/settings/providers/settings_providers.dart';
import 'package:khazana/presentation/section_tabs.dart';

/// Fixes from the 2026-12-24 emulator check.
void main() {
  group('section tabs', () {
    Future<void> pumpTabs(WidgetTester tester, NavSection section, double textScale) async {
      tester.view.physicalSize = const Size(390, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final router = GoRouter(
        initialLocation: section.children.first.route,
        routes: [
          for (final c in section.children)
            GoRoute(
              path: c.route,
              builder: (context, _) => MediaQuery(
                data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
                child: Scaffold(body: SectionTabs(section: section)),
              ),
            ),
        ],
      );
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
    }

    for (final scale in [1.0, 1.6]) {
      testWidgets('every tab fits one row with no sideways scroll at text x$scale', (tester) async {
        for (final section in navSections.where((s) => s.children.isNotEmpty)) {
          await pumpTabs(tester, section, scale);
          expect(tester.takeException(), isNull, reason: section.label);
          // Testers never found "Accounts" when it sat half off a scrolling strip.
          expect(
            find.descendant(of: find.byType(SectionTabs), matching: find.byType(Scrollable)),
            findsNothing,
            reason: section.label,
          );
          for (final c in section.children) {
            final r = tester.getRect(find.text(c.label));
            expect(r.left, greaterThanOrEqualTo(0), reason: '${section.label} ${c.label}');
            expect(r.right, lessThanOrEqualTo(390), reason: '${section.label} ${c.label}');
          }
        }
      });
    }
  });

  test('forms that end in Save hide the raised + that used to cover it', () {
    for (final r in [
      Routes.addTransaction,
      Routes.editTransaction,
      Routes.addTransfer,
      Routes.editTransfer,
      Routes.investmentsAddLot,
      Routes.investmentsAddSip,
    ]) {
      expect(routesWithOwnPrimaryAction, contains(r), reason: r);
    }
  });

  test('the plain-text ledger export refuses while ghost mode hides amounts', () async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await container.read(ghostModeProvider.notifier).set(true);

    expect(
      () => container.read(settingsActionsProvider).exportLedger(LedgerFormat.beancount),
      throwsA(isA<StateError>()),
    );
  });
}
