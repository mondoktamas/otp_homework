import 'package:demo/features/market/data/repositories/simulated_market_repository.dart';
import 'package:demo/features/market/data/services/price_feed_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('SimulatedMarketRepository knows its reference prices', () {
    final repository = SimulatedMarketRepository(
      PriceFeedService(),
      referencePrices: {'OTP': 31250, 'MOL': 2900},
    );
    expect(repository.referencePrice('OTP'), 31250);
    expect(repository.referencePrice('UNKNOWN'), 100);
  });
}
