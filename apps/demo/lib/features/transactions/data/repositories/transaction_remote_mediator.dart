import 'package:demo/features/transactions/data/services/transaction_api_service.dart';
import 'package:demo/features/transactions/data/services/transaction_database.dart';
import 'package:flutter_sml/flutter_sml.dart';

enum LoadType { refresh, append }

class TransactionRemoteMediator {
  new({required this._api, required this._database, required this.pageSize});

  final TransactionApiService _api;
  final TransactionDatabase _database;
  final int pageSize;

  Future<Result<bool>> load(LoadType type) async {
    try {
      return Result.success(await _load(type));
    } on TransactionApiException catch (error, stackTrace) {
      return Result.failure(error, stackTrace);
    }
  }

  Future<bool> _load(LoadType type) async {
    switch (type) {
      case LoadType.refresh:
        final page = await _api.fetchTransactions(limit: pageSize);
        await _database.replaceAll(page.items, page.nextCursor);
        return page.nextCursor == null;
      case LoadType.append:
        final key = await _database.remoteKey();
        if (key != null && key.endReached) {
          return true;
        }
        final page = await _api.fetchTransactions(
          limit: pageSize,
          after: key?.nextCursor,
        );
        await _database.appendPage(page.items, page.nextCursor);
        return page.nextCursor == null;
    }
  }
}
