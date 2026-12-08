import 'package:demo/features/market/domain/models/price_tick.dart';

abstract interface class MarketRepository {
  double referencePrice(String symbol);

  Stream<PriceTick> priceStream(
    String symbol, {
    required int ticksPerSecond,
    double? from,
  });
}
