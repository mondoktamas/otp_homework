import 'dart:async';

import 'package:listen/listen.dart';
import 'package:meta/meta.dart';

abstract interface class NotifyLimiter {
  void request();

  void dispose();
}

@immutable
abstract class NotifyRate {
  const new();

  const factory everyChange() = EveryChangeNotifyRate;

  const factory throttle(Duration interval) = ThrottleNotifyRate;

  NotifyLimiter createLimiter(VoidCallback notify);
}

final class EveryChangeNotifyRate extends NotifyRate {
  const new();

  @override
  NotifyLimiter createLimiter(VoidCallback notify) =>
      _EveryChangeLimiter(notify);

  @override
  bool operator ==(Object other) => other is EveryChangeNotifyRate;

  @override
  int get hashCode => (EveryChangeNotifyRate).hashCode;

  @override
  String toString() => 'EveryChangeNotifyRate()';
}

final class ThrottleNotifyRate extends NotifyRate {
  const new(this.interval);

  final Duration interval;

  @override
  NotifyLimiter createLimiter(VoidCallback notify) =>
      _ThrottleLimiter(notify, interval);

  @override
  bool operator ==(Object other) =>
      other is ThrottleNotifyRate && other.interval == interval;

  @override
  int get hashCode => Object.hash(ThrottleNotifyRate, interval);

  @override
  String toString() => 'ThrottleNotifyRate($interval)';
}

final class _EveryChangeLimiter implements NotifyLimiter {
  new(this._notify);

  final VoidCallback _notify;
  bool _disposed = false;

  @override
  void request() {
    if (!_disposed) {
      _notify();
    }
  }

  @override
  void dispose() => _disposed = true;
}

final class _ThrottleLimiter implements NotifyLimiter {
  new(this._notify, this._interval);

  final VoidCallback _notify;
  final Duration _interval;
  Timer? _timer;
  bool _pending = false;
  bool _disposed = false;

  @override
  void request() {
    if (_disposed) {
      return;
    }
    if (_timer != null) {
      _pending = true;
      return;
    }
    _notify();
    _timer = Timer(_interval, _onTick);
  }

  void _onTick() {
    _timer = null;
    if (_pending) {
      _pending = false;
      request();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _pending = false;
    _timer?.cancel();
    _timer = null;
  }
}
