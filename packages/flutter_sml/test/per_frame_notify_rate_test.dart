import 'package:flutter_sml/flutter_sml.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/counter_view_model.dart';
import 'helpers/test_observer.dart';

void main() {
  group('PerFrameNotifyRate value', () {
    test('equals other per frame policies only', () {
      expect(const PerFrameNotifyRate(), const PerFrameNotifyRate());
      expect(const PerFrameNotifyRate(), isNot(const NotifyRate.everyChange()));
      expect(const NotifyRate.everyChange(), isNot(const PerFrameNotifyRate()));
    });

    test('hashes consistently with equality', () {
      expect(
        const PerFrameNotifyRate().hashCode,
        (PerFrameNotifyRate).hashCode,
      );
      expect(
        const PerFrameNotifyRate().hashCode,
        isNot(const NotifyRate.everyChange().hashCode),
      );
    });

    test('describes itself', () {
      expect(const PerFrameNotifyRate().toString(), 'PerFrameNotifyRate()');
    });
  });

  group('per frame limiter', () {
    testWidgets('coalesces requests into one notify per frame', (tester) async {
      var notified = 0;
      final limiter = const PerFrameNotifyRate().createLimiter(
        () => notified++,
      );
      for (var i = 0; i < 100; i++) {
        limiter.request();
      }
      expect(notified, 0);
      expect(tester.binding.hasScheduledFrame, isTrue);

      await tester.pump();
      expect(notified, 1);

      await tester.pump();
      expect(notified, 1);

      limiter
        ..request()
        ..request();
      await tester.pump();
      expect(notified, 2);
      limiter.dispose();
    });

    testWidgets('dispose cancels a pending notify', (tester) async {
      var notified = 0;
      const PerFrameNotifyRate().createLimiter(() => notified++)
        ..request()
        ..dispose();
      await tester.pump();
      expect(notified, 0);
    });

    testWidgets('requests after dispose are ignored', (tester) async {
      var notified = 0;
      final limiter = const PerFrameNotifyRate().createLimiter(() => notified++)
        ..dispose();
      await tester.pump();
      limiter.request();
      expect(tester.binding.hasScheduledFrame, isFalse);
      await tester.pump();
      expect(notified, 0);
    });

    testWidgets('dispose without a pending notify is safe', (tester) async {
      var notified = 0;
      final limiter = const PerFrameNotifyRate().createLimiter(() => notified++)
        ..request();
      await tester.pump();
      limiter.dispose();
      await tester.pump();
      expect(notified, 1);
    });
  });

  group('per frame view model', () {
    late TestObserver recorder;

    setUp(() {
      recorder = TestObserver();
      ViewModel.observer = recorder;
      addTearDown(() => ViewModel.observer = const StateObserver());
    });

    testWidgets('keeps state current but notifies once per frame', (
      tester,
    ) async {
      final viewModel = CounterViewModel(
        notifyRate: const PerFrameNotifyRate(),
      );
      final seen = <int>[];
      viewModel.addListener(() => seen.add(viewModel.state));
      for (var i = 0; i < 1000; i++) {
        viewModel.increment();
      }
      expect(viewModel.state, 1000);
      expect(seen, isEmpty);
      expect(
        recorder.events.where((event) => event == ObservedEventKind.changed),
        hasLength(1000),
      );
      await tester.pump();
      expect(seen, [1000]);
      viewModel.dispose();
    });

    testWidgets('dispose cancels a pending frame notification', (tester) async {
      var notified = 0;
      final viewModel = CounterViewModel(notifyRate: const PerFrameNotifyRate())
        ..addListener(() => notified++)
        ..increment()
        ..dispose();
      await tester.pump();
      expect(notified, 0);
      expect(viewModel.state, 1);
    });
  });
}
