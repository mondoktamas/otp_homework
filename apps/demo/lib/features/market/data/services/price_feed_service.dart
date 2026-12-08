import 'dart:async';
import 'dart:math';

import 'package:demo/features/market/domain/models/price_tick.dart';

class PriceFeedService {
  new({Random? random, DateTime Function()? clock})
    : _random = random ?? Random(),
      _clock = clock ?? DateTime.now;

  final Random _random;
  final DateTime Function() _clock;

  static const Duration timerResolution = Duration(milliseconds: 4);

  Stream<PriceTick> ticks({
    required Map<String, double> startPrices,
    required int ticksPerSecond,
    double volatility = 0.0008,
  }) {
    final prices = Map.of(startPrices);
    final symbols = prices.keys.toList();
    late final StreamController<PriceTick> controller;
    Timer? timer;
    var emitted = 0;

    void emitDue(Timer timer) {
      final elapsed = timerResolution * timer.tick;
      final due =
          elapsed.inMicroseconds *
              ticksPerSecond ~/
              Duration.microsecondsPerSecond -
          emitted;
      for (var i = 0; i < due; i++) {
        final symbol = symbols[_random.nextInt(symbols.length)];
        final current = prices[symbol]!;
        final shock = (_random.nextDouble() * 2 - 1) * volatility;
        final next = current * (1 + shock);
        prices[symbol] = next;
        controller.add(PriceTick(symbol: symbol, price: next, time: _clock()));
      }
      emitted += due;
    }

    void start() {
      emitted = 0;
      timer = Timer.periodic(timerResolution, emitDue);
    }

    void stop() {
      timer?.cancel();
      timer = null;
    }

    controller = StreamController<PriceTick>(
      onListen: start,
      onPause: stop,
      onResume: start,
      onCancel: stop,
    );
    return controller.stream;
  }
}
