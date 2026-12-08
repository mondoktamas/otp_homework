import 'package:demo/features/transactions/data/repositories/transaction_remote_mediator.dart';
import 'package:demo/features/transactions/data/services/transaction_api_service.dart';
import 'package:demo/features/transactions/data/services/transaction_database.dart';
import 'package:demo/features/transactions/domain/models/transaction.dart';
import 'package:demo/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:flutter_sml/flutter_sml.dart';

class OfflineFirstTransactionRepository implements TransactionRepository {
  new({
    required TransactionApiService api,
    required this._database,
    this.pageSize = 25,
  }) : _mediator = TransactionRemoteMediator(
         api: api,
         database: _database,
         pageSize: pageSize,
       );

  final TransactionDatabase _database;
  final TransactionRemoteMediator _mediator;

  @override
  final int pageSize;

  @override
  Stream<int> watchCount() => _database.watchCount();

  @override
  Future<List<Transaction>> readPage(int page) async => [
    for (final row in await _database.readPage(
      offset: page * pageSize,
      limit: pageSize,
    ))
      Transaction(
        id: row.id,
        title: row.title,
        amount: row.amount,
        currency: row.currency,
        bookedAt: row.bookedAt,
        category: row.category,
      ),
  ];

  @override
  Future<Result<bool>> loadNextPage() => _mediator.load(LoadType.append);

  @override
  Future<Result<bool>> refresh() => _mediator.load(LoadType.refresh);
}
