import 'package:flutter/widgets.dart';
import 'package:flutter_sml/flutter_sml.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/counter_view_model.dart';

void main() {
  setUp(() => ViewModel.observer = const StateObserver());

  Widget selector(
    CounterViewModel? viewModel,
    bool Function(CounterViewModel viewModel) select,
    void Function() onBuild,
  ) => ViewModelSelector<CounterViewModel, bool>(
    viewModel: viewModel,
    selector: select,
    builder: (context, value) {
      onBuild();
      return Text('$value', textDirection: TextDirection.ltr);
    },
  );

  testWidgets('rebuilds only when the selected value changes', (tester) async {
    final viewModel = CounterViewModel();
    var builds = 0;
    await tester.pumpWidget(
      selector(viewModel, (vm) => vm.state.isEven, () => builds++),
    );
    expect(find.text('true'), findsOneWidget);
    expect(builds, 1);

    viewModel.set(2);
    await tester.pump();
    expect(builds, 1);

    viewModel.set(3);
    await tester.pump();
    expect(find.text('false'), findsOneWidget);
    expect(builds, 2);
    viewModel.dispose();
  });

  testWidgets('finds the view model in the nearest scope', (tester) async {
    late CounterViewModel viewModel;
    await tester.pumpWidget(
      ViewModelScope<CounterViewModel>(
        create: (_) => viewModel = CounterViewModel(),
        child: selector(null, (vm) => vm.state > 0, () {}),
      ),
    );
    expect(find.text('false'), findsOneWidget);
    viewModel.increment();
    await tester.pump();
    expect(find.text('true'), findsOneWidget);
  });

  testWidgets('a new selector is applied on rebuild', (tester) async {
    final viewModel = CounterViewModel()..set(1);
    await tester.pumpWidget(selector(viewModel, (vm) => vm.state > 0, () {}));
    expect(find.text('true'), findsOneWidget);
    await tester.pumpWidget(selector(viewModel, (vm) => vm.state > 5, () {}));
    expect(find.text('false'), findsOneWidget);
    viewModel.dispose();
  });

  testWidgets('switching view models reselects from the new one', (
    tester,
  ) async {
    final first = CounterViewModel();
    final second = CounterViewModel()..set(1);
    var builds = 0;
    await tester.pumpWidget(
      selector(first, (vm) => vm.state.isEven, () => builds++),
    );
    await tester.pumpWidget(
      selector(second, (vm) => vm.state.isEven, () => builds++),
    );
    expect(find.text('false'), findsOneWidget);

    final buildsBefore = builds;
    first.set(1);
    await tester.pump();
    expect(builds, buildsBefore);
    first.dispose();
    second.dispose();
  });
}
