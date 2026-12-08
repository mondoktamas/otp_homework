import 'package:sml/sml.dart';
import 'package:test/test.dart';

import 'helpers/counter_view_model.dart';

void main() {
  final timestamp = DateTime(2026, 12, 5, 10, 30);

  Change<Object?> change({Object? argument}) => Change<Object?>(
    previous: 1,
    next: 2,
    cause: 'tick',
    argument: argument,
    timestamp: timestamp,
  );

  late CounterViewModel viewModel;

  setUp(() {
    ViewModel.observer = const StateObserver();
    viewModel = CounterViewModel(debugLabel: 'counter');
  });

  tearDown(() => viewModel.dispose());

  void driveAllHooks(StateObserver observer) => observer
    ..onCreate(viewModel)
    ..onChange(viewModel, change())
    ..onDroppedEmit(viewModel, change(), DropReason.cancelled)
    ..onError(viewModel, 'boom', StackTrace.empty)
    ..onActive(viewModel)
    ..onInactive(viewModel)
    ..onDispose(viewModel);

  group('Change', () {
    test('exposes its fields', () {
      final value = change(argument: 'x');
      expect(value.previous, 1);
      expect(value.next, 2);
      expect(value.cause, 'tick');
      expect(value.argument, 'x');
      expect(value.timestamp, timestamp);
    });

    test('label adds the argument when present', () {
      expect(change().label, 'tick');
      expect(change(argument: 'x').label, 'tick(x)');
    });

    test('compares by value', () {
      expect(change(), change());
      expect(change().hashCode, change().hashCode);
      expect(change(), isNot(change(argument: 'x')));
      expect(
        change(),
        isNot(
          Change<Object?>(
            previous: 0,
            next: 2,
            cause: 'tick',
            timestamp: timestamp,
          ),
        ),
      );
      expect(
        change(),
        isNot(
          Change<Object?>(
            previous: 1,
            next: 3,
            cause: 'tick',
            timestamp: timestamp,
          ),
        ),
      );
      expect(
        change(),
        isNot(
          Change<Object?>(
            previous: 1,
            next: 2,
            cause: 'tock',
            timestamp: timestamp,
          ),
        ),
      );
      expect(
        change(),
        isNot(
          Change<Object?>(
            previous: 1,
            next: 2,
            cause: 'tick',
            timestamp: DateTime(2027),
          ),
        ),
      );
      expect(change().hashCode, isNot(change(argument: 'x').hashCode));
    });

    test('describes itself', () {
      expect(change(argument: 3).toString(), 'Change(tick(3): 1 -> 2)');
    });
  });

  group('StateObserver', () {
    test('ignores every hook by default', () {
      expect(() => driveAllHooks(const StateObserver()), returnsNormally);
    });
  });
}
