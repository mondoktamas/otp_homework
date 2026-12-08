import 'package:demo/features/instruments/data/services/instrument_catalog_service.dart';
import 'package:demo/features/instruments/domain/models/instrument.dart';
import 'package:demo/features/instruments/domain/repositories/instrument_repository.dart';
import 'package:flutter_sml/flutter_sml.dart';

class StaticInstrumentRepository implements InstrumentRepository {
  new(this._service);

  final InstrumentCatalogService _service;
  List<Instrument>? _cache;

  @override
  Future<Result<List<Instrument>>> getInstruments() async {
    try {
      final instruments = _cache ??= await _service.fetchInstruments();
      return Result.success(instruments);
    } on Exception catch (error, stackTrace) {
      return Result.failure(error, stackTrace);
    }
  }

  @override
  Future<Result<Instrument>> getInstrument(String symbol) async {
    final result = await getInstruments();
    return switch (result) {
      Success(:final value) => _find(value, symbol),
      Failure(:final error, :final stackTrace) => Result.failure(
        error,
        stackTrace,
      ),
    };
  }

  Result<Instrument> _find(List<Instrument> instruments, String symbol) {
    for (final instrument in instruments) {
      if (instrument.symbol == symbol) {
        return Result.success(instrument);
      }
    }
    return Result.failure(StateError('Unknown instrument $symbol'));
  }
}
