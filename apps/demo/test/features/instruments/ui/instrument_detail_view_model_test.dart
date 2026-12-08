import 'package:demo/features/instruments/ui/view_models/instrument_detail_view_model.dart';
import 'package:flutter_sml/flutter_sml.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fakes.dart';

void main() {
  void subscriber() {}

  late MockInstrumentRepository repository;
  late FakeMarketRepository market;

  setUp(() {
    repository = MockInstrumentRepository();
    market = FakeMarketRepository();
  });

  InstrumentDetailViewModel create() => InstrumentDetailViewModel(
    symbol: 'OTP',
    instruments: repository,
    market: market,
  );

  test('streams the live price only while subscribed', () async {
    when(() => repository.getInstrument('OTP'))
        .thenAnswer((_) async => success(otp));
    final viewModel = create();
    expect(viewModel.state, const InstrumentDetailLoading());
    await flushMicrotasks();
    expect(viewModel.state, const InstrumentDetailLoaded(otp));
    expect(market.requestedStreams, isEmpty);

    viewModel.addListener(subscriber);
    expect(market.requestedStreams, [('OTP', 2)]);
    market.tick('OTP', 110);
    await flushMicrotasks();
    expect(viewModel.state, const InstrumentDetailLoaded(otp, livePrice: 110));

    viewModel.removeListener(subscriber);
    expect(market.feeds['OTP']!.hasListener, isFalse);
    viewModel.dispose();
  });

  test('exposes a failure and recovers on retry', () async {
    when(() => repository.getInstrument('OTP'))
        .thenAnswer((_) async => const Result.failure('offline'));
    final viewModel = create();
    await flushMicrotasks();
    expect(viewModel.state, const InstrumentDetailFailed('offline'));

    when(() => repository.getInstrument('OTP'))
        .thenAnswer((_) async => success(otp));
    final retried = viewModel.retry();
    expect(viewModel.state, const InstrumentDetailLoading());
    await retried;
    expect(viewModel.state, const InstrumentDetailLoaded(otp));
    await viewModel.retry();
    verify(() => repository.getInstrument('OTP')).called(2);
    viewModel.dispose();
  });

  test('states compare by value', () {
    expect(
      const InstrumentDetailLoaded(otp, livePrice: 1).hashCode,
      const InstrumentDetailLoaded(otp, livePrice: 1).hashCode,
    );
    expect(
      const InstrumentDetailLoaded(otp),
      isNot(const InstrumentDetailLoaded(otp, livePrice: 1)),
    );
    expect(const InstrumentDetailFailed('a').hashCode, 'a'.hashCode);
    expect(
      const InstrumentDetailLoading().hashCode,
      const InstrumentDetailLoading().hashCode,
    );
    expect(
      '${const InstrumentDetailLoaded(otp)}',
      'InstrumentDetailLoaded(OTP, null)',
    );
    expect('${const InstrumentDetailFailed('a')}', 'InstrumentDetailFailed(a)');
    expect('${const InstrumentDetailLoading()}', 'InstrumentDetailLoading()');
  });
}
