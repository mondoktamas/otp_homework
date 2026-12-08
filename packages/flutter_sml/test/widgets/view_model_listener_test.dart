import 'package:flutter/widgets.dart';
import 'package:flutter_sml/flutter_sml.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/counter_view_model.dart';

void main() {
  setUp(() => ViewModel.observer = const StateObserver());

  testWidgets('calls the listener once per selected change', (tester) async {
    final viewModel = CounterViewModel();
    final calls = <(bool, bool)>[];
    var childBuilds = 0;
    await tester.pumpWidget(
      ViewModelListener<CounterViewModel, bool>(
        viewModel: viewModel,
        select: (vm) => vm.state >= 2,
        listener: (context, previous, next) => calls.add((previous, next)),
        child: Builder(
          builder: (_) {
            childBuilds++;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(calls, isEmpty);

    viewModel.set(1);
    await tester.pump();
    expect(calls, isEmpty);

    viewModel
      ..set(2)
      ..set(3);
    await tester.pump();
    expect(calls, [(false, true)]);

    viewModel.set(0);
    await tester.pump();
    expect(calls, [(false, true), (true, false)]);
    expect(childBuilds, 1);
    viewModel.dispose();
  });

  testWidgets('passes a context that can reach ancestors', (tester) async {
    final viewModel = CounterViewModel();
    BuildContext? received;
    await tester.pumpWidget(
      ViewModelScope<CounterViewModel>.value(
        value: viewModel,
        child: ViewModelListener<CounterViewModel, int>(
          select: (vm) => vm.state,
          listener: (context, previous, next) => received = context,
          child: const SizedBox(),
        ),
      ),
    );
    viewModel.increment();
    await tester.pump();
    expect(ViewModelScope.of<CounterViewModel>(received!), same(viewModel));
    viewModel.dispose();
  });

  testWidgets('switching view models does not fire the listener', (
    tester,
  ) async {
    final first = CounterViewModel();
    final second = CounterViewModel()..set(5);
    final calls = <(int, int)>[];
    Widget app(CounterViewModel viewModel) =>
        ViewModelListener<CounterViewModel, int>(
          viewModel: viewModel,
          select: (vm) => vm.state,
          listener: (context, previous, next) => calls.add((previous, next)),
          child: const SizedBox(),
        );

    await tester.pumpWidget(app(first));
    await tester.pumpWidget(app(second));
    expect(calls, isEmpty);

    second.set(6);
    await tester.pump();
    expect(calls, [(5, 6)]);
    first.dispose();
    second.dispose();
  });
}
