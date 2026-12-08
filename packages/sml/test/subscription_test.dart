import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:sml/sml.dart';
import 'package:test/test.dart';

import 'helpers/counter_view_model.dart';
import 'helpers/test_observer.dart';

class _Source {
  final List<StreamController<int>> controllers = [];

  Stream<int> call() {
    final controller = StreamController<int>();
    controllers.add(controller);
    return controller.stream;
  }

  StreamController<int> get current => controllers.last;

  bool get listening => controllers.isNotEmpty && current.hasListener;
}

void _first() {}

void _second() {}

Future<void> _flush() => Future<void>.delayed(Duration.zero);

void main() {
  late TestObserver recorder;
  late _Source source;
  late CounterViewModel viewModel;

  setUp(() {
    recorder = TestObserver();
    ViewModel.observer = recorder;
    source = _Source();
    viewModel = CounterViewModel(debugLabel: 'counter');
  });

  tearDown(() {
    viewModel.dispose();
    ViewModel.observer = const StateObserver();
  });

  List<ObservedEventKind> activity() => [
    for (final event in recorder.events)
      if (event.kind == ObservedEventKind.active ||
          event.kind == ObservedEventKind.inactive)
        event.kind,
  ];

  group('subscribers', () {
    test('make the view model active', () {
      expect(viewModel.isActive, isFalse);
      viewModel.addListener(_first);
      expect(viewModel.isActive, isTrue);
      viewModel.removeListener(_first);
      expect(viewModel.isActive, isFalse);
    });

    test('are no longer notified once removed', () {
      var calls = 0;
      void counter() => calls++;
      viewModel
        ..addListener(counter)
        ..set(1)
        ..removeListener(counter)
        ..set(2);
      expect(calls, 1);
    });

    test('report the first arrival and the last departure', () {
      viewModel
        ..addListener(_first)
        ..addListener(_second)
        ..removeListener(_first)
        ..removeListener(_second);
      expect(activity(), [
        ObservedEventKind.active,
        ObservedEventKind.inactive,
      ]);
    });

    test('reach the scoped observer too', () {
      final scoped = TestObserver();
      CounterViewModel(observer: scoped)
        ..addListener(_first)
        ..removeListener(_first)
        ..dispose();
      expect(scoped.events.map((event) => event.kind), [
        ObservedEventKind.created,
        ObservedEventKind.active,
        ObservedEventKind.inactive,
        ObservedEventKind.disposed,
      ]);
    });

    test('count repeated registrations of the same listener', () {
      viewModel
        ..addListener(_first)
        ..addListener(_first)
        ..removeListener(_first);
      expect(viewModel.isActive, isTrue);
      viewModel.removeListener(_first);
      expect(viewModel.isActive, isFalse);
    });

    test('ignore removing a listener that was never added', () {
      viewModel
        ..addListener(_first)
        ..removeListener(_second);
      expect(viewModel.isActive, isTrue);
      expect(activity(), [ObservedEventKind.active]);
    });

    test('leave when removed during a notification', () {
      late void Function() leaver;
      leaver = () => viewModel.removeListener(leaver);
      viewModel
        ..followWhileSubscribed(source.call)
        ..addListener(leaver)
        ..set(1);
      expect(viewModel.isActive, isFalse);
      expect(source.listening, isFalse);
    });

    test('can be removed after dispose', () {
      viewModel
        ..addListener(_first)
        ..dispose();
      expect(() => viewModel.removeListener(_first), returnsNormally);
      expect(viewModel.isActive, isFalse);
    });
  });

  group('listenWhileSubscribed', () {
    test('does not start without subscribers', () {
      viewModel.followWhileSubscribed(source.call);
      expect(source.controllers, isEmpty);
    });

    test('starts on the first subscriber and attributes changes', () async {
      viewModel
        ..followWhileSubscribed(source.call)
        ..addListener(_first);
      expect(source.listening, isTrue);
      source.current.add(5);
      await _flush();
      expect(viewModel.state, 5);
      final change = recorder.events.last.change!;
      expect(change.cause, 'feed');
    });

    test('starts at once when bound while subscribed', () {
      viewModel
        ..addListener(_first)
        ..followWhileSubscribed(source.call);
      expect(source.listening, isTrue);
    });

    test('shares one source between subscribers', () {
      viewModel
        ..followWhileSubscribed(source.call)
        ..addListener(_first)
        ..addListener(_second)
        ..removeListener(_first);
      expect(source.controllers, hasLength(1));
      expect(source.listening, isTrue);
      viewModel.removeListener(_second);
      expect(source.listening, isFalse);
    });

    test('creates a fresh source after the last subscriber returns', () {
      viewModel
        ..followWhileSubscribed(source.call)
        ..addListener(_first)
        ..removeListener(_first);
      expect(source.listening, isFalse);
      viewModel.addListener(_first);
      expect(source.controllers, hasLength(2));
      expect(source.controllers.first.hasListener, isFalse);
      expect(source.listening, isTrue);
    });

    test('starts again after its source completes', () async {
      viewModel
        ..followWhileSubscribed(source.call)
        ..addListener(_first);
      await source.current.close();
      await _flush();
      viewModel
        ..removeListener(_first)
        ..addListener(_first);
      expect(source.controllers, hasLength(2));
      expect(source.listening, isTrue);
    });

    test('reports errors from the source and the callback', () async {
      viewModel
        ..followWhileSubscribedAndThrow(source.call)
        ..addListener(_first);
      source.current
        ..add(1)
        ..addError(StateError('feed failed'));
      await _flush();
      expect(viewModel.reportedErrors, hasLength(2));
      expect(source.listening, isTrue);
    });

    test('reports a source that fails to start', () {
      viewModel
        ..followWhileSubscribed(() => throw StateError('no feed'))
        ..addListener(_first);
      expect(viewModel.reportedErrors, [isA<StateError>()]);
      expect(() => viewModel.removeListener(_first), returnsNormally);
    });

    test('is cancelled by dispose', () {
      viewModel
        ..followWhileSubscribed(source.call)
        ..addListener(_first)
        ..dispose();
      expect(source.listening, isFalse);
    });

    test('does nothing when bound after dispose', () {
      viewModel
        ..dispose()
        ..followWhileSubscribed(source.call);
      expect(source.controllers, isEmpty);
    });
  });

  group('stopAfter', () {
    test('keeps the source running for the grace period', () {
      fakeAsync((async) {
        viewModel
          ..followWhileSubscribed(
            source.call,
            stopAfter: const Duration(seconds: 5),
          )
          ..addListener(_first)
          ..removeListener(_first);
        async.elapse(const Duration(seconds: 4));
        expect(source.listening, isTrue);
        async.elapse(const Duration(seconds: 1));
        expect(source.listening, isFalse);
      });
    });

    test('is cancelled by a returning subscriber', () {
      fakeAsync((async) {
        viewModel
          ..followWhileSubscribed(
            source.call,
            stopAfter: const Duration(seconds: 5),
          )
          ..addListener(_first)
          ..removeListener(_first);
        async.elapse(const Duration(seconds: 2));
        viewModel.addListener(_first);
        async.elapse(const Duration(seconds: 10));
        expect(source.controllers, hasLength(1));
        expect(source.listening, isTrue);
      });
    });

    test('restarts the grace period on each departure', () {
      fakeAsync((async) {
        viewModel
          ..followWhileSubscribed(
            source.call,
            stopAfter: const Duration(seconds: 5),
          )
          ..addListener(_first)
          ..removeListener(_first);
        async.elapse(const Duration(seconds: 3));
        viewModel
          ..addListener(_first)
          ..removeListener(_first);
        async.elapse(const Duration(seconds: 3));
        expect(source.listening, isTrue);
        async.elapse(const Duration(seconds: 2));
        expect(source.listening, isFalse);
      });
    });

    test('is dropped by dispose', () {
      fakeAsync((async) {
        viewModel
          ..followWhileSubscribed(
            source.call,
            stopAfter: const Duration(seconds: 5),
          )
          ..addListener(_first)
          ..removeListener(_first)
          ..dispose();
        expect(source.listening, isFalse);
        expect(async.pendingTimers, isEmpty);
      });
    });
  });
}
