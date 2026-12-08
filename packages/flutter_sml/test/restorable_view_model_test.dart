import 'package:flutter_sml/flutter_sml.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/test_observer.dart';

class _Settings extends ViewModel<int> with RestorableViewModel<int> {
  new() : super(1);

  @override
  Object? encodeState(int state) => {'value': state};

  @override
  int decodeState(Object data) =>
      (data as Map<Object?, Object?>)['value']! as int;
}

void main() {
  late TestObserver recorder;

  setUp(() {
    recorder = TestObserver();
    ViewModel.observer = recorder;
  });

  tearDown(() => ViewModel.observer = const StateObserver());

  test('encodes its current state', () {
    final settings = _Settings();
    expect(settings.encodeCurrentState(), {'value': 1});
    settings.dispose();
  });

  test('restores decoded data with the restore cause', () {
    final settings = _Settings()..restore({'value': 7});
    expect(settings.state, 7);
    expect(recorder.causes.last, 'restore');
    settings.dispose();
  });

  test('keeps its state when there is nothing to restore', () {
    final settings = _Settings()..restore(null);
    expect(settings.state, 1);
    expect(recorder.events, isNot(contains(ObservedEventKind.changed)));
    settings.dispose();
  });
}
