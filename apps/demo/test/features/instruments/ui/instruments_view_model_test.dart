import 'package:demo/features/instruments/ui/view_models/instruments_view_model.dart';
import 'package:flutter_sml/flutter_sml.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/test_observer.dart';

void main() {
  late MockInstrumentRepository repository;

  setUp(() {
    repository = MockInstrumentRepository();
  });

  test('loads the catalog on creation', () async {
    when(() => repository.getInstruments())
        .thenAnswer((_) async => success([otp, eurHuf]));
    final viewModel = InstrumentsViewModel(repository);
    expect(viewModel.state, const InstrumentsLoading());

    await flushMicrotasks();

    expect(viewModel.state, const InstrumentsLoaded([otp, eurHuf]));
    viewModel.dispose();
  });

  test('exposes a failure and recovers on retry', () async {
    when(() => repository.getInstruments())
        .thenAnswer((_) async => const Result.failure('offline'));
    final viewModel = InstrumentsViewModel(repository);
    await flushMicrotasks();
    expect(viewModel.state, const InstrumentsFailed('offline'));

    when(() => repository.getInstruments())
        .thenAnswer((_) async => success([otp]));
    final retried = viewModel.retry();
    expect(viewModel.state, const InstrumentsLoading());
    await retried;
    expect(viewModel.state, const InstrumentsLoaded([otp]));
    viewModel.dispose();
  });

  test('ignores retry unless the load failed', () async {
    when(() => repository.getInstruments())
        .thenAnswer((_) async => success([otp]));
    final viewModel = InstrumentsViewModel(repository);
    await viewModel.retry();
    await flushMicrotasks();
    await viewModel.retry();
    verify(() => repository.getInstruments()).called(1);
    viewModel.dispose();
  });

  test('states compare by value', () {
    expect(const InstrumentsLoaded([otp]), const InstrumentsLoaded([otp]));
    expect(
      const InstrumentsLoaded([otp]).hashCode,
      const InstrumentsLoaded([otp]).hashCode,
    );
    expect(
      const InstrumentsLoaded([otp]),
      isNot(const InstrumentsLoaded([eurHuf])),
    );
    expect(const InstrumentsFailed('a').hashCode, 'a'.hashCode);
    expect(const InstrumentsFailed('a'), isNot(const InstrumentsFailed('b')));
    expect(
      const InstrumentsLoading().hashCode,
      const InstrumentsLoading().hashCode,
    );
    expect(
      '${const InstrumentsLoaded([otp])}',
      'InstrumentsLoaded(1 instruments)',
    );
    expect('${const InstrumentsFailed('a')}', 'InstrumentsFailed(a)');
    expect('${const InstrumentsLoading()}', 'InstrumentsLoading()');
  });

  test('changes are attributed to their inputs', () async {
    final recorder = TestObserver();
    ViewModel.observer = recorder;
    addTearDown(() => ViewModel.observer = const StateObserver());
    when(() => repository.getInstruments())
        .thenAnswer((_) async => const Result.failure('offline'));
    final viewModel = InstrumentsViewModel(repository);
    await flushMicrotasks();
    when(() => repository.getInstruments())
        .thenAnswer((_) async => success([otp]));
    await viewModel.retry();
    viewModel.dispose();

    final causes = [
      for (final event in recorder.events)
        if (event.change != null) event.change!.cause,
    ];
    expect(causes, ['load', 'retry', 'load']);
  });
}
