import 'dart:math';

import 'package:intl/intl.dart';

abstract final class Formatters {
  static final NumberFormat _whole = NumberFormat('#,##0');
  static final NumberFormat _two = NumberFormat('#,##0.00');
  static final NumberFormat _four = NumberFormat('#,##0.0000');
  static final Map<int, NumberFormat> _axis = {};
  static final DateFormat _date = DateFormat('MMM d, HH:mm');

  static String price(double value) {
    final magnitude = value.abs();
    if (magnitude >= 1000) {
      return _whole.format(value);
    }
    if (magnitude >= 10) {
      return _two.format(value);
    }
    return _four.format(value);
  }

  static String axisPrice(double value, double step) {
    var decimals = 0;
    while (decimals < 8 && !_isWhole(step * pow(10, decimals))) {
      decimals++;
    }
    return _axis
        .putIfAbsent(
          decimals,
          () =>
              NumberFormat('#,##0${decimals > 0 ? '.' : ''}${'0' * decimals}'),
        )
        .format(value);
  }

  static bool _isWhole(double value) =>
      (value - value.roundToDouble()).abs() <= 1e-6 * max(1, value.abs());

  static String money(double value, String currency) =>
      '${value > 0 ? '+' : ''}${_whole.format(value)} $currency';

  static String count(int value) => _whole.format(value);

  static String date(DateTime value) => _date.format(value);
}
