import 'package:demo/features/market_chart/ui/view_models/price_series.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('keeps values in order until it is full', () {
    final series = PriceSeries(3)
      ..add(1)
      ..add(2);
    expect(series.length, 2);
    expect(series.version, 2);
    expect([series[0], series[1]], [1, 2]);
  });

  test('overwrites the oldest value once full', () {
    final series = PriceSeries(3);
    for (var i = 1; i <= 5; i++) {
      series.add(i.toDouble());
    }
    expect(series.length, 3);
    expect(series.version, 5);
    expect([series[0], series[1], series[2]], [3, 4, 5]);
  });

  test('rejects an index outside the stored values', () {
    final series = PriceSeries(3)..add(1);
    expect(() => series[1], throwsRangeError);
    expect(() => series[-1], throwsRangeError);
  });

  test('finds the low and the high', () {
    final series = PriceSeries(4)
      ..add(5)
      ..add(2)
      ..add(9)
      ..add(4)
      ..add(3);
    expect(series.range(), (low: 2, high: 9));
  });

  test('has an empty range without values', () {
    expect(PriceSeries(2).range(), (
      low: double.infinity,
      high: double.negativeInfinity,
    ));
  });
}
