import 'package:sml/sml.dart';

class CounterViewModel extends ViewModel<int> {
  new({super.notifyRate, super.debugLabel, super.observer}) : super(0);

  final List<Object> reportedErrors = [];

  bool get listening => hasListeners;

  void increment() => update((value) => value + 1);

  void set(int value, {String? cause}) => emit(value, cause: cause);

  void register(void Function() disposer) => addDisposer(disposer);

  void followWhileSubscribed(
    Stream<int> Function() source, {
    Duration stopAfter = Duration.zero,
  }) => listenWhileSubscribed(source, set, cause: 'feed', stopAfter: stopAfter);

  void followWhileSubscribedAndThrow(Stream<int> Function() source) =>
      listenWhileSubscribed(
        source,
        (_) => throw StateError('handler failed'),
        cause: 'feed',
      );

  @override
  void onError(Object error, StackTrace stackTrace) =>
      reportedErrors.add(error);
}

class DefaultErrorViewModel extends ViewModel<int> {
  new() : super(0);

  void follow(Stream<int> stream) =>
      listenWhileSubscribed(() => stream, (_) {}, cause: 'feed');
}
