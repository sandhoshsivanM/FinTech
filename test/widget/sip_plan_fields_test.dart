import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khazana/features/investments/widgets/sip_plan_fields.dart';
import 'package:khazana_domain/entities/holding.dart';
import 'package:khazana_domain/entities/sip.dart';

/// The shared SIP fields: what the chips and boxes save, and that the step-up
/// section lays out on a phone at a large text size.
void main() {
  Future<SipFieldsController> pump(
    WidgetTester tester, {
    double scale = 1.0,
  }) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    final c = SipFieldsController();
    addTearDown(c.dispose);
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: SipPlanFields(controller: c)),
          ),
        ),
      ),
    );
    return c;
  }

  SipPlan planOf(SipFieldsController c) => c.toPlan(
    id: 's',
    vaultId: 'v',
    instrumentId: 'i',
    name: 'PPFAS',
    assetType: AssetType.equityMf,
  );

  testWidgets('a monthly 10% step-up with a cap is what gets saved', (
    tester,
  ) async {
    final c = await pump(tester);
    c.update((c) {
      c.day = 10;
      c.start = const CalendarDate(2026, 12, 10);
    });
    await tester.enterText(find.byKey(const Key('sip-amount')), '1000');
    await tester.tap(find.byKey(const Key('sip-step-up')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('step-every-1')));
    await tester.enterText(find.byKey(const Key('step-cap')), '2000');
    await tester.pumpAndSettle();

    final p = planOf(c);
    expect(p.amount, Decimal.fromInt(1000));
    expect(p.stepUpPct, 10);
    expect(p.stepUpEvery, 1);
    expect(p.stepUpCap, Decimal.fromInt(2000));
    // 1000 × 1.1^8 passes 2000 within the year, so the cap holds it there.
    expect(
      find.text('Starts at ₹1,000; a year later it is ₹2,000.'),
      findsOneWidget,
    );
  });

  testWidgets('with the step-up off, no interval or cap is saved', (
    tester,
  ) async {
    final c = await pump(tester);
    await tester.enterText(find.byKey(const Key('sip-amount')), '1000');
    await tester.pump();
    final p = planOf(c);
    expect(p.stepUpPct, 0);
    expect(p.stepUpEvery, isNull);
    expect(p.stepUpCap, isNull);
  });

  testWidgets('a new plan defaults to once a year from its own start', (
    tester,
  ) async {
    final c = await pump(tester);
    await tester.enterText(find.byKey(const Key('sip-amount')), '1000');
    await tester.tap(find.byKey(const Key('sip-step-up')));
    await tester.pumpAndSettle();
    expect(planOf(c).stepUpEvery, 12);
  });

  for (final scale in [1.0, 1.3]) {
    testWidgets('the step-up section lays out at text scale $scale', (
      tester,
    ) async {
      await pump(tester, scale: scale);
      await tester.enterText(find.byKey(const Key('sip-amount')), '1000');
      await tester.tap(find.byKey(const Key('sip-step-up')));
      await tester.pumpAndSettle();
      expect(find.text('Every 6 months'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
