import 'package:flutter/widgets.dart';
import 'package:flutter_sml/flutter_sml.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/counter_view_model.dart';

class _RestorableCounter extends ViewModel<int> with RestorableViewModel<int> {
  new() : super(0);

  bool? listenedAtDispose;

  void set(int value) => emit(value);

  @override
  Object? encodeState(int state) => state;

  @override
  int decodeState(Object data) => data as int;

  @override
  void dispose() {
    listenedAtDispose = hasListeners;
    super.dispose();
  }
}

void main() {
  setUp(() => ViewModel.observer = const StateObserver());

  late List<_RestorableCounter> created;

  setUp(() => created = []);

  Widget app({String? restorationId}) => RootRestorationScope(
    restorationId: 'root',
    child: ViewModelScope<_RestorableCounter>(
      restorationId: restorationId,
      create: (_) {
        final viewModel = _RestorableCounter();
        created.add(viewModel);
        return viewModel;
      },
      child: const SizedBox(),
    ),
  );

  testWidgets('restores the state after a restart', (tester) async {
    await tester.pumpWidget(app(restorationId: 'counter'));
    created.single.set(5);
    await tester.pump();

    await tester.restartAndRestore();

    expect(created, hasLength(2));
    expect(created.first.isDisposed, isTrue);
    expect(created.last.state, 5);
  });

  testWidgets('saves the latest state, not the first one', (tester) async {
    await tester.pumpWidget(app(restorationId: 'counter'));
    created.single
      ..set(5)
      ..set(9);
    await tester.pump();

    await tester.restartAndRestore();

    expect(created.last.state, 9);
  });

  testWidgets('does nothing without a restorationId', (tester) async {
    await tester.pumpWidget(
      RootRestorationScope(
        restorationId: 'root',
        child: ViewModelScope<_RestorableCounter>(
          create: (_) {
            final viewModel = _RestorableCounter();
            created.add(viewModel);
            return viewModel;
          },
          child: Builder(
            builder: (context) {
              context.viewModel<_RestorableCounter>();
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    created.single.set(5);
    await tester.pump();

    await tester.restartAndRestore();

    expect(created.last.state, 0);
  });

  testWidgets('stops listening before the view model is disposed', (
    tester,
  ) async {
    await tester.pumpWidget(app(restorationId: 'counter'));
    await tester.pumpWidget(const SizedBox());
    expect(created.single.listenedAtDispose, isFalse);
  });

  testWidgets('requires a restorable view model', (tester) async {
    await tester.pumpWidget(
      RootRestorationScope(
        restorationId: 'root',
        child: ViewModelScope<CounterViewModel>(
          restorationId: 'counter',
          create: (_) => CounterViewModel(),
          child: const SizedBox(),
        ),
      ),
    );
    final error = tester.takeException();
    expect(error, isFlutterError);
    expect('$error', contains('does not mix in RestorableViewModel'));
  });
}
