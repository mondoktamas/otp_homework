import 'dart:async';

import 'package:listen/listen.dart';
import 'package:meta/meta.dart';
import 'package:sml/src/job.dart';
import 'package:sml/src/notify_rate.dart';
import 'package:sml/src/observer.dart';

part 'subscription.dart';

typedef ViewModelErrorReporter = void Function(
  ViewModel<Object?> viewModel,
  Object error,
  StackTrace stackTrace,
);

void printViewModelError(
  ViewModel<Object?> viewModel,
  Object error,
  StackTrace stackTrace,
) => Zone.current.print(
  '[${viewModel.debugLabel}] unhandled error: $error\n$stackTrace',
);

abstract class ViewModel<S> with ChangeNotifier implements ValueListenable<S> {
  new(
    S initialState, {
    this.notifyRate = const NotifyRate.everyChange(),
    this._debugLabel,
    this._observer,
  }) : _state = initialState {
    _observe((observer) => observer.onCreate(this));
  }

  static StateObserver observer = const StateObserver();

  static ViewModelErrorReporter errorReporter = printViewModelError;

  final NotifyRate notifyRate;
  final String? _debugLabel;
  final StateObserver? _observer;
  final List<VoidCallback> _disposers = [];
  final List<VoidCallback> _subscriptions = [];
  final Set<_WhileSubscribedStream<Object?>> _whileSubscribedStreams = {};
  late final NotifyLimiter _limiter = notifyRate.createLimiter(notifyListeners);
  S _state;
  bool _disposed = false;

  S get state => _state;

  @override
  S get value => _state;

  bool get isDisposed => _disposed;

  bool get isActive => _subscriptions.isNotEmpty;

  String get debugLabel => _debugLabel ?? '$runtimeType';

  @protected
  void emit(S next, {String? cause}) {
    if (identical(next, _state) || next == _state) {
      return;
    }
    final job = currentJob;
    final change = Change<S>(
      previous: _state,
      next: next,
      cause: cause ?? job?.name ?? 'emit',
      argument: job?.argument,
      timestamp: DateTime.now(),
    );
    if (_disposed) {
      _observe(
        (observer) => observer.onDroppedEmit(this, change, DropReason.disposed),
      );
      return;
    }
    if (job != null && job.isCancelled) {
      _observe(
        (observer) =>
            observer.onDroppedEmit(this, change, DropReason.cancelled),
      );
      return;
    }
    _state = next;
    _observe((observer) => observer.onChange(this, change));
    _limiter.request();
  }

  @protected
  void update(S Function(S current) transform, {String? cause}) =>
      emit(transform(_state), cause: cause);

  @protected
  void addDisposer(VoidCallback disposer) {
    if (_disposed) {
      disposer();
      return;
    }
    _disposers.add(disposer);
  }

  @protected
  void listenWhileSubscribed<T>(
    Stream<T> Function() source,
    void Function(T event) onData, {
    required String cause,
    Duration stopAfter = Duration.zero,
  }) {
    if (_disposed) {
      return;
    }
    final stream = _WhileSubscribedStream<T>(
      this,
      Job(cause),
      stopAfter,
      source,
      onData,
    );
    _whileSubscribedStreams.add(stream);
    if (isActive) {
      stream._start();
    }
  }

  @override
  @mustCallSuper
  void addListener(VoidCallback listener) {
    super.addListener(listener);
    final wasActive = isActive;
    _subscriptions.add(listener);
    if (!wasActive) {
      _observe((observer) => observer.onActive(this));
      for (final stream in List.of(_whileSubscribedStreams)) {
        stream._start();
      }
    }
  }

  @override
  @mustCallSuper
  void removeListener(VoidCallback listener) {
    super.removeListener(listener);
    if (!_subscriptions.remove(listener) || isActive) {
      return;
    }
    _observe((observer) => observer.onInactive(this));
    for (final stream in List.of(_whileSubscribedStreams)) {
      stream._stop();
    }
  }

  @protected
  void onError(Object error, StackTrace stackTrace) =>
      errorReporter(this, error, stackTrace);

  void _observe(void Function(StateObserver observer) event) {
    final scoped = _observer;
    if (scoped != null) {
      event(scoped);
    }
    event(observer);
  }

  void Function(T event) _guard<T>(void Function(T event) onData) => (event) {
    try {
      onData(event);
    } on Object catch (error, stackTrace) {
      _reportError(error, stackTrace);
    }
  };

  void _reportError(Object error, StackTrace stackTrace) {
    _observe((observer) => observer.onError(this, error, stackTrace));
    onError(error, stackTrace);
  }

  @override
  @mustCallSuper
  void dispose() {
    if (_disposed) {
      return;
    }
    _disposed = true;
    for (final stream in _whileSubscribedStreams) {
      stream._cancel();
    }
    _whileSubscribedStreams.clear();
    for (final disposer in _disposers.reversed) {
      try {
        disposer();
      } on Object catch (error, stackTrace) {
        _reportError(error, stackTrace);
      }
    }
    _disposers.clear();
    _subscriptions.clear();
    _limiter.dispose();
    _observe((observer) => observer.onDispose(this));
    super.dispose();
  }

  @override
  String toString() => '$debugLabel($_state)';
}
