import 'package:demo/features/transactions/data/repositories/transaction_remote_mediator.dart';
import 'package:demo/features/transactions/data/services/transaction_api_service.dart';
import 'package:demo/features/transactions/data/services/transaction_database.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_sml/flutter_sml.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fakes.dart';

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  late TransactionDatabase database;

  setUp(() => database = TransactionDatabase(NativeDatabase.memory()));

  tearDown(() => database.close());

  TransactionRemoteMediator mediator() => TransactionRemoteMediator(
    api: TransactionApiService(latency: Duration.zero, totalCount: 25),
    database: database,
    pageSize: 10,
  );

  Future<List<int>> ids() async => [
    for (final row in await database.readPage(offset: 0, limit: 100)) row.id,
  ];

  test('refresh replaces the cache with the first page', () async {
    await database.appendPage([transaction(900)], 'tx_900');
    expect(
      await mediator().load(LoadType.refresh),
      const Result.success(false),
    );
    expect(await ids(), List.generate(10, (id) => id));
    expect((await database.remoteKey())!.nextCursor, 'tx_9');
  });

  test('append continues from the stored cursor until the end', () async {
    final remote = mediator();
    expect(await remote.load(LoadType.append), const Result.success(false));
    expect(await remote.load(LoadType.append), const Result.success(false));
    expect(await remote.load(LoadType.append), const Result.success(true));
    expect(await ids(), List.generate(25, (id) => id));
    expect((await database.remoteKey())!.endReached, isTrue);
  });

  test('append returns without a fetch when the end was reached', () async {
    await database.appendPage([transaction(900)], null);
    expect(await mediator().load(LoadType.append), const Result.success(true));
    expect(await ids(), [900]);
  });

  test('writes nothing when the api rejects the request', () async {
    await database.appendPage([transaction(900)], 'bogus');
    final result = await mediator().load(LoadType.append);
    expect(
      result,
      isA<Failure<bool>>().having(
        (failure) => failure.error,
        'error',
        isA<TransactionApiException>(),
      ),
    );
    expect(await ids(), [900]);
    expect((await database.remoteKey())!.nextCursor, 'bogus');
  });
}
