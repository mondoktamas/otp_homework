import 'dart:async';
import 'dart:math';

import 'package:demo/features/transactions/domain/models/transaction.dart';
import 'package:demo/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_sml/flutter_sml.dart';

@immutable
final class PagingConfig {
  const new({this.prefetchDistance = 25, this.maxPages = 5});

  final int prefetchDistance;
  final int maxPages;
}

const Object _unchanged = Object();

@immutable
final class TransactionsState {
  const new({
    this.itemCount = 0,
    this.pages = const {},
    this.endReached = false,
    this.refreshing = false,
    this.error,
    this.version = 0,
  });

  final int itemCount;
  final Map<int, List<Transaction>> pages;
  final bool endReached;
  final bool refreshing;
  final Object? error;
  final int version;

  TransactionsState copyWith({
    int? itemCount,
    Map<int, List<Transaction>>? pages,
    bool? endReached,
    bool? refreshing,
    Object? error = _unchanged,
  }) => TransactionsState(
    itemCount: itemCount ?? this.itemCount,
    pages: pages == null ? this.pages : Map.unmodifiable(pages),
    endReached: endReached ?? this.endReached,
    refreshing: refreshing ?? this.refreshing,
    error: identical(error, _unchanged) ? this.error : error,
    version: version + 1,
  );

  TransactionsState withPage(int page, List<Transaction> items) =>
      copyWith(pages: {...pages, page: List.unmodifiable(items)});

  @override
  bool operator ==(Object other) =>
      other is TransactionsState &&
      other.version == version &&
      other.itemCount == itemCount &&
      other.endReached == endReached &&
      other.refreshing == refreshing &&
      other.error == error;

  @override
  int get hashCode =>
      Object.hash(version, itemCount, endReached, refreshing, error);

  @override
  String toString() =>
      'TransactionsState(v$version, $itemCount rows, '
      'pages: ${pages.keys.toList()}, end reached: $endReached, '
      'refreshing: $refreshing, error: $error)';
}

class TransactionsViewModel extends ViewModel<TransactionsState> {
  new(this._repository, {this.config = const PagingConfig()})
    : super(const TransactionsState()) {
    listenWhileSubscribed(
      _repository.watchCount,
      _onCount,
      cause: 'invalidate',
    );
    addDisposer(_cancelJobs);
    unawaited(refresh());
  }

  final TransactionRepository _repository;
  final PagingConfig config;
  final Map<int, Job> _pageJobs = {};
  Job? _refreshJob;
  Job? _loadMoreJob;
  bool _appendFailed = false;
  int _anchor = 0;
  int _windowAnchor = -1;
  bool _windowScheduled = false;
  bool _prefetchScheduled = false;

  int get pageSize => _repository.pageSize;

  Transaction? itemAt(int index) {
    final page = index ~/ pageSize;
    _anchor = page;
    final items = state.pages[page];
    if (items == null || page != _windowAnchor) {
      _scheduleWindow();
    }
    if (_shouldPrefetch(index)) {
      _prefetchScheduled = true;
      scheduleMicrotask(() {
        _prefetchScheduled = false;
        unawaited(loadMore());
      });
    }
    final offset = index - page * pageSize;
    return items != null && offset < items.length ? items[offset] : null;
  }

  bool _shouldPrefetch(int index) =>
      !_prefetchScheduled &&
      !state.endReached &&
      index >= state.itemCount - config.prefetchDistance &&
      _loadMoreJob == null &&
      state.error == null &&
      !state.refreshing;

  void _scheduleWindow() {
    if (_windowScheduled) {
      return;
    }
    _windowScheduled = true;
    scheduleMicrotask(_ensureWindow);
  }

  int get _lastPage =>
      state.itemCount == 0 ? -1 : (state.itemCount - 1) ~/ pageSize;

  void _ensureWindow() {
    _windowScheduled = false;
    if (isDisposed) {
      return;
    }
    final lastPage = _lastPage;
    final anchor = min(_anchor, max(lastPage, 0));
    _windowAnchor = anchor;
    final reach = config.maxPages ~/ 2;
    bool outside(int page) => (page - anchor).abs() > reach;

    for (final page in _pageJobs.keys.where(outside).toList()) {
      _pageJobs.remove(page)!.cancel();
    }
    if (state.pages.keys.any(outside)) {
      update(
        (state) => state.copyWith(
          pages: {...state.pages}..removeWhere((page, _) => outside(page)),
        ),
        cause: 'evict',
      );
    }
    for (var page = anchor - 1; page <= anchor + 1; page++) {
      if (page >= 0 &&
          page <= lastPage &&
          !state.pages.containsKey(page) &&
          !_pageJobs.containsKey(page)) {
        _loadPage(page);
      }
    }
  }

  void _loadPage(int page) {
    final job = Job('loadPage', argument: page);
    _pageJobs[page] = job;
    unawaited(
      job.run(() async {
        try {
          final items = await _repository.readPage(page);
          if (!listEquals(state.pages[page], items)) {
            update((state) => state.withPage(page, items));
          }
        } on Object catch (error, stackTrace) {
          onError(error, stackTrace);
        } finally {
          if (identical(_pageJobs[page], job)) {
            _pageJobs.remove(page);
          }
        }
      }),
    );
  }

  void _cancelPageJobs() {
    final jobs = _pageJobs.values.toList();
    _pageJobs.clear();
    for (final job in jobs) {
      job.cancel();
    }
  }

  void _onCount(int count) {
    final lastPage = count == 0 ? -1 : (count - 1) ~/ pageSize;
    final held = state.pages.keys.where((page) => page <= lastPage).toList();
    if (count != state.itemCount || held.length != state.pages.length) {
      emit(
        state.copyWith(
          itemCount: count,
          pages: {for (final page in held) page: state.pages[page]!},
        ),
        cause: 'invalidate',
      );
    }
    _cancelPageJobs();
    held.forEach(_loadPage);
    _scheduleWindow();
  }

  Future<void> refresh() {
    _refreshJob?.cancel();
    _cancelLoadMore();
    final job = _refreshJob = Job('refresh');
    return job.run(() async {
      _appendFailed = false;
      update((state) => state.copyWith(refreshing: true, error: null));
      final result = await _repository.refresh();
      if (identical(_refreshJob, job)) {
        _refreshJob = null;
      }
      update(
        (state) => switch (result) {
          Success(:final value) => state.copyWith(
            refreshing: false,
            endReached: value,
          ),
          Failure(:final error) => state.copyWith(
            refreshing: false,
            error: error,
          ),
        },
      );
    });
  }

  Future<void> loadMore() async {
    if (_loadMoreJob != null ||
        state.endReached ||
        state.refreshing ||
        state.error != null) {
      return;
    }
    final job = _loadMoreJob = Job('loadMore');
    await job.run(() async {
      final result = await _repository.loadNextPage();
      if (!identical(_loadMoreJob, job)) {
        return;
      }
      _loadMoreJob = null;
      switch (result) {
        case Success(:final value) when value != state.endReached:
          emit(state.copyWith(endReached: value));
        case Success():
          break;
        case Failure(:final error):
          _appendFailed = true;
          emit(state.copyWith(error: error));
      }
    });
  }

  Future<void> retry() {
    if (state.error == null) {
      return Future.value();
    }
    if (!_appendFailed) {
      return refresh();
    }
    _appendFailed = false;
    emit(state.copyWith(error: null), cause: 'retry');
    return loadMore();
  }

  void _cancelLoadMore() {
    _loadMoreJob?.cancel();
    _loadMoreJob = null;
  }

  void _cancelJobs() {
    _refreshJob?.cancel();
    _cancelLoadMore();
    _cancelPageJobs();
  }
}
