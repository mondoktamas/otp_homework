import 'dart:async';

import 'package:demo/features/transactions/ui/view_models/transactions_view_model.dart';
import 'package:demo/features/transactions/ui/widgets/transactions_screen.dart';
import 'package:flutter_sml/flutter_sml.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/pump_app.dart';

void main() {
  setUp(() => ViewModel.observer = const StateObserver());

  Future<void> pumpTransactions(
    WidgetTester tester,
    FakeTransactionRepository repository,
  ) => tester.pumpScreen<TransactionsViewModel>(
    create: (_) => TransactionsViewModel(repository),
    child: const TransactionsScreen(),
  );

  TransactionsViewModel viewModelOf(WidgetTester tester) => tester
      .element(find.byType(TransactionsScreen))
      .viewModel<TransactionsViewModel>();

  testWidgets('shows placeholders until a page is read', (tester) async {
    final repository = FakeTransactionRepository(refreshSize: 100)
      ..holdReads = true;
    await pumpTransactions(tester, repository);
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const ValueKey('placeholder-0')), findsOneWidget);
    expect(viewModelOf(tester).state.itemCount, 100);
    expect(viewModelOf(tester).state.pages, isEmpty);

    repository.releaseRead(0);
    await tester.pump();
    await tester.pump();
    expect(find.text('Item 0'), findsOneWidget);
    expect(find.byKey(const ValueKey('placeholder-0')), findsNothing);
    expect(viewModelOf(tester).state.pages.keys, [0]);
  });

  testWidgets('keeps a bounded window while scrolling deep', (tester) async {
    final repository = FakeTransactionRepository(
      total: 100000,
      refreshSize: 3000,
    );
    await pumpTransactions(tester, repository);
    await tester.pumpAndSettle();
    for (var i = 0; i < 20; i++) {
      await tester.drag(
        find.byKey(const Key('transactions.list')),
        const Offset(0, -3000),
      );
      await tester.pumpAndSettle();
    }
    final viewModel = viewModelOf(tester);
    expect(viewModel.state.pages.length, lessThanOrEqualTo(5));
    expect(
      viewModel.state.pages.keys.reduce((a, b) => a > b ? a : b),
      greaterThan(50),
    );
    expect(find.textContaining('Item 8'), findsWidgets);
  });

  testWidgets('pages in remote rows near the end of the cache', (tester) async {
    final repository = FakeTransactionRepository();
    await pumpTransactions(tester, repository);
    await tester.pumpAndSettle();
    expect(repository.appendCalls, greaterThan(0));
    expect(viewModelOf(tester).state.itemCount, repository.rows.length);
  });

  testWidgets('shows a retry footer when a remote page fails', (tester) async {
    final repository = FakeTransactionRepository()
      ..appendFailure = const TransactionTimeout();
    await pumpTransactions(tester, repository);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('transactions.retry')),
      200,
    );
    await tester.ensureVisible(find.byKey(const Key('transactions.retry')));
    await tester.pumpAndSettle();
    expect(find.text('Network timeout'), findsOneWidget);

    repository.appendFailure = null;
    await tester.tap(find.byKey(const Key('transactions.retry')));
    await tester.pumpAndSettle();
    expect(repository.appendCalls, greaterThan(1));
    expect(find.byKey(const Key('transactions.retry')), findsNothing);
  });

  testWidgets('shows the end of the list', (tester) async {
    await pumpTransactions(tester, FakeTransactionRepository(total: 5));
    await tester.pumpAndSettle();
    expect(find.text('All 5 transactions loaded'), findsOneWidget);
  });

  testWidgets('announces the end of the list once it is reached', (
    tester,
  ) async {
    await pumpTransactions(tester, FakeTransactionRepository(total: 30));
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('transactions.endReached')), findsNothing);

    await tester.pumpAndSettle();
    expect(
      find.text('You reached the end of your transactions'),
      findsOneWidget,
    );
  });

  testWidgets('does not announce anything while more rows remain', (
    tester,
  ) async {
    await pumpTransactions(tester, FakeTransactionRepository());
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('transactions.endReached')), findsNothing);
  });

  testWidgets('shows a spinner while the first refresh runs', (tester) async {
    final repository = FakeTransactionRepository()
      ..remoteGate = Completer<void>();
    await pumpTransactions(tester, repository);
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byKey(const Key('transactions.list')), findsNothing);

    repository.remoteGate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Item 0'), findsOneWidget);
  });

  testWidgets('retries a failed first refresh from the error view', (
    tester,
  ) async {
    final repository = FakeTransactionRepository()
      ..refreshFailure = const TransactionTimeout();
    await pumpTransactions(tester, repository);
    await tester.pumpAndSettle();
    expect(find.text('Network timeout'), findsOneWidget);

    repository.refreshFailure = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(repository.refreshCalls, 2);
    expect(find.text('Item 0'), findsOneWidget);
  });

  testWidgets('offers a retry for a failed refresh over cached rows', (
    tester,
  ) async {
    final repository = FakeTransactionRepository(total: 30)
      ..seed([for (var id = 0; id < 30; id++) transaction(id)])
      ..refreshFailure = const TransactionTimeout();
    await pumpTransactions(tester, repository);
    await tester.pumpAndSettle();
    expect(find.text('Item 0'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('transactions.retry')),
      500,
    );
    await tester.ensureVisible(find.byKey(const Key('transactions.retry')));
    await tester.pumpAndSettle();

    ScaffoldMessenger.of(tester.element(find.byType(TransactionsScreen)))
        .removeCurrentSnackBar();
    await tester.pumpAndSettle();
    repository.refreshFailure = null;
    await tester.tap(find.byKey(const Key('transactions.retry')));
    await tester.pumpAndSettle();
    expect(repository.refreshCalls, 2);
  });

  testWidgets('pull to refresh reloads from the first page', (tester) async {
    final repository = FakeTransactionRepository();
    await pumpTransactions(tester, repository);
    await tester.pumpAndSettle();
    await tester.fling(
      find.byKey(const Key('transactions.list')),
      const Offset(0, 400),
      1000,
    );
    await tester.pumpAndSettle();
    expect(repository.refreshCalls, 2);
  });
}
