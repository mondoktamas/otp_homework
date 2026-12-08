import 'package:sml/sml.dart';
import 'package:test/test.dart';

void main() {
  group('Result.success', () {
    const result = Result<int>.success(42);

    test('is a Success holding the value', () {
      expect(result, isA<Success<int>>());
      expect((result as Success<int>).value, 42);
    });

    test('compares by value', () {
      expect(result, const Success<int>(42));
      expect(result, isNot(const Success<int>(41)));
      expect(result, isNot(const Failure<int>(42)));
      expect(result.hashCode, const Success<int>(42).hashCode);
      expect(result.hashCode, isNot(const Success<int>(41).hashCode));
    });

    test('equality ignores the static type argument', () {
      expect(const Success<Object?>(42), result);
      expect(result, const Success<Object?>(42));
      expect(const Failure<Object?>('boom'), const Failure<int>('boom'));
      expect(const Failure<int>('boom'), const Failure<Object?>('boom'));
    });

    test('getOrThrow returns the value', () {
      expect(result.getOrThrow(), 42);
    });

    test('describes itself', () {
      expect(result.toString(), 'Success(42)');
    });
  });

  group('Result.failure', () {
    final stackTrace = StackTrace.current;
    final result = Result<int>.failure('boom', stackTrace);

    test('is a Failure holding the error and stack trace', () {
      expect(result, isA<Failure<int>>());
      final failure = result as Failure<int>;
      expect(failure.error, 'boom');
      expect(failure.stackTrace, same(stackTrace));
    });

    test('stack trace is optional', () {
      expect(const Failure<int>('boom').stackTrace, isNull);
    });

    test('compares by error', () {
      expect(result, const Failure<int>('boom'));
      expect(result, isNot(const Failure<int>('other')));
      expect(result, isNot(const Success<String>('boom')));
      expect(result.hashCode, const Failure<int>('boom').hashCode);
      expect(result.hashCode, isNot(const Failure<int>('other').hashCode));
    });

    test('getOrThrow rethrows the error with its stack trace', () {
      Object? thrown;
      StackTrace? thrownStack;
      try {
        result.getOrThrow();
      } on Object catch (error, stack) {
        thrown = error;
        thrownStack = stack;
      }
      expect(thrown, 'boom');
      expect(thrownStack, same(stackTrace));
    });

    test('getOrThrow works without a stack trace', () {
      expect(
        () => Result<int>.failure(StateError('x')).getOrThrow(),
        throwsStateError,
      );
    });

    test('describes itself', () {
      expect(result.toString(), 'Failure(boom)');
    });
  });
}
