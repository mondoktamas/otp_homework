import 'package:demo/features/market_chart/ui/view_models/price_series.dart';
import 'package:demo/features/market_chart/ui/widgets/axis_labels.dart';
import 'package:demo/features/market_chart/ui/widgets/paint_counter.dart';
import 'package:demo/features/market_chart/ui/widgets/series_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<PaintCounter> pumpChart(
    WidgetTester tester,
    PriceSeries series,
    Listenable repaint,
  ) async {
    final paints = PaintCounter();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SeriesChart(
            series: series,
            openPrice: 100,
            repaint: repaint,
            paints: paints,
          ),
        ),
      ),
    );
    return paints;
  }

  testWidgets('repaints only when its listenable notifies', (tester) async {
    final series = PriceSeries(300)
      ..add(100)
      ..add(101);
    final repaint = ValueNotifier(0);
    addTearDown(repaint.dispose);
    final paints = await pumpChart(tester, series, repaint);
    final first = paints.count;
    expect(first, 1);

    await tester.pump(const Duration(milliseconds: 16));
    expect(paints.count, first);
    expect(tester.binding.hasScheduledFrame, isFalse);

    for (var i = 0; i < 50; i++) {
      series.add(100.0 + i);
    }
    repaint.value++;
    repaint.value++;
    await tester.pump();
    expect(paints.count, first + 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('draws nothing until it has two prices', (tester) async {
    final repaint = ValueNotifier(0);
    addTearDown(repaint.dispose);
    final series = PriceSeries(300);
    await pumpChart(tester, series, repaint);
    expect(tester.takeException(), isNull);

    series
      ..add(99)
      ..add(98);
    repaint.value++;
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('draws without a paint counter', (tester) async {
    final repaint = ValueNotifier(0);
    addTearDown(repaint.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: SeriesChart(
          series: PriceSeries(300)
            ..add(100)
            ..add(105),
          openPrice: 100,
          repaint: repaint,
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  test('repaints when its inputs change', () {
    final series = PriceSeries(3);
    final labels = AxisLabels();
    addTearDown(labels.dispose);
    SeriesPainter painter({
      PriceSeries? source,
      double open = 100,
      Color grid = Colors.grey,
      Color openColor = Colors.black,
      TextStyle style = const TextStyle(),
    }) => SeriesPainter(
      series: source ?? series,
      openPrice: open,
      labels: labels,
      gridColor: grid,
      openColor: openColor,
      labelStyle: style,
    );
    final base = painter();
    expect(painter().shouldRepaint(base), isFalse);
    expect(painter(source: PriceSeries(3)).shouldRepaint(base), isTrue);
    expect(painter(open: 101).shouldRepaint(base), isTrue);
    expect(painter(grid: Colors.red).shouldRepaint(base), isTrue);
    expect(painter(openColor: Colors.red).shouldRepaint(base), isTrue);
    expect(
      painter(style: const TextStyle(fontSize: 3)).shouldRepaint(base),
      isTrue,
    );
  });

  test('picks round grid steps', () {
    expect(SeriesPainter.niceStep(0.7), 1);
    expect(SeriesPainter.niceStep(1), 1);
    expect(SeriesPainter.niceStep(1.3), 2);
    expect(SeriesPainter.niceStep(3), 5);
    expect(SeriesPainter.niceStep(7), 10);
    expect(SeriesPainter.niceStep(23), 50);
    expect(SeriesPainter.niceStep(0.03), closeTo(0.05, 1e-12));
  });
}
