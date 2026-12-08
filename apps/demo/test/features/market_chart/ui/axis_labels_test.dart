import 'package:demo/features/market_chart/ui/widgets/axis_labels.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const style = TextStyle(fontSize: 10);
  late AxisLabels labels;

  setUp(() => labels = AxisLabels());

  tearDown(() => labels.dispose());

  TextPainter frame(String text, {TextStyle textStyle = style}) {
    labels.begin(textStyle, 56);
    final painter = labels.label(text);
    labels.end();
    return painter;
  }

  test('lays out a label with the given style and width', () {
    labels.begin(style, 56);
    final painter = labels.label('100');
    labels.end();
    expect(painter.text, const TextSpan(text: '100', style: style));
    expect(painter.width, lessThanOrEqualTo(56));
  });

  test('reuses a label across frames', () {
    final first = frame('100');
    expect(frame('100'), same(first));
    expect(first.debugDisposed, isFalse);
  });

  test('reuses a label within a frame', () {
    labels.begin(style, 56);
    expect(labels.label('100'), same(labels.label('100')));
    labels.end();
  });

  test('disposes labels no longer shown', () {
    final first = frame('100');
    frame('200');
    expect(first.debugDisposed, isTrue);
  });

  test('lays out again when the style changes', () {
    final first = frame('100');
    final restyled = frame('100', textStyle: const TextStyle(fontSize: 20));
    expect(restyled, isNot(same(first)));
    expect(first.debugDisposed, isTrue);
  });

  test('disposes every label it holds', () {
    final shown = frame('100');
    labels
      ..begin(style, 56)
      ..label('200');
    final pending = labels.label('300');
    labels.dispose();
    expect(shown.debugDisposed, isTrue);
    expect(pending.debugDisposed, isTrue);
    labels = AxisLabels();
  });
}
