import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:listen/listen.dart';
import 'package:meta/meta.dart';
import 'package:sml/sml.dart';
import 'package:test/test.dart';

import 'helpers/counter_view_model.dart';
import 'helpers/test_observer.dart';

void main() {
  late TestObserver recorder;

  setUp(() {
    recorder = TestObserver();
    ViewModel.observer = recorder;
  });

  tearDown(() {
    ViewModel.observer = const StateObserver();
  });

  List<ObservedEventKind> kinds() => [
    for (final event in recorder.events) event.kind,
  ];

  List<Change<Object?>> changes() => [
    for (final event in recorder.events)
      if (event.kind == ObservedEventKind.changed) event.change!,
  ];

  group('state', () {
    test('starts with the initial state', () {
      final viewModel = CounterViewModel();
      expect(viewModel.state, 0);
      expect(viewModel.value, 0);
      expect(viewModel.isDisposed, isFalse);
      viewModel.dispose();
    });

    test('is a ValueListenable of its state', () {
      final viewModel = CounterViewModel();
      expect(viewModel, isA<ValueListenable<int>>());
      viewModel
        ..increment()
        ..increment();
      expect(viewModel.value, 2);
      viewModel.dispose();
    });

    test('defaults to notifying on every change', () {
      final viewModel = CounterViewModel();
      expect(viewModel.notifyRate, const NotifyRate.everyChange());
      viewModel.dispose();
    });

    test('uses the runtime type as debug label by default', () {
      final viewModel = CounterViewModel();
      expect(viewModel.debugLabel, 'CounterViewModel');
      expect(viewModel.toString(), 'CounterViewModel(0)');
      viewModel.dispose();
    });

    test('uses a custom debug label', () {
      final viewModel = CounterViewModel(debugLabel: 'counter');
      expect(viewModel.debugLabel, 'counter');
      expect(viewModel.toString(), 'counter(0)');
      viewModel.dispose();
    });
  });

  group('emit', () {
    test('updates the state and notifies once', () {
      final viewModel = CounterViewModel();
      var notified = 0;
      viewModel
        ..addListener(() => notified++)
        ..set(5);
      expect(viewModel.state, 5);
      expect(notified, 1);
      viewModel.dispose();
    });

    test('ignores equal states', () {
      final viewModel = CounterViewModel()..set(3);
      var notified = 0;
      viewModel
        ..addListener(() => notified++)
        ..set(3);
      expect(notified, 0);
      expect(changes(), hasLength(1));
      viewModel.dispose();
    });

    test('ignores states that are equal but not identical', () {
      final viewModel = _PairViewModel();
      var notified = 0;
      viewModel
        ..addListener(() => notified++)
        ..put(const _Pair(0, 0))
        ..put(_Pair(0, int.parse('0')));
      expect(notified, 0);
      viewModel.put(const _Pair(1, 0));
      expect(notified, 1);
      viewModel.dispose();
    });

    test('update transforms the current state', () {
      final viewModel = CounterViewModel()
        ..increment()
        ..increment()
        ..increment();
      expect(viewModel.state, 3);
      viewModel.dispose();
    });

    test('reports every change with previous, next and cause', () {
      final viewModel = CounterViewModel()
        ..set(1)
        ..set(2, cause: 'manual');
      final reported = changes();
      expect(reported, hasLength(2));
      expect(reported[0].previous, 0);
      expect(reported[0].next, 1);
      expect(reported[0].cause, 'emit');
      expect(reported[0].argument, isNull);
      expect(reported[1].previous, 1);
      expect(reported[1].next, 2);
      expect(reported[1].cause, 'manual');
      viewModel.dispose();
    });

    test('timestamps every change', () {
      final before = DateTime.now();
      final viewModel = CounterViewModel()..set(1);
      final after = DateTime.now();
      final timestamp = changes().single.timestamp;
      expect(timestamp.isBefore(before), isFalse);
      expect(timestamp.isAfter(after), isFalse);
      viewModel.dispose();
    });

    test('takes the cause and argument from the current job', () async {
      final viewModel = CounterViewModel();
      await Job('search', argument: 'abc').run(() async {
        viewModel.set(1);
        await Future<void>.delayed(Duration.zero);
        viewModel.set(2);
      });
      expect(changes().map((change) => (change.cause, change.argument)), [
        ('search', 'abc'),
        ('search', 'abc'),
      ]);
      viewModel.dispose();
    });

    test('an explicit cause wins over the job', () {
      final viewModel = CounterViewModel();
      Job('load').run(() => viewModel.set(1, cause: 'manual'));
      expect(changes().single.cause, 'manual');
      viewModel.dispose();
    });

    test('is dropped after dispose', () {
      final viewModel = CounterViewModel()
        ..dispose()
        ..set(7);
      expect(viewModel.state, 0);
      final dropped = recorder.events.last;
      expect(dropped.kind, ObservedEventKind.dropped);
      expect(dropped.dropReason, DropReason.disposed);
      expect(dropped.change!.next, 7);
    });

    test('is dropped from a cancelled job', () {
      final viewModel = CounterViewModel();
      var notified = 0;
      viewModel.addListener(() => notified++);
      (Job('search')..cancel()).run(() => viewModel.set(9));
      expect(viewModel.state, 0);
      expect(notified, 0);
      final dropped = recorder.events.last;
      expect(dropped.kind, ObservedEventKind.dropped);
      expect(dropped.dropReason, DropReason.cancelled);
      expect(dropped.change!.cause, 'search');
      viewModel.dispose();
    });

    test('an equal state is not reported as dropped', () {
      CounterViewModel()
        ..dispose()
        ..set(0);
      expect(kinds().last, ObservedEventKind.disposed);
    });
  });

  group('observer', () {
    test('sees creation and disposal', () {
      CounterViewModel().dispose();
      expect(kinds(), [ObservedEventKind.created, ObservedEventKind.disposed]);
    });

    test('the default observer ignores everything', () {
      ViewModel.observer = const StateObserver();
      final viewModel = CounterViewModel()..set(1);
      const observer = StateObserver();
      final change = Change<Object?>(
        previous: 0,
        next: 1,
        cause: 'emit',
        timestamp: DateTime(2026),
      );
      expect(() {
        observer
          ..onCreate(viewModel)
          ..onChange(viewModel, change)
          ..onDroppedEmit(viewModel, change, DropReason.disposed)
          ..onError(viewModel, 'error', StackTrace.empty)
          ..onDispose(viewModel);
      }, returnsNormally);
      viewModel.dispose();
    });
  });

  group('dispose', () {
    test('marks the view model disposed and is idempotent', () {
      final viewModel = CounterViewModel()
        ..dispose()
        ..dispose();
      expect(viewModel.isDisposed, isTrue);
      expect(
        kinds().where((kind) => kind == ObservedEventKind.disposed),
        hasLength(1),
      );
    });

    test('runs disposers once, in reverse order', () {
      final calls = <String>[];
      CounterViewModel()
        ..register(() => calls.add('first'))
        ..register(() => calls.add('second'))
        ..dispose()
        ..dispose();
      expect(calls, ['second', 'first']);
    });

    test('runs a disposer immediately when already disposed', () {
      var called = 0;
      CounterViewModel()
        ..dispose()
        ..register(() => called++);
      expect(called, 1);
    });

    test('a failing disposer is reported and the rest still run', () {
      final calls = <String>[];
      final viewModel = CounterViewModel()
        ..register(() => calls.add('first'))
        ..register(() => throw StateError('dispose failed'))
        ..dispose();
      expect(calls, ['first']);
      expect(viewModel.reportedErrors, [isA<StateError>()]);
      expect(
        recorder.events.where((e) => e.kind == ObservedEventKind.error),
        hasLength(1),
      );
    });

    test('removes listeners', () {
      var notified = 0;
      final viewModel = CounterViewModel()..addListener(() => notified++);
      expect(viewModel.listening, isTrue);
      viewModel.dispose();
      expect(viewModel.listening, isFalse);
    });
  });

  group('default onError', () {
    void subscriber() {}

    test('prints the error with the view model label', () {
      final lines = <String>[];
      final uncaught = <Object>[];
      final controller = StreamController<int>();
      late DefaultErrorViewModel viewModel;
      runZonedGuarded(
        () {
          viewModel = DefaultErrorViewModel()
            ..follow(controller.stream)
            ..addListener(subscriber);
          controller.addError(StateError('feed failed'));
        },
        (error, stackTrace) => uncaught.add(error),
        zoneSpecification: ZoneSpecification(
          print: (self, parent, zone, line) => lines.add(line),
        ),
      );
      return Future<void>.delayed(Duration.zero, () async {
        expect(uncaught, isEmpty);
        expect(lines, hasLength(1));
        expect(
          lines.single,
          startsWith(
            '[DefaultErrorViewModel] unhandled error: Bad state: feed failed\n',
          ),
        );
        viewModel.dispose();
        await controller.close();
      });
    });

    test('goes through the replaceable reporter', () async {
      final reported = <(ViewModel<Object?>, Object, StackTrace)>[];
      ViewModel.errorReporter = (viewModel, error, stackTrace) =>
          reported.add((viewModel, error, stackTrace));
      addTearDown(() => ViewModel.errorReporter = printViewModelError);
      final controller = StreamController<int>();
      final viewModel = DefaultErrorViewModel()
        ..follow(controller.stream)
        ..addListener(subscriber);
      final stackTrace = StackTrace.current;
      controller.addError(StateError('feed failed'), stackTrace);
      await Future<void>.delayed(Duration.zero);
      expect(reported, hasLength(1));
      expect(reported.single.$1, same(viewModel));
      expect(reported.single.$2, isA<StateError>());
      expect(reported.single.$3, same(stackTrace));
      expect(recorder.events.last.kind, ObservedEventKind.error);
      viewModel.dispose();
      await controller.close();
    });
  });

  group('notify rate', () {
    test('throttle notifies leading and trailing states', () {
      fakeAsync((async) {
        final viewModel = CounterViewModel(
          notifyRate: const NotifyRate.throttle(Duration(milliseconds: 50)),
        );
        final seen = <int>[];
        viewModel.addListener(() => seen.add(viewModel.state));
        for (var i = 0; i < 10; i++) {
          viewModel.increment();
        }
        async.elapse(const Duration(milliseconds: 50));
        expect(seen, [1, 10]);
        viewModel.dispose();
      });
    });
  });
}

@immutable
class _Pair {
  const new(this.left, this.right);

  final int left;
  final int right;

  @override
  bool operator ==(Object other) =>
      other is _Pair && other.left == left && other.right == right;

  @override
  int get hashCode => Object.hash(left, right);
}

class _PairViewModel extends ViewModel<_Pair> {
  new() : super(const _Pair(0, 0));

  void put(_Pair value) => emit(value);
}
