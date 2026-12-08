import 'package:flutter/foundation.dart';

@immutable
final class PriceTick {
  const new({required this.symbol, required this.price, required this.time});

  final String symbol;
  final double price;
  final DateTime time;

  @override
  bool operator ==(Object other) =>
      other is PriceTick &&
      other.symbol == symbol &&
      other.price == price &&
      other.time == time;

  @override
  int get hashCode => Object.hash(symbol, price, time);

  @override
  String toString() => 'PriceTick($symbol, $price)';
}
