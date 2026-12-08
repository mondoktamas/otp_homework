import 'dart:async';
import 'dart:math';

import 'package:demo/app/dependencies.dart';
import 'package:demo/features/instruments/domain/models/instrument.dart';
import 'package:demo/features/instruments/domain/repositories/instrument_repository.dart';
import 'package:demo/features/market/domain/models/price_tick.dart';
import 'package:demo/features/market/domain/repositories/market_repository.dart';
import 'package:demo/features/transactions/domain/models/transaction.dart';
import 'package:demo/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:flutter_sml/flutter_sml.dart';
import 'package:mocktail/mocktail.dart';

class MockInstrumentRepository extends Mock implements InstrumentRepository;

class FakeMarketRepository implements MarketRepository {
  final Map<String, StreamController<PriceTick>> feeds = {};
  final List<(String, int)> requestedStreams = [];
  final List<double?> requestedStarts = [];

  @override
  double referencePrice(String symbol) => symbol == 'OTP' ? 100 : 50;

  @override
  Stream<PriceTick> priceStream(
    String symbol, {
    required int ticksPerSecond,
    double? from,
  }) {
    requestedStreams.add((symbol, ticksPerSecond));
    requestedStarts.add(from);
    return (feeds[symbol] ??= StreamController<PriceTick>.broadcast()).stream;
  }

  void tick(String symbol, double price) => feeds[symbol]?.add(
    PriceTick(symbol: symbol, price: price, time: DateTime(2026)),
  );
}

const otp = Instrument(
  symbol: 'OTP',
  name: 'OTP Bank Nyrt.',
  type: InstrumentType.stock,
  currency: 'HUF',
  referencePrice: 100,
  description: 'Bank',
);

const eurHuf = Instrument(
  symbol: 'EURHUF',
  name: 'Euro / Hungarian Forint',
  type: InstrumentType.currency,
  currency: 'HUF',
  referencePrice: 400,
  description: 'FX',
);

Transaction transaction(int id) => Transaction(
  id: id,
  title: 'Item $id',
  amount: id.isEven ? -1000 : 2000,
  currency: 'HUF',
  bookedAt: DateTime(2026, 12, 2),
  category: TransactionCategory.groceries,
);

class TransactionTimeout implements Exception {
  const new();

  @override
  String toString() => 'Network timeout';
}

class FakeTransactionRepository implements TransactionRepository {
  new({this.pageSize = 10, this.total = 1000, int? refreshSize})
    : refreshSize = refreshSize ?? pageSize;

  @override
  final int pageSize;
  final int total;
  final int refreshSize;
  final List<Transaction> rows = [];
  final List<int> reads = [];
  final Map<int, Completer<void>> heldReads = {};
  final StreamController<int> _changes = StreamController<int>.broadcast();
  bool holdReads = false;
  Exception? readFailure;
  Object? appendFailure;
  Object? refreshFailure;
  Completer<void>? remoteGate;
  int appendCalls = 0;
  int refreshCalls = 0;

  bool get watched => _changes.hasListener;

  @override
  Stream<int> watchCount() {
    StreamSubscription<int>? changes;
    late final StreamController<int> controller;
    controller = StreamController<int>(
      onListen: () {
        controller.add(rows.length);
        changes = _changes.stream.listen(controller.add);
      },
      onCancel: () => changes?.cancel(),
    );
    return controller.stream;
  }

  @override
  Future<List<Transaction>> readPage(int page) async {
    reads.add(page);
    if (holdReads) {
      await (heldReads[page] = Completer<void>()).future;
    }
    final failure = readFailure;
    if (failure != null) {
      throw failure;
    }
    final start = min(page * pageSize, rows.length);
    return rows.sublist(start, min(start + pageSize, rows.length));
  }

  void releaseRead(int page) => heldReads.remove(page)!.complete();

  @override
  Future<Result<bool>> loadNextPage() async {
    appendCalls++;
    await remoteGate?.future;
    final failure = appendFailure;
    if (failure != null) {
      return Result.failure(failure);
    }
    final end = min(rows.length + pageSize, total);
    seed([...rows, for (var id = rows.length; id < end; id++) transaction(id)]);
    return Result.success(rows.length >= total);
  }

  @override
  Future<Result<bool>> refresh() async {
    refreshCalls++;
    await remoteGate?.future;
    final failure = refreshFailure;
    if (failure != null) {
      return Result.failure(failure);
    }
    seed(List.generate(min(refreshSize, total), transaction));
    return Result.success(rows.length >= total);
  }

  void seed(List<Transaction> next) {
    rows
      ..clear()
      ..addAll(next);
    _changes.add(rows.length);
  }
}

final class FakeDependencies implements AppDependencies {
  new({
    InstrumentRepository? instruments,
    MarketRepository? market,
    TransactionRepository? transactions,
  }) : instruments = instruments ?? MockInstrumentRepository(),
       market = market ?? FakeMarketRepository(),
       transactions = transactions ?? FakeTransactionRepository();

  @override
  final InstrumentRepository instruments;

  @override
  final MarketRepository market;

  @override
  final TransactionRepository transactions;

  bool disposed = false;

  @override
  Future<void> dispose() async => disposed = true;
}

Future<void> flushMicrotasks() => Future<void>.delayed(Duration.zero);

Result<T> success<T>(T value) => Result.success(value);
