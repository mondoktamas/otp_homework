import 'package:flutter/widgets.dart';
import 'package:flutter_sml/flutter_sml.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/counter_view_model.dart';

void main() {
  late CounterViewModel viewModel;
  late List<String> log;

  setUp(() {
    ViewModel.observer = const StateObserver();
    viewModel = CounterViewModel();
    log = [];
  });

  tearDown(() => viewModel.dispose());

  Widget consumer({CounterViewModel? explicit, bool tickers = true}) =>
      Directionality(
        textDirection: TextDirection.ltr,
        child: TickerMode(
          enabled: tickers,
          child: ViewModelConsumer<CounterViewModel, bool>(
            viewModel: explicit ?? viewModel,
            select: (vm) => vm.state >= 2,
            listener: (context, previous, next) =>
                log.add('listen $previous -> $next'),
            builder: (context, vm) {
              log.add('build ${vm.state}');
              return Text('${vm.state}');
            },
          ),
        ),
      );

  testWidgets('rebuilds on every change', (tester) async {
    await tester.pumpWidget(consumer());
    viewModel.set(1);
    await tester.pump();
    expect(find.text('1'), findsOneWidget);
    expect(log, ['build 0', 'build 1']);
  });

  testWidgets('calls the listener for selected changes, before the rebuild', (
    tester,
  ) async {
    await tester.pumpWidget(consumer());
    viewModel.set(3);
    await tester.pump();
    viewModel.set(4);
    await tester.pump();
    viewModel.set(0);
    await tester.pump();
    expect(log, [
      'build 0',
      'listen false -> true',
      'build 3',
      'build 4',
      'listen true -> false',
      'build 0',
    ]);
  });

  testWidgets('finds the view model in scope and passes a usable context', (
    tester,
  ) async {
    BuildContext? received;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ViewModelScope<CounterViewModel>.value(
          value: viewModel,
          child: ViewModelConsumer<CounterViewModel, int>(
            select: (vm) => vm.state,
            listener: (context, previous, next) => received = context,
            builder: (context, vm) => Text('${vm.state}'),
          ),
        ),
      ),
    );
    viewModel.increment();
    await tester.pump();
    expect(find.text('1'), findsOneWidget);
    expect(ViewModelScope.of<CounterViewModel>(received!), same(viewModel));
  });

  testWidgets('switching view models rebuilds without firing the listener', (
    tester,
  ) async {
    final other = CounterViewModel()..set(5);
    addTearDown(other.dispose);
    await tester.pumpWidget(consumer());
    await tester.pumpWidget(consumer(explicit: other));
    expect(find.text('5'), findsOneWidget);
    expect(log.where((entry) => entry.startsWith('listen')), isEmpty);

    other.set(1);
    await tester.pump();
    expect(log.last, 'build 1');
    expect(log, contains('listen true -> false'));
    expect(viewModel.isActive, isFalse);
  });

  testWidgets('pauses while hidden and catches up once when shown', (
    tester,
  ) async {
    await tester.pumpWidget(consumer());
    await tester.pumpWidget(consumer(tickers: false));
    expect(viewModel.isActive, isFalse);
    log.clear();
    viewModel
      ..set(2)
      ..set(3);
    await tester.pump();
    expect(log, isEmpty);

    await tester.pumpWidget(consumer());
    await tester.pump();
    expect(viewModel.isActive, isTrue);
    expect(log.where((entry) => entry.startsWith('listen')), [
      'listen false -> true',
    ]);
    expect(find.text('3'), findsOneWidget);
  });
}
