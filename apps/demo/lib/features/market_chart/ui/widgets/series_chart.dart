import 'dart:math';

import 'package:demo/core/ui/formatters.dart';
import 'package:demo/core/ui/theme.dart';
import 'package:demo/features/market_chart/ui/view_models/price_series.dart';
import 'package:demo/features/market_chart/ui/widgets/axis_labels.dart';
import 'package:demo/features/market_chart/ui/widgets/paint_counter.dart';
import 'package:material_ui/material_ui.dart';

class SeriesChart extends StatefulWidget {
  const new({
    required this.series,
    required this.openPrice,
    required this.repaint,
    this.paints,
    super.key,
  });

  final PriceSeries series;
  final double openPrice;
  final Listenable repaint;
  final PaintCounter? paints;

  @override
  State<SeriesChart> createState() => _SeriesChartState();
}

class _SeriesChartState extends State<SeriesChart> {
  final AxisLabels _labels = AxisLabels();

  @override
  void dispose() {
    _labels.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: SeriesPainter(
          series: widget.series,
          openPrice: widget.openPrice,
          labels: _labels,
          paints: widget.paints,
          gridColor: theme.colorScheme.outlineVariant,
          openColor: theme.colorScheme.outline,
          labelStyle:
              theme.textTheme.labelSmall?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ) ??
              const TextStyle(),
          repaint: widget.repaint,
        ),
      ),
    );
  }
}

class SeriesPainter extends CustomPainter {
  new({
    required this.series,
    required this.openPrice,
    required this.labels,
    required this.gridColor,
    required this.openColor,
    required this.labelStyle,
    this.paints,
    super.repaint,
  });

  static const int gridLines = 6;
  static const double axisReservedSize = 56;

  final PriceSeries series;
  final double openPrice;
  final AxisLabels labels;
  final PaintCounter? paints;
  final Color gridColor;
  final Color openColor;
  final TextStyle labelStyle;

  @override
  void paint(Canvas canvas, Size size) {
    paints?.increment();
    final length = series.length;
    if (length < 2) {
      return;
    }
    final (:low, :high) = series.range();
    final padding = (high - low) * 0.1 + openPrice * 0.0001;
    final minY = low - padding;
    final maxY = high + padding;
    final width = size.width - axisReservedSize;
    double y(double value) =>
        size.height - (value - minY) / (maxY - minY) * size.height;

    final step = niceStep((maxY - minY) / gridLines);
    final grid = Path();
    labels.begin(labelStyle, axisReservedSize);
    for (var value = (minY / step).ceil() * step; value < maxY; value += step) {
      final dy = y(value);
      _dash(grid, dy, width);
      final label = labels.label(Formatters.axisPrice(value, step));
      label.paint(canvas, Offset(width + 4, dy - label.height / 2));
    }
    labels.end();
    canvas
      ..drawPath(grid, _dashPaint(gridColor))
      ..drawPath(_dash(Path(), y(openPrice), width), _dashPaint(openColor));

    final dx = width / (series.capacity - 1);
    final line = Path()..moveTo(0, y(series[0]));
    for (var i = 1; i < length; i++) {
      line.lineTo(i * dx, y(series[i]));
    }
    final color = series[length - 1] >= openPrice
        ? AppColors.up
        : AppColors.down;
    final fill = Path.from(line)
      ..lineTo((length - 1) * dx, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas
      ..drawPath(fill, Paint()..color = color.withValues(alpha: 0.12))
      ..drawPath(
        line,
        Paint()
          ..color = color
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke,
      );
  }

  Path _dash(Path path, double dy, double width) {
    for (var x = 0.0; x < width; x += 8) {
      path
        ..moveTo(x, dy)
        ..lineTo(min(x + 4, width), dy);
    }
    return path;
  }

  Paint _dashPaint(Color color) => Paint()
    ..color = color
    ..strokeWidth = 1
    ..style = PaintingStyle.stroke;

  static double niceStep(double raw) {
    var magnitude = 1.0;
    while (magnitude * 10 <= raw) {
      magnitude *= 10;
    }
    while (magnitude > raw) {
      magnitude /= 10;
    }
    for (final factor in const [1, 2, 5]) {
      if (factor * magnitude >= raw) {
        return factor * magnitude;
      }
    }
    return 10 * magnitude;
  }

  @override
  bool shouldRepaint(SeriesPainter oldDelegate) =>
      !identical(oldDelegate.series, series) ||
      oldDelegate.openPrice != openPrice ||
      oldDelegate.gridColor != gridColor ||
      oldDelegate.openColor != openColor ||
      oldDelegate.labelStyle != labelStyle;
}
