import 'dart:async';
import 'dart:math';

import 'package:demo/features/market/data/services/price_feed_service.dart';
import 'package:demo/features/market/domain/models/price_tick.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PriceFeedService', () {
    testWidgets('emits the requested number of ticks per second', (
      tester,
    ) async {
      final ticks = <PriceTick>[];
      final subscription = PriceFeedService(random: Random(1))
          .ticks(startPrices: {'OTP': 100}, ticksPerSecond: 1000)
          .listen(ticks.add);
      await tester.pump(const Duration(seconds: 1));
      expect(ticks, hasLength(1000));
      expect(ticks.every((tick) => tick.symbol == 'OTP'), isTrue);
      unawaited(subscription.cancel());
    });

    testWidgets('random walk stays within the volatility band', (tester) async {
      final prices = <double>[];
      final subscription = PriceFeedService(random: Random(2))
          .ticks(
            startPrices: {'OTP': 100},
            ticksPerSecond: 10,
            volatility: 0.01,
          )
          .listen((tick) => prices.add(tick.price));
      await tester.pump(const Duration(seconds: 1));
      expect(prices, hasLength(10));
      var previous = 100.0;
      for (final price in prices) {
        expect((price - previous).abs(), lessThanOrEqualTo(previous * 0.01));
        previous = price;
      }
      unawaited(subscription.cancel());
    });

    testWidgets('pausing stops the timer', (tester) async {
      final ticks = <PriceTick>[];
      final subscription = PriceFeedService()
          .ticks(startPrices: {'OTP': 100}, ticksPerSecond: 100)
          .listen(ticks.add);
      await tester.pump(const Duration(milliseconds: 100));
      final beforePause = ticks.length;
      subscription.pause();
      await tester.pump(const Duration(seconds: 1));
      expect(ticks, hasLength(beforePause));
      subscription.resume();
      await tester.pump(const Duration(milliseconds: 100));
      expect(ticks.length, greaterThan(beforePause));
      unawaited(subscription.cancel());
    });
  });
}
