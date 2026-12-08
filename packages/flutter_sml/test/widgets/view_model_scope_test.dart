import 'package:flutter/widgets.dart';
import 'package:flutter_sml/flutter_sml.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/counter_view_model.dart';

class _Probe extends StatelessWidget {
  const new({required this.onBuild});

  final void Function(CounterViewModel viewModel) onBuild;

  @override
  Widget build(BuildContext context) {
    onBuild(context.viewModel<CounterViewModel>());
    return const SizedBox();
  }
}

void main() {
  setUp(() => ViewModel.observer = const StateObserver());

  group('ViewModelScope(create:)', () {
    testWidgets('creates the view model once and provides it', (tester) async {
      var created = 0;
      final seen = <CounterViewModel>[];
      Widget app() => ViewModelScope<CounterViewModel>(
        create: (_) {
          created++;
          return CounterViewModel();
        },
        child: _Probe(onBuild: seen.add),
      );

      await tester.pumpWidget(app());
      await tester.pumpWidget(app());

      expect(created, 1);
      expect(seen, hasLength(2));
      expect(seen.first, same(seen.last));
    });

    testWidgets('passes its build context to create', (tester) async {
      BuildContext? received;
      await tester.pumpWidget(
        ViewModelScope<CounterViewModel>(
          key: const Key('scope'),
          create: (context) {
            received = context;
            return CounterViewModel();
          },
          child: const SizedBox(),
        ),
      );
      expect(received, tester.element(find.byKey(const Key('scope'))));
    });

    testWidgets('disposes the view model when unmounted', (tester) async {
      late CounterViewModel viewModel;
      await tester.pumpWidget(
        ViewModelScope<CounterViewModel>(
          create: (_) => viewModel = CounterViewModel(),
          child: const SizedBox(),
        ),
      );
      expect(viewModel.isDisposed, isFalse);

      await tester.pumpWidget(const SizedBox());
      expect(viewModel.isDisposed, isTrue);
    });
  });

  group('ViewModelScope.value', () {
    testWidgets('provides the given view model', (tester) async {
      final viewModel = CounterViewModel();
      CounterViewModel? seen;
      await tester.pumpWidget(
        ViewModelScope<CounterViewModel>.value(
          value: viewModel,
          child: _Probe(onBuild: (found) => seen = found),
        ),
      );
      expect(seen, same(viewModel));
      viewModel.dispose();
    });

    testWidgets('leaves disposal to the caller', (tester) async {
      final viewModel = CounterViewModel();
      await tester.pumpWidget(
        ViewModelScope<CounterViewModel>.value(
          value: viewModel,
          child: const SizedBox(),
        ),
      );
      await tester.pumpWidget(const SizedBox());
      expect(viewModel.isDisposed, isFalse);
      viewModel.dispose();
    });

    testWidgets('dependents rebuild only when the instance changes', (
      tester,
    ) async {
      final first = CounterViewModel();
      final second = CounterViewModel();
      final seen = <CounterViewModel>[];
      final probe = _Probe(onBuild: seen.add);

      Widget app(CounterViewModel viewModel) =>
          ViewModelScope<CounterViewModel>.value(
            value: viewModel,
            child: probe,
          );

      await tester.pumpWidget(app(first));
      await tester.pumpWidget(app(first));
      expect(seen, [same(first)]);

      await tester.pumpWidget(app(second));
      expect(seen, [same(first), same(second)]);

      first.dispose();
      second.dispose();
    });
  });

  group('lookup', () {
    testWidgets('of throws a descriptive error without a scope', (
      tester,
    ) async {
      late BuildContext context;
      await tester.pumpWidget(
        Builder(
          builder: (builderContext) {
            context = builderContext;
            return const SizedBox();
          },
        ),
      );
      expect(
        () => ViewModelScope.of<CounterViewModel>(context),
        throwsA(
          isA<FlutterError>().having(
            (error) => error.message,
            'message',
            allOf(
              contains(
                'No ViewModelScope<CounterViewModel> found above '
                'Builder',
              ),
              contains('ViewModelScope<CounterViewModel>(create: ...)'),
              contains('ViewModelScope<CounterViewModel>.value(...)'),
            ),
          ),
        ),
      );
      expect(ViewModelScope.maybeOf<CounterViewModel>(context), isNull);
    });

    testWidgets('finds the nearest scope of the exact type', (tester) async {
      final outer = CounterViewModel();
      final inner = CounterViewModel();
      CounterViewModel? seen;
      await tester.pumpWidget(
        ViewModelScope<CounterViewModel>.value(
          value: outer,
          child: ViewModelScope<CounterViewModel>.value(
            value: inner,
            child: _Probe(onBuild: (found) => seen = found),
          ),
        ),
      );
      expect(seen, same(inner));
      outer.dispose();
      inner.dispose();
    });
  });
}
