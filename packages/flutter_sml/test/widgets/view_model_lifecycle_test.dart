import 'package:flutter/widgets.dart';
import 'package:flutter_sml/flutter_sml.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/counter_view_model.dart';
import '../helpers/test_observer.dart';

void main() {
  late CounterViewModel viewModel;

  setUp(() => viewModel = CounterViewModel());

  tearDown(() => viewModel.dispose());

  Widget host(Widget child, {bool tickers = true}) => Directionality(
    textDirection: TextDirection.ltr,
    child: TickerMode(
      enabled: tickers,
      child: ViewModelScope<CounterViewModel>.value(
        value: viewModel,
        child: child,
      ),
    ),
  );

  Widget builder() => ViewModelBuilder<CounterViewModel>(
    builder: (_, viewModel) => Text('${viewModel.state}'),
  );

  Widget selector() => ViewModelSelector<CounterViewModel, int>(
    selector: (viewModel) => viewModel.state,
    builder: (_, value) => Text('$value'),
  );

  void moveTo(WidgetTester tester, List<AppLifecycleState> states) {
    states.forEach(tester.binding.handleAppLifecycleStateChanged);
  }

  void foreground(WidgetTester tester) => moveTo(tester, const [
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]);

  void background(WidgetTester tester) {
    moveTo(tester, const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]);
    addTearDown(() {
      if (tester.binding.lifecycleState != AppLifecycleState.resumed) {
        foreground(tester);
      }
    });
  }

  group('TickerMode', () {
    testWidgets('detaches a builder and catches up when it returns', (
      tester,
    ) async {
      await tester.pumpWidget(host(builder()));
      expect(viewModel.isActive, isTrue);

      await tester.pumpWidget(host(builder(), tickers: false));
      expect(viewModel.isActive, isFalse);
      viewModel.set(5);
      await tester.pump();
      expect(find.text('0'), findsOneWidget);

      await tester.pumpWidget(host(builder()));
      expect(viewModel.isActive, isTrue);
      expect(find.text('5'), findsOneWidget);
    });

    testWidgets('lets a listener fire after the frame, once', (tester) async {
      final calls = <(int, int)>[];
      Widget listener() => ViewModelListener<CounterViewModel, int>(
        select: (viewModel) => viewModel.state,
        listener: (_, previous, next) => calls.add((previous, next)),
        child: const SizedBox(),
      );
      await tester.pumpWidget(host(listener()));
      await tester.pumpWidget(host(listener(), tickers: false));
      viewModel.set(3);
      expect(calls, isEmpty);

      await tester.pumpWidget(host(listener()));
      await tester.pump();
      expect(calls, [(0, 3)]);
    });

    testWidgets('does not attach a view model swapped while detached', (
      tester,
    ) async {
      final other = CounterViewModel();
      addTearDown(other.dispose);
      Widget explicit(CounterViewModel target, {bool tickers = true}) => host(
        ViewModelBuilder<CounterViewModel>(
          viewModel: target,
          builder: (_, viewModel) => Text('${viewModel.state}'),
        ),
        tickers: tickers,
      );
      await tester.pumpWidget(explicit(viewModel, tickers: false));
      await tester.pumpWidget(explicit(other, tickers: false));
      expect(viewModel.isActive, isFalse);
      expect(other.isActive, isFalse);

      await tester.pumpWidget(explicit(other));
      expect(other.isActive, isTrue);
      expect(viewModel.isActive, isFalse);
    });

    testWidgets('detaches from a view model disposed under it', (tester) async {
      await tester.pumpWidget(host(builder()));
      viewModel.dispose();
      await tester.pumpWidget(host(builder(), tickers: false));
      await tester.pumpWidget(host(builder()));
      expect(tester.takeException(), isNull);
    });
  });

  group('routes', () {
    testWidgets('detach while an opaque route covers them', (tester) async {
      final recorder = TestObserver();
      ViewModel.observer = recorder;
      addTearDown(() => ViewModel.observer = const StateObserver());
      final navigator = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        host(
          Navigator(
            key: navigator,
            onGenerateRoute: (_) =>
                PageRouteBuilder<void>(pageBuilder: (_, _, _) => builder()),
          ),
        ),
      );
      expect(viewModel.isActive, isTrue);

      navigator.currentState!.push(
        PageRouteBuilder<void>(pageBuilder: (_, _, _) => const SizedBox()),
      );
      await tester.pumpAndSettle();
      expect(viewModel.isActive, isFalse);

      navigator.currentState!.pop();
      await tester.pumpAndSettle();
      expect(viewModel.isActive, isTrue);
      expect(recorder.events, [
        ObservedEventKind.active,
        ObservedEventKind.inactive,
        ObservedEventKind.active,
      ]);
    });
  });

  group('app lifecycle', () {
    testWidgets('detaches in the background and catches up on resume', (
      tester,
    ) async {
      await tester.pumpWidget(host(builder()));
      background(tester);
      expect(viewModel.isActive, isFalse);
      viewModel.set(2);

      foreground(tester);
      expect(viewModel.isActive, isTrue);
      await tester.pump();
      expect(find.text('0'), findsOneWidget);
      await tester.pump();
      expect(find.text('2'), findsOneWidget);
    });

    testWidgets('lets a selector catch up after the frame', (tester) async {
      await tester.pumpWidget(host(selector()));
      background(tester);
      viewModel.set(7);
      foreground(tester);
      await tester.pump();
      expect(find.text('0'), findsOneWidget);
      await tester.pump();
      expect(find.text('7'), findsOneWidget);
    });

    testWidgets('stays attached while the app is only inactive', (
      tester,
    ) async {
      await tester.pumpWidget(host(builder()));
      moveTo(tester, const [AppLifecycleState.inactive]);
      addTearDown(() => moveTo(tester, const [AppLifecycleState.resumed]));
      expect(viewModel.isActive, isTrue);
    });

    testWidgets('skips the catch-up when unmounted before the frame', (
      tester,
    ) async {
      final calls = <int>[];
      await tester.pumpWidget(
        host(
          ViewModelListener<CounterViewModel, int>(
            select: (viewModel) => viewModel.state,
            listener: (_, _, next) => calls.add(next),
            child: const SizedBox(),
          ),
        ),
      );
      background(tester);
      viewModel.set(4);
      foreground(tester);
      await tester.pumpWidget(const SizedBox());
      expect(calls, isEmpty);
    });

    testWidgets('skips the catch-up when detached again before the frame', (
      tester,
    ) async {
      final calls = <int>[];
      await tester.pumpWidget(
        host(
          ViewModelListener<CounterViewModel, int>(
            select: (viewModel) => viewModel.state,
            listener: (_, _, next) => calls.add(next),
            child: const SizedBox(),
          ),
        ),
      );
      background(tester);
      viewModel.set(4);
      foreground(tester);
      background(tester);
      await tester.pump();
      expect(calls, isEmpty);
    });

    testWidgets(
      'skips the catch-up for a view model swapped before the frame',
      (tester) async {
        final other = CounterViewModel();
        addTearDown(other.dispose);
        final calls = <int>[];
        Widget listener(CounterViewModel target) => host(
          ViewModelListener<CounterViewModel, int>(
            viewModel: target,
            select: (viewModel) => viewModel.state,
            listener: (_, _, next) => calls.add(next),
            child: const SizedBox(),
          ),
        );
        await tester.pumpWidget(listener(viewModel));
        background(tester);
        viewModel.set(4);
        foreground(tester);
        await tester.pumpWidget(listener(other));
        expect(calls, isEmpty);
        expect(other.isActive, isTrue);
      },
    );
  });
}
