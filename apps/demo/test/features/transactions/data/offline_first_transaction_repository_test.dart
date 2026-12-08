import 'package:demo/features/transactions/data/repositories/offline_first_transaction_repository.dart';
import 'package:demo/features/transactions/data/services/transaction_api_service.dart';
import 'package:demo/features/transactions/data/services/transaction_database.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_sml/flutter_sml.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  late TransactionDatabase database;
  late OfflineFirstTransactionRepository repository;
  final now = DateTime(2026, 12, 8);

  TransactionApiService api() =>
      TransactionApiService(latency: Duration.zero, totalCount: 15, now: now);

  setUp(() {
    database = TransactionDatabase(NativeDatabase.memory());
    repository = OfflineFirstTransactionRepository(
      api: api(),
      database: database,
      pageSize: 10,
    );
  });

  tearDown(() => database.close());

  test('pages are read from the database as domain transactions', () async {
    await repository.refresh();
    expect(await repository.loadNextPage(), const Result.success(true));
    final remote = await api().fetchTransactions(limit: 15);
    expect(await repository.readPage(0), remote.items.sublist(0, 10));
    expect(await repository.readPage(1), remote.items.sublist(10));
    expect(await repository.readPage(2), isEmpty);
  });

  test('refresh resets the cache and the count stream follows', () async {
    final counts = repository.watchCount();
    expect(counts, emitsThrough(10));
    expect(await repository.refresh(), const Result.success(false));
  });

  test('loads 25 rows a page by default', () {
    expect(
      OfflineFirstTransactionRepository(
        api: api(),
        database: database,
      ).pageSize,
      25,
    );
  });
}
