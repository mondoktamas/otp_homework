import 'package:flutter/foundation.dart';

enum TransactionCategory { groceries, transport, salary, utilities, leisure }

@immutable
final class Transaction {
  const new({
    required this.id,
    required this.title,
    required this.amount,
    required this.currency,
    required this.bookedAt,
    required this.category,
  });

  final int id;
  final String title;
  final double amount;
  final String currency;
  final DateTime bookedAt;
  final TransactionCategory category;

  bool get isIncome => amount > 0;

  @override
  bool operator ==(Object other) =>
      other is Transaction &&
      other.id == id &&
      other.title == title &&
      other.amount == amount &&
      other.currency == currency &&
      other.bookedAt == bookedAt &&
      other.category == category;

  @override
  int get hashCode =>
      Object.hash(id, title, amount, currency, bookedAt, category);

  @override
  String toString() => 'Transaction($id, $title, $amount)';
}
