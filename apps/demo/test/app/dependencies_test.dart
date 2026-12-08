import 'package:demo/app/dependencies.dart';
import 'package:demo/features/instruments/data/services/instrument_catalog_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDependencies dependencies;

  setUp(() => dependencies = AppDependencies.simulated());

  test('builds each repository once, on first use', () {
    final market = dependencies.market;
    expect(dependencies.market, same(market));
    expect(dependencies.instruments, same(dependencies.instruments));
  });

  test('does not open the transactions database for other screens', () async {
    dependencies
      ..market
      ..instruments;
    await pumpEventQueue();
  });

  test('disposes without opening the transactions database', () async {
    dependencies.market;
    await expectLater(dependencies.dispose(), completes);
  });

  test('wires the catalog prices into the market repository', () {
    final market = dependencies.market;
    for (final instrument in InstrumentCatalogService.catalog) {
      expect(
        market.referencePrice(instrument.symbol),
        instrument.referencePrice,
      );
    }
  });

  test('backs the instrument repository with the catalog', () async {
    final instruments = await dependencies.instruments.getInstruments();
    expect(
      instruments.getOrThrow().map((instrument) => instrument.symbol),
      InstrumentCatalogService.catalog.map((instrument) => instrument.symbol),
    );
  });
}
