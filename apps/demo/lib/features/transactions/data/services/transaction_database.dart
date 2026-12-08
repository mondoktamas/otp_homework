import 'package:demo/features/transactions/domain/models/transaction.dart';
import 'package:drift/drift.dart';

part 'transaction_database.g.dart';

class TransactionRows extends Table {
  IntColumn get id => integer()();

  IntColumn get position => integer().unique()();

  TextColumn get title => text()();

  RealColumn get amount => real()();

  TextColumn get currency => text()();

  DateTimeColumn get bookedAt => dateTime()();

  IntColumn get category => intEnum<TransactionCategory>()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class RemoteKeys extends Table {
  IntColumn get id => integer()();

  TextColumn get nextCursor => text().nullable()();

  BoolColumn get endReached => boolean()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(tables: [TransactionRows, RemoteKeys])
class TransactionDatabase extends _$TransactionDatabase {
  new(super.e);

  static const int _remoteKeyId = 0;

  @override
  int get schemaVersion => 1;

  Stream<int> watchCount() {
    final count = transactionRows.id.count();
    return (selectOnly(
      transactionRows,
    )..addColumns([count])).map((row) => row.read(count)!).watchSingle();
  }

  Future<int> count() {
    final count = transactionRows.id.count();
    return (selectOnly(
      transactionRows,
    )..addColumns([count])).map((row) => row.read(count)!).getSingle();
  }

  Future<List<TransactionRow>> readPage({
    required int offset,
    required int limit,
  }) =>
      (select(transactionRows)
            ..orderBy([(row) => OrderingTerm.asc(row.position)])
            ..limit(limit, offset: offset))
          .get();

  Future<RemoteKey?> remoteKey() => (select(
    remoteKeys,
  )..where((key) => key.id.equals(_remoteKeyId))).getSingleOrNull();

  Future<void> appendPage(List<Transaction> items, String? nextCursor) =>
      transaction(() async {
        await _insert(items, from: await count());
        await _saveKey(nextCursor);
      });

  Future<void> replaceAll(List<Transaction> items, String? nextCursor) =>
      transaction(() async {
        await delete(transactionRows).go();
        await _insert(items, from: 0);
        await _saveKey(nextCursor);
      });

  Future<void> _insert(List<Transaction> items, {required int from}) =>
      batch((batch) {
        batch.insertAll(transactionRows, [
          for (final (index, item) in items.indexed)
            TransactionRowsCompanion.insert(
              id: Value(item.id),
              position: from + index,
              title: item.title,
              amount: item.amount,
              currency: item.currency,
              bookedAt: item.bookedAt,
              category: item.category,
            ),
        ]);
      });

  Future<void> _saveKey(String? nextCursor) =>
      into(remoteKeys).insertOnConflictUpdate(
        RemoteKeysCompanion.insert(
          id: const Value(_remoteKeyId),
          nextCursor: Value(nextCursor),
          endReached: nextCursor == null,
        ),
      );
}
