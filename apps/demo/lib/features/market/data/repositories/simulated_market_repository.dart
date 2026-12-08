import 'package:demo/features/market/data/services/price_feed_service.dart';
import 'package:demo/features/market/domain/models/price_tick.dart';
import 'package:demo/features/market/domain/repositories/market_repository.dart';

class SimulatedMarketRepository implements MarketRepository {
  new(this._feed, {required this._referencePrices});

  final PriceFeedService _feed;
  final Map<String, double> _referencePrices;

  @override
  double referencePrice(String symbol) => _referencePrices[symbol] ?? 100;

  @override
  Stream<PriceTick> priceStream(
    String symbol, {
    required int ticksPerSecond,
    double? from,
  }) => _feed.ticks(
    startPrices: {symbol: from ?? referencePrice(symbol)},
    ticksPerSecond: ticksPerSecond,
    volatility: 0.0004,
  );
}
