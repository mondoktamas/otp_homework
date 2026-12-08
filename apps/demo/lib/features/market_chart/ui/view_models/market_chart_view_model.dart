import 'package:demo/features/market/domain/models/price_tick.dart';
import 'package:demo/features/market/domain/repositories/market_repository.dart';
import 'package:demo/features/market_chart/ui/view_models/change_counter.dart';
import 'package:demo/features/market_chart/ui/view_models/price_series.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_sml/flutter_sml.dart';

@immutable
final class ChartState {
  const new({required this.openPrice, this.ticks = 0, this._lastPrice});

  final double openPrice;
  final int ticks;
  final double? _lastPrice;

  double get lastPrice => _lastPrice ?? openPrice;

  double get changePercent => (lastPrice - openPrice) / openPrice * 100;

  ChartState next(double price) =>
      ChartState(openPrice: openPrice, ticks: ticks + 1, lastPrice: price);

  @override
  bool operator ==(Object other) =>
      other is ChartState &&
      other.openPrice == openPrice &&
      other.ticks == ticks &&
      other._lastPrice == _lastPrice;

  @override
  int get hashCode => Object.hash(openPrice, ticks, _lastPrice);

  @override
  String toString() => 'ChartState(ticks: $ticks, last: $lastPrice)';
}

class MarketChartViewModel extends ViewModel<ChartState> {
  new({
    required MarketRepository market,
    required String symbol,
    required this.ticksPerSecond,
    required this.changes,
    required super.notifyRate,
  }) : super(
         ChartState(openPrice: market.referencePrice(symbol)),
         debugLabel: 'Chart($symbol)',
         observer: changes,
       ) {
    listenWhileSubscribed(
      () => market.priceStream(
        symbol,
        ticksPerSecond: ticksPerSecond,
        from: state.lastPrice,
      ),
      _onTick,
      cause: 'priceFeed',
    );
  }

  static const int window = 300;

  final int ticksPerSecond;
  final ChangeCounter changes;
  final PriceSeries series = PriceSeries(window);

  void _onTick(PriceTick tick) {
    series.add(tick.price);
    update((state) => state.next(tick.price));
  }
}
