import 'package:meta/meta.dart';

@immutable
sealed class Result<T> {
  const new();

  const factory success(T value) = Success<T>;

  const factory failure(Object error, [StackTrace? stackTrace]) = Failure<T>;

  T getOrThrow() => switch (this) {
    Success<T>(:final value) => value,
    Failure<T>(:final error, :final stackTrace) => Error.throwWithStackTrace(
      error,
      stackTrace ?? StackTrace.current,
    ),
  };
}

final class Success<T> extends Result<T> {
  const new(this.value);

  final T value;

  @override
  bool operator ==(Object other) =>
      other is Success<Object?> && other.value == value;

  @override
  int get hashCode => Object.hash(Success, value);

  @override
  String toString() => 'Success($value)';
}

final class Failure<T> extends Result<T> {
  const new(this.error, [this.stackTrace]);

  final Object error;
  final StackTrace? stackTrace;

  @override
  bool operator ==(Object other) =>
      other is Failure<Object?> && other.error == error;

  @override
  int get hashCode => Object.hash(Failure, error);

  @override
  String toString() => 'Failure($error)';
}
