import 'package:demo/features/instruments/data/repositories/static_instrument_repository.dart';
import 'package:demo/features/instruments/data/services/instrument_catalog_service.dart';
import 'package:demo/features/instruments/domain/models/instrument.dart';
import 'package:flutter_sml/flutter_sml.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('StaticInstrumentRepository finds instruments by symbol', () async {
    final repository = StaticInstrumentRepository(
      InstrumentCatalogService(latency: Duration.zero),
    );
    final otp = await repository.getInstrument('OTP');
    expect(otp.getOrThrow().name, 'OTP Bank Nyrt.');
    final missing = await repository.getInstrument('NOPE');
    expect(missing, isA<Failure<Instrument>>());
  });
}
