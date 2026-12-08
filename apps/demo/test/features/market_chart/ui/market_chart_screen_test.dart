import 'package:demo/features/market_chart/ui/view_models/chart_settings_view_model.dart';
import 'package:demo/features/market_chart/ui/widgets/market_chart_screen.dart';
import 'package:demo/features/market_chart/ui/widgets/series_chart.dart';
import 'package:flutter_sml/flutter_sml.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/pump_app.dart';

void main() {
  setUp(() => ViewModel.observer = const StateObserver());

  testWidgets('MarketChartScreen recreates the chart view model on change', (
    tester,
  ) async {
    final market = FakeMarketRepository();
    await tester.pumpScreen<ChartSettingsViewModel>(
      create: (_) => ChartSettingsViewModel(),
      child: MarketChartScreen(market: market),
    );
    expect(market.requestedStreams, [('OTP', 100)]);
    expect(find.byType(SeriesChart), findsOneWidget);

    market
      ..tick('OTP', 101)
      ..tick('OTP', 102);
    await tester.pump();
    await tester.pump();
    expect(find.text('102.00'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('1000'));
    await tester.pump();
    expect(market.requestedStreams, [('OTP', 100), ('OTP', 1000)]);
    expect(market.feeds['OTP']!.hasListener, isTrue);

    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const Key('chart.changesPerSecond')), findsOneWidget);
    expect(
      find.byKey(const Key('chart.notificationsPerSecond')),
      findsOneWidget,
    );
    expect(find.text('Chart repaints / s'), findsOneWidget);
  });

  testWidgets(
    'toggles the performance overlay from the menu without restarting the feed',
    (tester) async {
      final market = FakeMarketRepository();
      await tester.pumpScreen<ChartSettingsViewModel>(
        create: (_) => ChartSettingsViewModel(),
        child: MarketChartScreen(market: market),
      );
      expect(find.byType(PerformanceOverlay), findsNothing);

      await tester.tap(find.byKey(const Key('chart.menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('chart.performanceOverlayItem')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('chart.performanceOverlay')), findsOneWidget);
      expect(market.requestedStreams, [('OTP', 100)]);

      await tester.tap(find.byKey(const Key('chart.menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('chart.performanceOverlayItem')));
      await tester.pumpAndSettle();
      expect(find.byType(PerformanceOverlay), findsNothing);
      expect(market.requestedStreams, [('OTP', 100)]);
    },
  );
}
