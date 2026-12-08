import 'package:demo/features/instruments/domain/models/instrument.dart';
import 'package:flutter_sml/flutter_sml.dart';

abstract interface class InstrumentRepository {
  Future<Result<List<Instrument>>> getInstruments();

  Future<Result<Instrument>> getInstrument(String symbol);
}
