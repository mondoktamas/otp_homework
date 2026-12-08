import 'dart:math';

import 'package:demo/features/transactions/domain/models/transaction.dart';

class TransactionApiException implements Exception {
  const new(this.message);

  final String message;

  @override
  String toString() => message;
}

final class TransactionApiPage {
  const new({required this.items, this.nextCursor});

  final List<Transaction> items;
  final String? nextCursor;
}

class TransactionApiService {
  new({
    this.latency = const Duration(milliseconds: 700),
    this.totalCount = 10000,
    DateTime? now,
  }) : _now = now ?? DateTime.now();

  final Duration latency;
  final int totalCount;
  final DateTime _now;

  static const String _cursorPrefix = 'tx_';

  static const List<(String, TransactionCategory, double)> _templates = [
    ('Spar Market', TransactionCategory.groceries, -8450),
    ('BKK monthly pass', TransactionCategory.transport, -8950),
    ('Salary', TransactionCategory.salary, 685000),
    ('ELMŰ electricity', TransactionCategory.utilities, -14320),
    ('Cinema City', TransactionCategory.leisure, -5200),
    ('Lidl', TransactionCategory.groceries, -12780),
    ('MOL fuel', TransactionCategory.transport, -21400),
    ('Netflix', TransactionCategory.leisure, -4490),
    ('Főtáv heating', TransactionCategory.utilities, -9870),
    ('Bolt ride', TransactionCategory.transport, -3150),
  ];

  Future<TransactionApiPage> fetchTransactions({
    required int limit,
    String? after,
  }) async {
    await Future<void>.delayed(latency);
    final start = after == null ? 0 : _decode(after) + 1;
    final end = min(start + limit, totalCount);
    final items = [for (var id = start; id < end; id++) _transaction(id)];
    return TransactionApiPage(
      items: items,
      nextCursor: end < totalCount ? '$_cursorPrefix${end - 1}' : null,
    );
  }

  static int _decode(String cursor) {
    final id = cursor.startsWith(_cursorPrefix)
        ? int.tryParse(cursor.substring(_cursorPrefix.length))
        : null;
    if (id == null) {
      throw TransactionApiException('Invalid cursor: $cursor');
    }
    return id;
  }

  Transaction _transaction(int id) {
    final (title, category, baseAmount) = _templates[id % _templates.length];
    final variation = 1 + ((id * 37) % 21 - 10) / 100;
    return Transaction(
      id: id,
      title: title,
      amount: (baseAmount * variation).roundToDouble(),
      currency: 'HUF',
      bookedAt: _now.subtract(Duration(hours: id * 7)),
      category: category,
    );
  }
}
