import 'package:flutter/widgets.dart';
import 'package:flutter_sml/flutter_sml.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/counter_view_model.dart';

Widget _text(BuildContext context, CounterViewModel viewModel) =>
    Text('${viewModel.state}', textDirection: TextDirection.ltr);

void main() {
  setUp(() => ViewModel.observer = const StateObserver());

  testWidgets('rebuilds on every notification', (tester) async {
    final viewModel = CounterViewModel();
    var builds = 0;
    await tester.pumpWidget(
      ViewModelBuilder<CounterViewModel>(
        viewModel: viewModel,
        builder: (context, viewModel) {
          builds++;
          return _text(context, viewModel);
        },
      ),
    );
    expect(find.text('0'), findsOneWidget);

    viewModel.increment();
    await tester.pump();
    expect(find.text('1'), findsOneWidget);
    expect(builds, 2);

    await tester.pump();
    expect(builds, 2);
    viewModel.dispose();
  });

  testWidgets('finds the view model in the nearest scope', (tester) async {
    late CounterViewModel viewModel;
    await tester.pumpWidget(
      ViewModelScope<CounterViewModel>(
        create: (_) => viewModel = CounterViewModel()..set(5),
        child: const ViewModelBuilder<CounterViewModel>(builder: _text),
      ),
    );
    expect(find.text('5'), findsOneWidget);
    viewModel.increment();
    await tester.pump();
    expect(find.text('6'), findsOneWidget);
  });

  testWidgets('switches to a new view model and ignores the old one', (
    tester,
  ) async {
    final first = CounterViewModel();
    final second = CounterViewModel()..set(10);
    var builds = 0;
    Widget app(CounterViewModel viewModel) =>
        ViewModelBuilder<CounterViewModel>(
          viewModel: viewModel,
          builder: (context, viewModel) {
            builds++;
            return _text(context, viewModel);
          },
        );

    await tester.pumpWidget(app(first));
    await tester.pumpWidget(app(second));
    expect(find.text('10'), findsOneWidget);
    expect(first.listening, isFalse);
    expect(second.listening, isTrue);

    final buildsBefore = builds;
    first.increment();
    await tester.pump();
    expect(builds, buildsBefore);

    second.increment();
    await tester.pump();
    expect(find.text('11'), findsOneWidget);
    first.dispose();
    second.dispose();
  });

  testWidgets('stops listening when unmounted', (tester) async {
    final viewModel = CounterViewModel();
    await tester.pumpWidget(
      ViewModelBuilder<CounterViewModel>(viewModel: viewModel, builder: _text),
    );
    expect(viewModel.listening, isTrue);
    await tester.pumpWidget(const SizedBox());
    expect(viewModel.listening, isFalse);
    viewModel.dispose();
  });

  testWidgets('unmounting after the view model was disposed is safe', (
    tester,
  ) async {
    final viewModel = CounterViewModel();
    await tester.pumpWidget(
      ViewModelBuilder<CounterViewModel>(viewModel: viewModel, builder: _text),
    );
    viewModel.dispose();
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });

  testWidgets('a perFrame view model rebuilds once per frame', (tester) async {
    final viewModel = CounterViewModel(notifyRate: const PerFrameNotifyRate());
    var builds = 0;
    await tester.pumpWidget(
      ViewModelBuilder<CounterViewModel>(
        viewModel: viewModel,
        builder: (context, viewModel) {
          builds++;
          return _text(context, viewModel);
        },
      ),
    );
    for (var i = 0; i < 500; i++) {
      viewModel.increment();
    }
    await tester.pump();
    expect(builds, 2);
    expect(find.text('500'), findsOneWidget);
    viewModel.dispose();
  });
}
