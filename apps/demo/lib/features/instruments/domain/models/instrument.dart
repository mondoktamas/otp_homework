import 'package:flutter/foundation.dart';

enum InstrumentType { stock, currency, commodity, marketIndex }

@immutable
final class Instrument {
  const new({
    required this.symbol,
    required this.name,
    required this.type,
    required this.currency,
    required this.referencePrice,
    required this.description,
  });

  final String symbol;
  final String name;
  final InstrumentType type;
  final String currency;
  final double referencePrice;
  final String description;

  @override
  bool operator ==(Object other) =>
      other is Instrument &&
      other.symbol == symbol &&
      other.name == name &&
      other.type == type &&
      other.currency == currency &&
      other.referencePrice == referencePrice &&
      other.description == description;

  @override
  int get hashCode =>
      Object.hash(symbol, name, type, currency, referencePrice, description);

  @override
  String toString() => 'Instrument($symbol)';
}
