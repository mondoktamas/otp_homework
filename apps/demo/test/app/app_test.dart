import 'dart:async';

import 'package:demo/app/app.dart';
import 'package:demo/core/routing/routes.dart';
import 'package:demo/features/market_chart/ui/widgets/market_chart_screen.dart';
import 'package:flutter_sml/flutter_sml.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fakes.dart';
import '../helpers/test_observer.dart';

void main() {
  late TestObserver recorder;

  setUp(() {
    recorder = TestObserver();
    ViewModel.observer = recorder;
  });

  tearDown(() => ViewModel.observer = const StateObserver());

  testWidgets('shows every demo', (tester) async {
    await tester.pumpWidget(App(dependencies: FakeDependencies()));
    await tester.pumpAndSettle();

    for (final title in [
      'Instruments',
      'List Of Transactions',
      'Market chart',
    ]) {
      expect(find.text(title), findsOneWidget);
    }

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('disposes the dependencies when removed', (tester) async {
    final dependencies = FakeDependencies();
    await tester.pumpWidget(App(dependencies: dependencies));
    expect(dependencies.disposed, isFalse);

    await tester.pumpWidget(const SizedBox());
    expect(dependencies.disposed, isTrue);
  });

  testWidgets('pauses the chart feed while another route covers it', (
    tester,
  ) async {
    final market = FakeMarketRepository();
    await tester.pumpWidget(
      App(dependencies: FakeDependencies(market: market)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Market chart'));
    await tester.pumpAndSettle();
    expect(market.feeds['OTP']!.hasListener, isTrue);

    unawaited(
      GoRouter.of(tester.element(find.byType(MarketChartScreen)))
          .push<void>(Routes.transactions),
    );
    await tester.pumpAndSettle();
    expect(market.feeds['OTP']!.hasListener, isFalse);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(market.feeds['OTP']!.hasListener, isTrue);
    expect(
      recorder.events.map((event) => event.kind),
      containsAllInOrder([
        ObservedEventKind.inactive,
        ObservedEventKind.active,
      ]),
    );

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('stops the chart feed while the app is in the background', (
    tester,
  ) async {
    final market = FakeMarketRepository();
    await tester.pumpWidget(
      App(dependencies: FakeDependencies(market: market)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Market chart'));
    await tester.pumpAndSettle();
    expect(market.feeds['OTP']!.hasListener, isTrue);

    const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ].forEach(tester.binding.handleAppLifecycleStateChanged);
    expect(market.feeds['OTP']!.hasListener, isFalse);

    const [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ].forEach(tester.binding.handleAppLifecycleStateChanged);
    expect(market.feeds['OTP']!.hasListener, isTrue);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('restores the open chart and its settings after a restart', (
    tester,
  ) async {
    final market = FakeMarketRepository();
    await tester.pumpWidget(
      App(dependencies: FakeDependencies(market: market)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Market chart'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1000'));
    await tester.pump();
    expect(market.requestedStreams.last, ('OTP', 1000));

    await tester.restartAndRestore();
    await tester.pumpAndSettle();

    expect(find.byType(MarketChartScreen), findsOneWidget);
    expect(market.requestedStreams.last, ('OTP', 1000));
    expect(
      recorder.events.where(
        (event) =>
            event.kind == ObservedEventKind.changed &&
            event.change!.cause == 'restore',
      ),
      isNotEmpty,
    );

    await tester.pumpWidget(const SizedBox());
  });
}
