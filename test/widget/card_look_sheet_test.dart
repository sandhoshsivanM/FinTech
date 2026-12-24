import 'package:khazana/features/home/card_look_providers.dart';
import 'package:khazana/features/home/home_providers.dart';
import 'package:khazana/features/home/widgets/card_look_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khazana_domain/services/card_art.dart';
import 'package:khazana_domain/services/card_look.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('picking a design and colour saves them for that account', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(420, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showCardLookSheet(
                  context,
                  accountId: 'acct-1',
                  name: 'HDFC Salary',
                  kind: WalletKind.bank,
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    // The bank is read from the name until someone picks one.
    expect(
      find.textContaining('Automatic, from the name (HDFC Bank)'),
      findsOneWidget,
    );

    await tester.tap(find.bySemanticsLabel('Kolam'));
    await tester.tap(find.bySemanticsLabel('Plum'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('card-look-save')));
    await tester.pumpAndSettle();

    expect(
      container.read(cardLooksProvider)['acct-1'],
      const CardLook(art: CardArtId.kolam, tint: 'plum'),
    );
    final prefs = await SharedPreferences.getInstance();
    expect(
      parseCardLooks(prefs.getString('card_looks_v1'))['acct-1'],
      const CardLook(art: CardArtId.kolam, tint: 'plum'),
    );
  });
}
