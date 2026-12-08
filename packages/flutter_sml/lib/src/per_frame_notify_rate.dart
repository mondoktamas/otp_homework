import 'package:flutter/scheduler.dart';
import 'package:sml/sml.dart';

final class PerFrameNotifyRate extends NotifyRate {
  const new();

  @override
  NotifyLimiter createLimiter(VoidCallback notify) => _PerFrameLimiter(notify);

  @override
  bool operator ==(Object other) => other is PerFrameNotifyRate;

  @override
  int get hashCode => (PerFrameNotifyRate).hashCode;

  @override
  String toString() => 'PerFrameNotifyRate()';
}

final class _PerFrameLimiter implements NotifyLimiter {
  new(this._notify);

  final VoidCallback _notify;
  int? _callbackId;
  bool _disposed = false;

  @override
  void request() {
    if (_disposed || _callbackId != null) {
      return;
    }
    final scheduler = SchedulerBinding.instance;
    _callbackId = scheduler.scheduleFrameCallback(_onFrame);
    scheduler.ensureVisualUpdate();
  }

  void _onFrame(Duration _) {
    _callbackId = null;
    _notify();
  }

  @override
  void dispose() {
    _disposed = true;
    final callbackId = _callbackId;
    if (callbackId != null) {
      SchedulerBinding.instance.cancelFrameCallbackWithId(callbackId);
      _callbackId = null;
    }
  }
}
