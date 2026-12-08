import 'package:flutter/widgets.dart';
import 'package:flutter_sml/flutter_sml.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/counter_view_model.dart';

class _CountingPainter extends CustomPainter {
  new(this.onPaint, Listenable repaint) : super(repaint: repaint);

  final VoidCallback onPaint;

  @override
  void paint(Canvas canvas, Size size) => onPaint();

  @override
  bool shouldRepaint(_CountingPainter oldDelegate) => false;
}

void main() {
  late CounterViewModel viewModel;
  late int builds;
  late int paints;
  Listenable? repaint;

  setUp(() {
    viewModel = CounterViewModel();
    builds = 0;
    paints = 0;
  });

  tearDown(() => viewModel.dispose());

  Widget chart({bool tickers = true}) => TickerMode(
    enabled: tickers,
    child: ViewModelRepaint<CounterViewModel>(
      viewModel: viewModel,
      builder: (_, _, listenable) {
        builds++;
        repaint = listenable;
        return CustomPaint(
          size: const Size.square(10),
          painter: _CountingPainter(() => paints++, listenable),
        );
      },
    ),
  );

  testWidgets('repaints on each notification without rebuilding', (
    tester,
  ) async {
    await tester.pumpWidget(chart());
    viewModel.increment();
    await tester.pump();
    viewModel.increment();
    await tester.pump();
    expect(builds, 1);
    expect(paints, 3);
  });

  testWidgets('stops repainting while tickers are off', (tester) async {
    await tester.pumpWidget(chart());
    await tester.pumpWidget(chart(tickers: false));
    expect(viewModel.isActive, isFalse);
    final before = paints;
    viewModel.increment();
    await tester.pump();
    expect(paints, before);

    await tester.pumpWidget(chart());
    await tester.pump();
    expect(viewModel.isActive, isTrue);
    expect(paints, greaterThan(before));
  });

  testWidgets('finds the view model in scope', (tester) async {
    await tester.pumpWidget(
      ViewModelScope<CounterViewModel>.value(
        value: viewModel,
        child: ViewModelRepaint<CounterViewModel>(
          builder: (_, found, _) =>
              Text('${found.state}', textDirection: TextDirection.ltr),
        ),
      ),
    );
    expect(find.text('0'), findsOneWidget);
    expect(viewModel.isActive, isTrue);
  });

  testWidgets('disposes its notifier', (tester) async {
    await tester.pumpWidget(chart());
    await tester.pumpWidget(const SizedBox());
    expect(viewModel.isActive, isFalse);
    expect(
      () => (repaint! as ChangeNotifier).addListener(() {}),
      throwsFlutterError,
    );
  });
}
