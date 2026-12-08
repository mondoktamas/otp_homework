part of 'view_model.dart';

final class _WhileSubscribedStream<T> {
  new(this._owner, this._job, this._stopAfter, this._source, this._onData);

  final ViewModel<Object?> _owner;
  final Job _job;
  final Duration _stopAfter;
  final Stream<T> Function() _source;
  final void Function(T event) _onData;
  StreamSubscription<T>? _subscription;
  Timer? _stopTimer;

  void _start() {
    _stopTimer?.cancel();
    _stopTimer = null;
    if (_subscription == null) {
      _job.run(_connect);
    }
  }

  void _connect() {
    try {
      _subscription = _source().listen(
        _owner._guard(_onData),
        onError: _owner._reportError,
        onDone: () => _subscription = null,
      );
    } on Object catch (error, stackTrace) {
      _owner._reportError(error, stackTrace);
    }
  }

  void _stop() {
    if (_stopAfter == Duration.zero) {
      _disconnect();
      return;
    }
    _stopTimer ??= Timer(_stopAfter, () {
      _stopTimer = null;
      _disconnect();
    });
  }

  void _cancel() {
    _stopTimer?.cancel();
    _stopTimer = null;
    _disconnect();
  }

  void _disconnect() {
    unawaited(_subscription?.cancel());
    _subscription = null;
  }
}
