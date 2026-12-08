import 'package:fake_async/fake_async.dart';
import 'package:sml/sml.dart';
import 'package:test/test.dart';

void main() {
  group('NotifyRate values', () {
    test('compare by kind and interval', () {
      expect(const NotifyRate.everyChange(), const EveryChangeNotifyRate());
      expect(
        const NotifyRate.throttle(Duration(milliseconds: 100)),
        const ThrottleNotifyRate(Duration(milliseconds: 100)),
      );
      expect(
        const NotifyRate.throttle(Duration(milliseconds: 100)),
        isNot(const NotifyRate.throttle(Duration(milliseconds: 200))),
      );
      expect(
        const NotifyRate.everyChange(),
        isNot(const NotifyRate.throttle(Duration.zero)),
      );
      expect(
        const NotifyRate.throttle(Duration.zero),
        isNot(const NotifyRate.everyChange()),
      );
    });

    test('hash consistently with equality', () {
      expect(
        const NotifyRate.everyChange().hashCode,
        const EveryChangeNotifyRate().hashCode,
      );
      expect(
        const NotifyRate.throttle(Duration(seconds: 1)).hashCode,
        const ThrottleNotifyRate(Duration(seconds: 1)).hashCode,
      );
      expect(
        const NotifyRate.throttle(Duration(seconds: 1)).hashCode,
        isNot(const NotifyRate.throttle(Duration(seconds: 2)).hashCode),
      );
      expect(
        const NotifyRate.everyChange().hashCode,
        isNot(const NotifyRate.throttle(Duration.zero).hashCode),
      );
    });

    test('describe themselves', () {
      expect(
        const NotifyRate.everyChange().toString(),
        'EveryChangeNotifyRate()',
      );
      expect(
        const NotifyRate.throttle(Duration(milliseconds: 100)).toString(),
        'ThrottleNotifyRate(0:00:00.100000)',
      );
    });

    test('throttle keeps its interval', () {
      expect(
        const ThrottleNotifyRate(Duration(seconds: 3)).interval,
        const Duration(seconds: 3),
      );
    });
  });

  group('every change limiter', () {
    test('notifies on every request', () {
      var notified = 0;
      final limiter =
          const NotifyRate.everyChange().createLimiter(() => notified++)
            ..request()
            ..request()
            ..request();
      expect(notified, 3);
      limiter.dispose();
    });

    test('stops notifying after dispose', () {
      var notified = 0;
      const NotifyRate.everyChange().createLimiter(() => notified++)
        ..dispose()
        ..request();
      expect(notified, 0);
    });
  });

  group('throttle limiter', () {
    const interval = Duration(milliseconds: 100);

    test('notifies the first request immediately', () {
      fakeAsync((async) {
        var notified = 0;
        final limiter = const NotifyRate.throttle(
          interval,
        ).createLimiter(() => notified++)..request();
        expect(notified, 1);
        limiter.dispose();
      });
    });

    test('coalesces requests inside the interval into one trailing notify', () {
      fakeAsync((async) {
        var notified = 0;
        final limiter = const NotifyRate.throttle(
          interval,
        ).createLimiter(() => notified++)..request();
        for (var i = 0; i < 50; i++) {
          limiter.request();
        }
        expect(notified, 1);

        async.elapse(const Duration(milliseconds: 99));
        expect(notified, 1);

        async.elapse(const Duration(milliseconds: 1));
        expect(notified, 2);

        async.elapse(interval);
        expect(notified, 2);
        limiter.dispose();
      });
    });

    test('no trailing notify without pending requests', () {
      fakeAsync((async) {
        var notified = 0;
        final limiter = const NotifyRate.throttle(
          interval,
        ).createLimiter(() => notified++)..request();
        async.elapse(interval * 3);
        expect(notified, 1);

        limiter.request();
        expect(notified, 2);
        limiter.dispose();
      });
    });

    test('a continuous stream notifies once per interval', () {
      fakeAsync((async) {
        var notified = 0;
        final limiter = const NotifyRate.throttle(interval)
            .createLimiter(() => notified++);
        for (var tick = 0; tick < 100; tick++) {
          limiter.request();
          async.elapse(const Duration(milliseconds: 10));
        }
        expect(notified, 11);
        async.elapse(interval);
        expect(notified, 11);
        limiter.dispose();
      });
    });

    test('dispose drops the pending trailing notify', () {
      fakeAsync((async) {
        var notified = 0;
        const NotifyRate.throttle(interval).createLimiter(() => notified++)
          ..request()
          ..request()
          ..dispose();
        async.elapse(interval * 2);
        expect(notified, 1);
        expect(async.pendingTimers, isEmpty);
      });
    });

    test('requests after dispose are ignored', () {
      fakeAsync((async) {
        var notified = 0;
        const NotifyRate.throttle(interval).createLimiter(() => notified++)
          ..dispose()
          ..request();
        async.elapse(interval);
        expect(notified, 0);
      });
    });
  });
}
