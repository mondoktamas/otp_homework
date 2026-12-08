import 'dart:async';

import 'package:demo/features/transactions/ui/view_models/transactions_view_model.dart';
import 'package:flutter_sml/flutter_sml.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/test_observer.dart';

void main() {
  late TestObserver recorder;

  setUp(() {
    recorder = TestObserver();
    ViewModel.observer = recorder;
  });

  tearDown(() => ViewModel.observer = const StateObserver());

  void listener() {}

  TransactionsViewModel subscribed(
    FakeTransactionRepository repository, {
    PagingConfig config = const PagingConfig(),
  }) {
    final viewModel = TransactionsViewModel(repository, config: config)
      ..addListener(listener);
    addTearDown(viewModel.dispose);
    return viewModel;
  }

  Future<void> settle() async {
    for (var i = 0; i < 5; i++) {
      await flushMicrotasks();
    }
  }

  test('refreshes on creation and loads the first page', () async {
    final repository = FakeTransactionRepository();
    final viewModel = subscribed(repository);
    await settle();
    expect(repository.refreshCalls, 1);
    expect(viewModel.state.itemCount, 10);
    expect(viewModel.itemAt(0), transaction(0));
    expect(viewModel.itemAt(9), transaction(9));
    expect(viewModel.state.pages.keys, [0]);
  });

  test(
    'keeps at most maxPages pages while walking thousands of rows',
    () async {
      final repository = FakeTransactionRepository(
        total: 5000,
        refreshSize: 5000,
      );
      final viewModel = subscribed(repository);
      await settle();
      expect(viewModel.state.endReached, isTrue);
      for (var index = 0; index < 5000; index += 10) {
        expect(viewModel.itemAt(index), anyOf(isNull, transaction(index)));
        await settle();
        expect(viewModel.itemAt(index), transaction(index));
        expect(viewModel.state.pages.length, lessThanOrEqualTo(5));
        expect(
          viewModel.state.pages.values.expand((page) => page),
          hasLength(lessThanOrEqualTo(50)),
        );
      }
      expect(viewModel.state.pages.keys, unorderedEquals([497, 498, 499]));
    },
  );

  test('holds fewer pages with a smaller window', () async {
    final repository = FakeTransactionRepository(refreshSize: 500);
    final viewModel = subscribed(
      repository,
      config: const PagingConfig(maxPages: 3),
    );
    await settle();
    for (var index = 0; index < 500; index += 10) {
      viewModel.itemAt(index);
      await settle();
      expect(viewModel.state.pages.length, lessThanOrEqualTo(3));
    }
  });

  test('reloads an evicted page when the list returns to it', () async {
    final repository = FakeTransactionRepository(refreshSize: 500);
    final viewModel = subscribed(repository);
    await settle();
    for (var index = 0; index <= 200; index += 10) {
      viewModel.itemAt(index);
      await settle();
    }
    expect(viewModel.state.pages.containsKey(0), isFalse);
    expect(viewModel.itemAt(0), isNull);
    await settle();
    expect(viewModel.itemAt(0), transaction(0));
    expect(repository.reads.where((page) => page == 0), hasLength(2));
  });

  test('cancels the load of a page that left the window', () async {
    final repository = FakeTransactionRepository(refreshSize: 500)
      ..holdReads = true;
    final viewModel = subscribed(repository);
    await settle();
    expect(repository.heldReads.keys, [0, 1]);

    viewModel.itemAt(200);
    await settle();
    repository.releaseRead(0);
    await settle();
    expect(viewModel.state.pages.containsKey(0), isFalse);
    final dropped = recorder.events.singleWhere(
      (event) => event.kind == ObservedEventKind.dropped,
    );
    expect(dropped.reason, DropReason.cancelled);
    expect(dropped.change!.cause, 'loadPage');
    expect(dropped.change!.argument, 0);

    repository.heldReads.keys.toList().forEach(repository.releaseRead);
    await settle();
    expect(viewModel.state.pages.keys, unorderedEquals([19, 20, 21]));
  });

  test('prefetches the next remote page near the end', () async {
    final repository = FakeTransactionRepository();
    final viewModel = subscribed(repository);
    await settle();
    viewModel
      ..itemAt(0)
      ..itemAt(1);
    await settle();
    expect(repository.appendCalls, 1);
    expect(viewModel.state.itemCount, 20);
  });

  test('stops prefetching once the end is reached', () async {
    final repository = FakeTransactionRepository(total: 15);
    final viewModel = subscribed(repository);
    await settle();
    viewModel.itemAt(5);
    await settle();
    expect(viewModel.state.endReached, isTrue);
    viewModel.itemAt(14);
    await settle();
    expect(repository.appendCalls, 1);
    await viewModel.loadMore();
    expect(repository.appendCalls, 1);
  });

  test('waits for a retry after a failed remote page', () async {
    final repository = FakeTransactionRepository()
      ..appendFailure = const TransactionTimeout();
    final viewModel = subscribed(repository);
    await settle();
    viewModel.itemAt(0);
    await settle();
    expect(viewModel.state.error, const TransactionTimeout());
    viewModel.itemAt(1);
    await settle();
    expect(repository.appendCalls, 1);

    repository.appendFailure = null;
    await viewModel.retry();
    await settle();
    expect(viewModel.state.error, isNull);
    expect(repository.refreshCalls, 1);
    expect(viewModel.state.itemCount, 20);
  });

  test('shows cached rows until the refresh replaces them', () async {
    final repository = FakeTransactionRepository()
      ..seed([for (var id = 100; id < 130; id++) transaction(id)])
      ..remoteGate = Completer<void>();
    final viewModel = subscribed(repository);
    await settle();
    expect(viewModel.state.itemCount, 30);
    expect(viewModel.itemAt(0), transaction(100));

    viewModel.itemAt(25);
    await settle();
    repository.remoteGate!.complete();
    await settle();
    expect(viewModel.state.itemCount, 10);
    expect(viewModel.itemAt(0), transaction(0));
    expect(viewModel.state.pages.keys, [0]);
  });

  test('keeps held pages on screen while they reload', () async {
    final repository = FakeTransactionRepository();
    final viewModel = subscribed(repository);
    await settle();
    final before = viewModel.state;
    repository.holdReads = true;
    await viewModel.loadMore();
    await settle();
    expect(viewModel.itemAt(0), transaction(0));
    expect(repository.heldReads.keys, contains(0));

    repository
      ..holdReads = false
      ..heldReads.keys.toList().forEach(repository.releaseRead);
    await settle();
    expect(viewModel.state.pages[0], same(before.pages[0]));
    expect(viewModel.state.pages.keys, unorderedEquals([0, 1]));
  });

  test('watches the database only while subscribed', () async {
    final repository = FakeTransactionRepository();
    final viewModel = TransactionsViewModel(repository);
    addTearDown(viewModel.dispose);
    await settle();
    expect(repository.watched, isFalse);
    expect(viewModel.state.itemCount, 0);

    viewModel.addListener(listener);
    await settle();
    expect(repository.watched, isTrue);
    expect(viewModel.state.itemCount, 10);

    viewModel.removeListener(listener);
    await settle();
    expect(repository.watched, isFalse);
  });

  test('refresh cancels a running loadMore', () async {
    final repository = FakeTransactionRepository();
    final viewModel = subscribed(repository);
    await settle();
    final gate = repository.remoteGate = Completer<void>();
    final more = viewModel.loadMore();
    final refreshed = viewModel.refresh();
    expect(viewModel.state.refreshing, isTrue);
    gate.complete();
    await more;
    await refreshed;
    await settle();
    expect(viewModel.state.refreshing, isFalse);
    expect(viewModel.state.itemCount, 10);
  });

  test('a new refresh supersedes a running one', () async {
    final repository = FakeTransactionRepository();
    final viewModel = subscribed(repository);
    await settle();
    final gate = repository.remoteGate = Completer<void>();
    final first = viewModel.refresh();
    final second = viewModel.refresh();
    gate.complete();
    await first;
    await second;
    await settle();
    expect(repository.refreshCalls, 3);
    expect(viewModel.state.refreshing, isFalse);
    expect(
      [
        for (final event in recorder.events)
          if (event.kind == ObservedEventKind.dropped)
            (event.change!.cause, event.reason),
      ],
      [('refresh', DropReason.cancelled)],
    );
  });

  test('drops a loadMore while one is running', () async {
    final repository = FakeTransactionRepository();
    final viewModel = subscribed(repository);
    await settle();
    final gate = repository.remoteGate = Completer<void>();
    final first = viewModel.loadMore();
    await viewModel.loadMore();
    gate.complete();
    await first;
    expect(repository.appendCalls, 1);
  });

  test('loadMore waits for a running refresh', () async {
    final repository = FakeTransactionRepository()
      ..remoteGate = Completer<void>();
    final viewModel = subscribed(repository);
    await viewModel.loadMore();
    expect(repository.appendCalls, 0);
    viewModel.itemAt(0);
    await settle();
    expect(repository.appendCalls, 0);
  });

  test('reports a failed refresh', () async {
    final repository = FakeTransactionRepository()
      ..refreshFailure = const TransactionTimeout();
    final viewModel = subscribed(repository);
    await settle();
    expect(viewModel.state.error, const TransactionTimeout());
    expect(viewModel.state.refreshing, isFalse);
    expect(viewModel.state.itemCount, 0);

    repository.refreshFailure = null;
    await viewModel.retry();
    await settle();
    expect(repository.refreshCalls, 2);
    expect(viewModel.state.error, isNull);
    expect(viewModel.state.itemCount, 10);
    await viewModel.retry();
    expect(repository.refreshCalls, 2);
  });

  test('reports a failed page read and retries it on the next build', () async {
    final errors = <Object>[];
    final reporter = ViewModel.errorReporter;
    ViewModel.errorReporter = (_, error, _) => errors.add(error);
    addTearDown(() => ViewModel.errorReporter = reporter);
    final repository = FakeTransactionRepository()
      ..readFailure = const TransactionTimeout();
    final viewModel = subscribed(repository);
    await settle();
    expect(errors, [const TransactionTimeout()]);
    expect(viewModel.itemAt(0), isNull);

    repository.readFailure = null;
    await settle();
    expect(viewModel.itemAt(0), transaction(0));
  });

  test('drops page loads that finish after dispose', () async {
    final repository = FakeTransactionRepository()..holdReads = true;
    final viewModel = TransactionsViewModel(repository)..addListener(listener);
    await settle();
    viewModel.dispose();
    repository.releaseRead(0);
    await settle();
    expect(viewModel.state.pages, isEmpty);
    expect(
      recorder.events.where((event) => event.kind == ObservedEventKind.dropped),
      isNotEmpty,
    );
  });

  test('ignores the window once disposed', () async {
    final repository = FakeTransactionRepository();
    final viewModel = TransactionsViewModel(repository)..addListener(listener);
    await settle();
    viewModel
      ..itemAt(500)
      ..dispose();
    await settle();
    expect(repository.reads, [0]);
  });

  group('TransactionsState', () {
    test('compares by version, not by walking the pages', () {
      const empty = TransactionsState();
      final counted = empty.copyWith(itemCount: 3);
      expect(counted, empty.copyWith(itemCount: 3));
      expect(counted.hashCode, empty.copyWith(itemCount: 3).hashCode);
      expect(counted.withPage(0, [transaction(0)]), isNot(counted));
      expect(counted, isNot(empty));
    });

    test('holds unmodifiable pages and describes itself', () {
      final state = const TransactionsState(itemCount: 30)
          .withPage(0, [transaction(0), transaction(1)])
          .withPage(2, [transaction(20)]);
      expect(state.pages[0], [transaction(0), transaction(1)]);
      expect(state.version, 2);
      expect(() => state.pages[0]!.add(transaction(3)), throwsUnsupportedError);
      expect(() => state.pages.remove(0), throwsUnsupportedError);
      expect(
        state.toString(),
        'TransactionsState(v2, 30 rows, pages: [0, 2], end reached: false, '
        'refreshing: false, error: null)',
      );
    });

    test('keeps or clears the error on copy', () {
      final failed = const TransactionsState().copyWith(error: 'offline');
      expect(failed.copyWith(itemCount: 1).error, 'offline');
      expect(failed.copyWith(error: null).error, isNull);
      expect(failed, isNot(const TransactionsState(version: 1)));
    });
  });
}
