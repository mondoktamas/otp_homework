import 'package:demo/features/transactions/data/services/transaction_api_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TransactionApiService', () {
    TransactionApiService api() =>
        TransactionApiService(latency: Duration.zero, totalCount: 30);

    test('pages through the transactions by cursor', () async {
      final service = api();
      final first = await service.fetchTransactions(limit: 25);
      final second = await service.fetchTransactions(
        limit: 25,
        after: first.nextCursor,
      );
      expect(first.items, hasLength(25));
      expect(first.nextCursor, 'tx_24');
      expect(second.items.map((item) => item.id), [25, 26, 27, 28, 29]);
      expect(second.nextCursor, isNull);
    });

    test('rejects a cursor it did not issue', () {
      for (final cursor in ['25', 'tx_x']) {
        expect(
          api().fetchTransactions(limit: 5, after: cursor),
          throwsA(
            isA<TransactionApiException>().having(
              (error) => error.toString(),
              'message',
              'Invalid cursor: $cursor',
            ),
          ),
        );
      }
    });
  });
}
