import 'dart:async';

import 'package:demo/features/instruments/domain/models/instrument.dart';
import 'package:demo/features/instruments/domain/repositories/instrument_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_sml/flutter_sml.dart';

@immutable
sealed class InstrumentsState {
  const new();
}

final class InstrumentsLoading extends InstrumentsState {
  const new();

  @override
  bool operator ==(Object other) => other is InstrumentsLoading;

  @override
  int get hashCode => (InstrumentsLoading).hashCode;

  @override
  String toString() => 'InstrumentsLoading()';
}

final class InstrumentsLoaded extends InstrumentsState {
  const new(this.instruments);

  final List<Instrument> instruments;

  @override
  bool operator ==(Object other) =>
      other is InstrumentsLoaded && listEquals(other.instruments, instruments);

  @override
  int get hashCode => Object.hashAll(instruments);

  @override
  String toString() => 'InstrumentsLoaded(${instruments.length} instruments)';
}

final class InstrumentsFailed extends InstrumentsState {
  const new(this.error);

  final Object error;

  @override
  bool operator ==(Object other) =>
      other is InstrumentsFailed && other.error == error;

  @override
  int get hashCode => error.hashCode;

  @override
  String toString() => 'InstrumentsFailed($error)';
}

class InstrumentsViewModel extends ViewModel<InstrumentsState> {
  new(this._repository) : super(const InstrumentsLoading()) {
    unawaited(_load());
  }

  final InstrumentRepository _repository;

  Future<void> retry() async {
    if (state is! InstrumentsFailed) {
      return;
    }
    emit(const InstrumentsLoading(), cause: 'retry');
    await _load();
  }

  Future<void> _load() async {
    final result = await _repository.getInstruments();
    emit(switch (result) {
      Success(:final value) => InstrumentsLoaded(value),
      Failure(:final error) => InstrumentsFailed(error),
    }, cause: 'load');
  }
}
