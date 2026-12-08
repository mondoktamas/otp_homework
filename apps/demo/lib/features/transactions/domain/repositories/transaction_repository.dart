import 'package:demo/features/transactions/domain/models/transaction.dart';
import 'package:flutter_sml/flutter_sml.dart';

abstract interface class TransactionRepository {
  int get pageSize;

  Stream<int> watchCount();

  Future<List<Transaction>> readPage(int page);

  Future<Result<bool>> loadNextPage();

  Future<Result<bool>> refresh();
}
