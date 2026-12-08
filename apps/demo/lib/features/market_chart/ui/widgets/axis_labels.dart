import 'package:material_ui/material_ui.dart';

class AxisLabels {
  Map<String, TextPainter> _current = {};
  Map<String, TextPainter> _used = {};
  TextStyle? _style;
  double _maxWidth = 0;

  void begin(TextStyle style, double maxWidth) {
    if (style == _style && maxWidth == _maxWidth) {
      return;
    }
    _style = style;
    _maxWidth = maxWidth;
    _disposeAll(_current);
  }

  TextPainter label(String text) => _used[text] ??=
      _current.remove(text) ??
      (TextPainter(
        text: TextSpan(text: text, style: _style),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout(maxWidth: _maxWidth));

  void end() {
    _disposeAll(_current);
    _current = _used;
    _used = {};
  }

  void dispose() {
    _disposeAll(_current);
    _disposeAll(_used);
  }

  static void _disposeAll(Map<String, TextPainter> painters) {
    for (final painter in painters.values) {
      painter.dispose();
    }
    painters.clear();
  }
}
