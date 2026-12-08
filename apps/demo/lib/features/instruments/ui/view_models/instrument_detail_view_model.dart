import 'dart:async';

import 'package:demo/features/instruments/domain/models/instrument.dart';
import 'package:demo/features/instruments/domain/repositories/instrument_repository.dart';
import 'package:demo/features/market/domain/repositories/market_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_sml/flutter_sml.dart';

@immutable
sealed class InstrumentDetailState {
  const new();
}

final class InstrumentDetailLoading extends InstrumentDetailState {
  const new();

  @override
  bool operator ==(Object other) => other is InstrumentDetailLoading;

  @override
  int get hashCode => (InstrumentDetailLoading).hashCode;

  @override
  String toString() => 'InstrumentDetailLoading()';
}

final class InstrumentDetailLoaded extends InstrumentDetailState {
  const new(this.instrument, {this.livePrice});

  final Instrument instrument;
  final double? livePrice;

  @override
  bool operator ==(Object other) =>
      other is InstrumentDetailLoaded &&
      other.instrument == instrument &&
      other.livePrice == livePrice;

  @override
  int get hashCode => Object.hash(instrument, livePrice);

  @override
  String toString() =>
      'InstrumentDetailLoaded(${instrument.symbol}, $livePrice)';
}

final class InstrumentDetailFailed extends InstrumentDetailState {
  const new(this.error);

  final Object error;

  @override
  bool operator ==(Object other) =>
      other is InstrumentDetailFailed && other.error == error;

  @override
  int get hashCode => error.hashCode;

  @override
  String toString() => 'InstrumentDetailFailed($error)';
}

class InstrumentDetailViewModel extends ViewModel<InstrumentDetailState> {
  new({required this.symbol, required this._instruments, required this._market})
    : super(const InstrumentDetailLoading(), debugLabel: 'Detail($symbol)') {
    unawaited(_load());
  }

  final String symbol;
  final InstrumentRepository _instruments;
  final MarketRepository _market;

  Future<void> retry() async {
    if (state is! InstrumentDetailFailed) {
      return;
    }
    emit(const InstrumentDetailLoading(), cause: 'retry');
    await _load();
  }

  Future<void> _load() async {
    switch (await _instruments.getInstrument(symbol)) {
      case Success(value: final instrument):
        emit(InstrumentDetailLoaded(instrument), cause: 'load');
        listenWhileSubscribed(
          () => _market.priceStream(symbol, ticksPerSecond: 2),
          (tick) =>
              emit(InstrumentDetailLoaded(instrument, livePrice: tick.price)),
          cause: 'livePrice',
        );
      case Failure(:final error):
        emit(InstrumentDetailFailed(error), cause: 'load');
    }
  }
}
