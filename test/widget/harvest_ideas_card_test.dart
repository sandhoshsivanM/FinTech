import 'dart:convert';
import 'dart:io';

import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khazana/features/investments/providers/investment_providers.dart';
import 'package:khazana/features/investments/widgets/harvest_ideas_card.dart';
import 'package:khazana_domain/entities/holding.dart';
import 'package:khazana_domain/entities/portfolio.dart';
import 'package:khazana_domain/services/portfolio_analytics.dart';
import 'package:khazana_domain/services/tax_rule_engine.dart';

/// The Flutter twin of webapp/src/app/tax/harvest.test.tsx, on the bundled
/// tax rules and real open lots.
void main() {
  Decimal d(String s) => Decimal.parse(s);
  Instrument fund(String id) => Instrument(
    id: id,
    vaultId: 'v1',
    kind: AssetType.equityMf,
    name: id,
    symbol: id,
    exchange: 'NSE',
  );
  Trade buy(String id, String inst, String price, DateTime on) => Trade(
    id: id,
    vaultId: 'v1',
    instrumentId: inst,
    side: TradeSide.buy,
    quantity: d('1'),
    pricePerUnit: d(price),
    tradeDate: on,
    isReviewed: true,
  );
  InstrumentPrice px(String inst, String p) => InstrumentPrice(
    instrumentId: inst,
    asOf: DateTime(2026, 12, 24),
    price: d(p),
    source: 'manual',
  );

  testWidgets('a loss, a tax-free long-term gain and a lot about to turn '
      'long term', (tester) async {
    final rules = TaxRules.fromJson(
      jsonDecode(File('assets/tax_rules.json').readAsStringSync())
          as Map<String, dynamic>,
    );
    final snap = const PortfolioAnalytics().snapshot(
      instruments: [fund('LOSER'), fund('OLDIE'), fund('SOON')],
      trades: [
        buy('t1', 'LOSER', '100000', DateTime(2026, 3, 10)),
        buy('t2', 'OLDIE', '100000', DateTime(2022, 1, 15)),
        buy('t3', 'SOON', '10000', DateTime(2026, 1, 31)),
      ],
      latestPrices: {
        'LOSER': px('LOSER', '88000'),
        'OLDIE': px('OLDIE', '190000'),
        'SOON': px('SOON', '12000'),
      },
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          taxRuleEngineProvider.overrideWith((ref) => TaxRuleEngine(rules)),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: HarvestIdeasCard(
                snap: snap,
                now: DateTime(2026, 12, 24, 12),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.textContaining('Book up to ₹90,000.00'), findsOneWidget);
    expect(
      find.textContaining('₹12,000.00 short-term losses could be booked'),
      findsOneWidget,
    );
    expect(find.textContaining('SOON · long term in 38 days'), findsOneWidget);
    expect(find.textContaining('Ideas, not advice'), findsOneWidget);
  });
}
