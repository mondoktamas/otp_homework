import 'dart:async';

import 'package:demo/features/instruments/ui/view_models/instrument_detail_view_model.dart';
import 'package:demo/features/instruments/ui/view_models/instruments_view_model.dart';
import 'package:demo/features/instruments/ui/widgets/instrument_detail_screen.dart';
import 'package:demo/features/instruments/ui/widgets/instruments_screen.dart';
import 'package:flutter_sml/flutter_sml.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/pump_app.dart';

void main() {
  setUp(() => ViewModel.observer = const StateObserver());

  group('InstrumentsScreen', () {
    testWidgets('shows loading, then grouped instruments', (tester) async {
      final repository = MockInstrumentRepository();
      final gate = Completer<void>();
      when(repository.getInstruments).thenAnswer((_) async {
        await gate.future;
        return success([otp, eurHuf]);
      });
      await tester.pumpScreen<InstrumentsViewModel>(
        create: (_) => InstrumentsViewModel(repository),
        child: const InstrumentsScreen(),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      gate.complete();
      await tester.pumpAndSettle();
      expect(find.text('Stocks'), findsOneWidget);
      expect(find.text('Currencies'), findsOneWidget);
      expect(find.text('OTP'), findsOneWidget);
      expect(find.text('EURHUF'), findsOneWidget);
    });

    testWidgets('says when the catalog is empty', (tester) async {
      final repository = MockInstrumentRepository();
      when(repository.getInstruments).thenAnswer((_) async => success([]));
      await tester.pumpScreen<InstrumentsViewModel>(
        create: (_) => InstrumentsViewModel(repository),
        child: const InstrumentsScreen(),
      );
      await tester.pumpAndSettle();
      expect(find.text('No instruments available.'), findsOneWidget);
    });

    testWidgets('shows an error with retry', (tester) async {
      final repository = MockInstrumentRepository();
      when(repository.getInstruments)
          .thenAnswer((_) async => const Result.failure('offline'));
      await tester.pumpScreen<InstrumentsViewModel>(
        create: (_) => InstrumentsViewModel(repository),
        child: const InstrumentsScreen(),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('offline'), findsOneWidget);

      when(repository.getInstruments).thenAnswer((_) async => success([otp]));
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(find.text('OTP'), findsOneWidget);
    });
  });

  testWidgets('InstrumentDetailScreen shows the live price', (tester) async {
    final repository = MockInstrumentRepository();
    final market = FakeMarketRepository();
    when(() => repository.getInstrument('OTP'))
        .thenAnswer((_) async => success(otp));
    await tester.pumpScreen<InstrumentDetailViewModel>(
      create: (_) => InstrumentDetailViewModel(
        symbol: 'OTP',
        instruments: repository,
        market: market,
      ),
      child: const InstrumentDetailScreen(),
    );
    await tester.pump();
    expect(find.text('OTP Bank Nyrt.'), findsOneWidget);
    expect(find.text('—'), findsOneWidget);

    market.tick('OTP', 110);
    await tester.pump();
    expect(find.text('110.00 HUF'), findsOneWidget);
    expect(find.text('+10.00%'), findsOneWidget);
  });
}
