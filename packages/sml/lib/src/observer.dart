import 'package:meta/meta.dart';
import 'package:sml/src/view_model.dart';

@immutable
final class Change<S> {
  const new({
    required this.previous,
    required this.next,
    required this.cause,
    required this.timestamp,
    this.argument,
  });

  final S previous;
  final S next;
  final String cause;
  final Object? argument;
  final DateTime timestamp;

  String get label => argument == null ? cause : '$cause($argument)';

  @override
  bool operator ==(Object other) =>
      other is Change<S> &&
      other.previous == previous &&
      other.next == next &&
      other.cause == cause &&
      other.argument == argument &&
      other.timestamp == timestamp;

  @override
  int get hashCode => Object.hash(previous, next, cause, argument, timestamp);

  @override
  String toString() => 'Change($label: $previous -> $next)';
}

enum DropReason { disposed, cancelled }

class StateObserver {
  const new();

  void onCreate(ViewModel<Object?> viewModel) {}

  void onChange(ViewModel<Object?> viewModel, Change<Object?> change) {}

  void onDroppedEmit(
    ViewModel<Object?> viewModel,
    Change<Object?> change,
    DropReason reason,
  ) {}

  void onError(
    ViewModel<Object?> viewModel,
    Object error,
    StackTrace stackTrace,
  ) {}

  void onActive(ViewModel<Object?> viewModel) {}

  void onInactive(ViewModel<Object?> viewModel) {}

  void onDispose(ViewModel<Object?> viewModel) {}
}
