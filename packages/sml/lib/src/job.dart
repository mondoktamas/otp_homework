import 'dart:async';

final Object _jobZoneKey = Object();

Job? get currentJob {
  final job = Zone.current[_jobZoneKey];
  return job is Job ? job : null;
}

final class JobCancelledException implements Exception {
  const new(this.jobName);

  final String jobName;

  @override
  String toString() => 'JobCancelledException: $jobName was cancelled';
}

final class Job {
  new(this.name, {this.argument});

  final String name;
  final Object? argument;
  final List<void Function()> _cancelHandlers = [];
  bool _cancelled = false;

  bool get isCancelled => _cancelled;

  bool get isActive => !_cancelled;

  String get label => argument == null ? name : '$name($argument)';

  R run<R>(R Function() body) =>
      runZoned(body, zoneValues: {_jobZoneKey: this});

  void ensureActive() {
    if (_cancelled) {
      throw JobCancelledException(label);
    }
  }

  void onCancel(void Function() handler) {
    if (_cancelled) {
      handler();
      return;
    }
    _cancelHandlers.add(handler);
  }

  void cancel() {
    if (_cancelled) {
      return;
    }
    _cancelled = true;
    final handlers = List.of(_cancelHandlers);
    _cancelHandlers.clear();
    for (final handler in handlers) {
      try {
        handler();
      } on Object catch (error, stackTrace) {
        Zone.current.handleUncaughtError(error, stackTrace);
      }
    }
  }

  @override
  String toString() => 'Job($label${_cancelled ? ', cancelled' : ''})';
}
