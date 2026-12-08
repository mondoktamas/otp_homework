import 'package:demo/features/market_chart/ui/view_models/change_counter.dart';
import 'package:demo/features/market_chart/ui/view_models/chart_settings_view_model.dart';
import 'package:demo/features/market_chart/ui/view_models/market_chart_view_model.dart';
import 'package:flutter_sml/flutter_sml.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fakes.dart';

void main() {
  group('ChartState', () {
    test('keeps the last price and counts ticks', () {
      final state = const ChartState(openPrice: 100).next(104).next(98);
      expect(state.ticks, 2);
      expect(state.lastPrice, 98);
      expect(state, const ChartState(openPrice: 100, ticks: 2, lastPrice: 98));
      expect(
        state,
        isNot(const ChartState(openPrice: 100, ticks: 2, lastPrice: 97)),
      );
      expect(
        state.hashCode,
        const ChartState(openPrice: 100, ticks: 2, lastPrice: 98).hashCode,
      );
      expect(state.toString(), 'ChartState(ticks: 2, last: 98.0)');
    });

    test('falls back to the open price without ticks', () {
      const state = ChartState(openPrice: 100);
      expect(state.lastPrice, 100);
      expect(state.changePercent, 0);
    });

    test('computes the change against the open price', () {
      final state = const ChartState(openPrice: 100).next(110);
      expect(state.changePercent, closeTo(10, 1e-9));
    });
  });

  group('MarketChartViewModel', () {
    void subscriber() {}

    test('subscribes to the requested symbol and rate', () async {
      final market = FakeMarketRepository();
      final viewModel = MarketChartViewModel(
        market: market,
        symbol: 'OTP',
        ticksPerSecond: 1000,
        changes: ChangeCounter(),
        notifyRate: const NotifyRate.everyChange(),
      );
      expect(market.requestedStreams, isEmpty);
      viewModel.addListener(subscriber);
      expect(market.requestedStreams, [('OTP', 1000)]);
      expect(market.requestedStarts, [100]);
      expect(viewModel.state.openPrice, 100);
      expect(viewModel.debugLabel, 'Chart(OTP)');

      market
        ..tick('OTP', 101)
        ..tick('OTP', 102);
      await flushMicrotasks();
      expect(viewModel.series.length, 2);
      expect([viewModel.series[0], viewModel.series[1]], [101, 102]);
      expect(viewModel.series.capacity, MarketChartViewModel.window);
      expect(viewModel.state.lastPrice, 102);
      expect(viewModel.state.ticks, 2);
      expect(viewModel.changes.changes, 2);
      viewModel.dispose();
      expect(market.feeds['OTP']!.hasListener, isFalse);
    });

    test('follows the feed only while subscribed', () async {
      final market = FakeMarketRepository();
      final viewModel =
          MarketChartViewModel(
              market: market,
              symbol: 'OTP',
              ticksPerSecond: 1000,
              changes: ChangeCounter(),
              notifyRate: const NotifyRate.everyChange(),
            )
            ..addListener(subscriber)
            ..removeListener(subscriber);
      expect(market.feeds['OTP']!.hasListener, isFalse);
      market.tick('OTP', 101);
      await flushMicrotasks();
      expect(viewModel.state.ticks, 0);

      viewModel.addListener(subscriber);
      market.tick('OTP', 102);
      await flushMicrotasks();
      expect(viewModel.series.length, 1);
      expect(viewModel.series[0], 102);
      viewModel.dispose();
    });

    test('resumes from the last price after a pause', () async {
      final market = FakeMarketRepository();
      final viewModel = MarketChartViewModel(
        market: market,
        symbol: 'OTP',
        ticksPerSecond: 10,
        changes: ChangeCounter(),
        notifyRate: const NotifyRate.everyChange(),
      )..addListener(subscriber);
      market.tick('OTP', 104);
      await flushMicrotasks();
      viewModel
        ..removeListener(subscriber)
        ..addListener(subscriber);
      expect(market.requestedStarts, [100, 104]);
      viewModel.dispose();
    });

    testWidgets('per-frame policy coalesces a burst into one notify', (
      tester,
    ) async {
      final market = FakeMarketRepository();
      final viewModel = MarketChartViewModel(
        market: market,
        symbol: 'OTP',
        ticksPerSecond: 1000,
        changes: ChangeCounter(),
        notifyRate: const PerFrameNotifyRate(),
      );
      var notified = 0;
      viewModel.addListener(() => notified++);
      for (var i = 0; i < 200; i++) {
        market.tick('OTP', 100.0 + i);
      }
      await tester.idle();
      expect(notified, 0);
      await tester.pump();
      expect(viewModel.state.ticks, 200);
      expect(notified, 1);
      viewModel.dispose();
    });
  });

  group('ChartSettingsViewModel', () {
    test('updates rate and mode', () {
      final viewModel = ChartSettingsViewModel()
        ..selectRate(1000)
        ..selectMode(ChartNotifyMode.throttled);
      expect(
        viewModel.state,
        const ChartSettings(
          ticksPerSecond: 1000,
          mode: ChartNotifyMode.throttled,
        ),
      );
      expect(
        ChartNotifyMode.throttled.rate,
        const NotifyRate.throttle(Duration(milliseconds: 100)),
      );
      viewModel.dispose();
    });

    test('round-trips its settings through primitives', () {
      final source = ChartSettingsViewModel()
        ..selectRate(1000)
        ..selectMode(ChartNotifyMode.immediate)
        ..showPerformanceOverlay(show: true);
      final restored = ChartSettingsViewModel()
        ..restore(source.encodeCurrentState());
      expect(restored.state, source.state);
      expect(restored.state.performanceOverlay, isTrue);
      source.dispose();
      restored.dispose();
    });

    test('restores settings saved before the overlay existed', () {
      final viewModel = ChartSettingsViewModel()
        ..restore(<String, Object?>{'ticksPerSecond': 10, 'mode': 'perFrame'});
      expect(viewModel.state, const ChartSettings(ticksPerSecond: 10));
      expect(
        '${viewModel.state}',
        'ChartSettings(10/s, perFrame, overlay: false)',
      );
      viewModel.dispose();
    });
  });
}
