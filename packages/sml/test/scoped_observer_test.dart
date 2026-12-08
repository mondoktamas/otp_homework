import 'package:sml/sml.dart';
import 'package:test/test.dart';

import 'helpers/counter_view_model.dart';
import 'helpers/test_observer.dart';

void main() {
  setUp(() => ViewModel.observer = TestObserver());

  tearDown(() => ViewModel.observer = const StateObserver());

  group('scoped observer', () {
    test('sees its own view model before the global observer', () {
      final order = <String>[];
      final scoped = TestObserver(onRecord: () => order.add('scoped'));
      final global = TestObserver(onRecord: () => order.add('global'));
      ViewModel.observer = global;

      final viewModel = CounterViewModel(debugLabel: 'mine', observer: scoped)
        ..set(1)
        ..dispose();

      expect(scoped.events.map((event) => event.kind), [
        ObservedEventKind.created,
        ObservedEventKind.changed,
        ObservedEventKind.disposed,
      ]);
      expect(global.events, hasLength(3));
      expect(order, [
        'scoped',
        'global',
        'scoped',
        'global',
        'scoped',
        'global',
      ]);
      expect(viewModel.isDisposed, isTrue);
    });

    test('ignores other view models', () {
      final scoped = TestObserver();
      final mine = CounterViewModel(observer: scoped);
      CounterViewModel()
        ..set(4)
        ..dispose();
      expect(scoped.events.map((event) => event.kind), [
        ObservedEventKind.created,
      ]);
      mine.dispose();
    });

    test('sees changes and drops', () {
      final scoped = TestObserver();
      CounterViewModel(observer: scoped)
        ..set(1)
        ..dispose()
        ..set(9);
      expect(scoped.events.map((event) => event.kind), [
        ObservedEventKind.created,
        ObservedEventKind.changed,
        ObservedEventKind.disposed,
        ObservedEventKind.dropped,
      ]);
    });
  });
}
