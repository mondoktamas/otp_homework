import 'package:demo/features/instruments/data/repositories/static_instrument_repository.dart';
import 'package:demo/features/instruments/data/services/instrument_catalog_service.dart';
import 'package:demo/features/instruments/domain/repositories/instrument_repository.dart';
import 'package:demo/features/market/data/repositories/simulated_market_repository.dart';
import 'package:demo/features/market/data/services/price_feed_service.dart';
import 'package:demo/features/market/domain/repositories/market_repository.dart';
import 'package:demo/features/transactions/data/repositories/offline_first_transaction_repository.dart';
import 'package:demo/features/transactions/data/services/transaction_api_service.dart';
import 'package:demo/features/transactions/data/services/transaction_database.dart';
import 'package:demo/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/widgets.dart';

abstract interface class AppDependencies {
  factory simulated() = _SimulatedDependencies;

  InstrumentRepository get instruments;
  MarketRepository get market;
  TransactionRepository get transactions;

  Future<void> dispose();
}

final class _SimulatedDependencies implements AppDependencies {
  late final InstrumentCatalogService _catalog = InstrumentCatalogService();

  TransactionDatabase? _openedDatabase;

  late final TransactionDatabase _transactionDatabase = _openedDatabase =
      TransactionDatabase(driftDatabase(name: 'transactions'));

  @override
  late final InstrumentRepository instruments = StaticInstrumentRepository(
    _catalog,
  );

  @override
  late final MarketRepository market = SimulatedMarketRepository(
    PriceFeedService(),
    referencePrices: {
      for (final instrument in InstrumentCatalogService.catalog)
        instrument.symbol: instrument.referencePrice,
    },
  );

  @override
  late final TransactionRepository transactions =
      OfflineFirstTransactionRepository(
        api: TransactionApiService(),
        database: _transactionDatabase,
      );

  @override
  Future<void> dispose() async => await _openedDatabase?.close();
}

class DependencyScope extends InheritedWidget {
  const new({required this.dependencies, required super.child, super.key});

  final AppDependencies dependencies;

  static AppDependencies of(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<DependencyScope>();
    assert(scope != null, 'No DependencyScope found in context');
    return scope!.dependencies;
  }

  @override
  bool updateShouldNotify(DependencyScope oldWidget) =>
      !identical(oldWidget.dependencies, dependencies);
}

extension DependencyContext on BuildContext {
  AppDependencies get dependencies => DependencyScope.of(this);
}
