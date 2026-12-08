import 'dart:async';

import 'package:demo/features/transactions/data/services/transaction_database.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fakes.dart';

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  late TransactionDatabase database;

  setUp(() => database = TransactionDatabase(NativeDatabase.memory()));

  tearDown(() => database.close());

  Future<List<int>> ids({int offset = 0, int limit = 100}) async => [
    for (final row in await database.readPage(offset: offset, limit: limit))
      row.id,
  ];

  test('appends pages after the rows already stored', () async {
    await database.appendPage([transaction(7), transaction(3)], 'a');
    await database.appendPage([transaction(9)], 'b');
    expect(await ids(), [7, 3, 9]);
    expect(await database.count(), 3);
  });

  test('reads a page by offset in list order', () async {
    await database.appendPage([
      for (var id = 0; id < 10; id++) transaction(id),
    ], 'a');
    expect(await ids(offset: 4, limit: 3), [4, 5, 6]);
    expect(await ids(offset: 9, limit: 3), [9]);
  });

  test('replaces every row on refresh', () async {
    await database.appendPage([transaction(1), transaction(2)], 'a');
    await database.replaceAll([transaction(5)], 'b');
    expect(await ids(), [5]);
  });

  test('round-trips a transaction', () async {
    await database.appendPage([transaction(4)], null);
    final row = (await database.readPage(offset: 0, limit: 1)).single;
    final expected = transaction(4);
    expect(row.title, expected.title);
    expect(row.amount, expected.amount);
    expect(row.currency, expected.currency);
    expect(row.bookedAt, expected.bookedAt);
    expect(row.category, expected.category);
  });

  test('keeps the next cursor and whether the end was reached', () async {
    expect(await database.remoteKey(), isNull);
    await database.appendPage([transaction(1)], 'tx_1');
    expect((await database.remoteKey())!.nextCursor, 'tx_1');
    expect((await database.remoteKey())!.endReached, isFalse);
    await database.appendPage([transaction(2)], null);
    expect((await database.remoteKey())!.nextCursor, isNull);
    expect((await database.remoteKey())!.endReached, isTrue);
  });

  test('emits the row count on every write', () async {
    final counts = <int>[];
    final subscription = database.watchCount().listen(counts.add);
    await pumpEventQueue();
    await database.appendPage([transaction(1), transaction(2)], 'a');
    await pumpEventQueue();
    await database.replaceAll([transaction(3)], 'b');
    await pumpEventQueue();
    expect(counts, [0, 2, 1]);
    unawaited(subscription.cancel());
  });
}
