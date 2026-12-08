import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_sml/flutter_sml.dart';
import 'package:flutter_test/flutter_test.dart';

class _FeedViewModel extends ViewModel<int> {
  new() : super(0);

  void follow(Stream<int> stream) =>
      listenWhileSubscribed(() => stream, emit, cause: 'feed');
}

void _subscriber() {}

void main() {
  test('forwards view model errors to FlutterError with context', () async {
    final reported = <FlutterErrorDetails>[];
    final previousOnError = FlutterError.onError;
    FlutterError.onError = reported.add;
    ViewModel.errorReporter = reportFlutterError;
    addTearDown(() {
      FlutterError.onError = previousOnError;
      ViewModel.errorReporter = printViewModelError;
    });
    final controller = StreamController<int>();
    final viewModel = _FeedViewModel()
      ..follow(controller.stream)
      ..addListener(_subscriber);
    final stackTrace = StackTrace.current;
    controller.addError(StateError('feed failed'), stackTrace);
    await Future<void>.delayed(Duration.zero);
    expect(reported, hasLength(1));
    expect(reported.single.exception, isA<StateError>());
    expect(reported.single.stack, same(stackTrace));
    expect(reported.single.library, 'sml');
    expect(reported.single.context.toString(), 'in _FeedViewModel');
    viewModel.dispose();
    await controller.close();
  });
}
