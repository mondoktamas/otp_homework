import 'package:demo/core/ui/async_states.dart';
import 'package:demo/core/ui/formatters.dart';
import 'package:demo/core/ui/theme.dart';
import 'package:demo/features/transactions/domain/models/transaction.dart';
import 'package:demo/features/transactions/ui/view_models/transactions_view_model.dart';
import 'package:flutter_sml/flutter_sml.dart';
import 'package:material_ui/material_ui.dart';

class TransactionsScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('List Of Transactions')),
    body: ViewModelConsumer<TransactionsViewModel, bool>(
      select: (viewModel) => viewModel.state.endReached,
      listener: _onEndReachedChanged,
      builder: (context, viewModel) => _body(viewModel),
    ),
  );

  static void _onEndReachedChanged(
    BuildContext context,
    bool previous,
    bool endReached,
  ) {
    if (!endReached) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        key: Key('transactions.endReached'),
        content: Text('You reached the end of your transactions'),
      ),
    );
  }

  Widget _body(TransactionsViewModel viewModel) {
    final state = viewModel.state;
    final error = state.error;
    if (state.itemCount == 0 && !state.endReached) {
      if (error != null) {
        return ErrorView(message: '$error', onRetry: viewModel.retry);
      }
      return const LoadingView();
    }
    return RefreshIndicator(
      onRefresh: viewModel.refresh,
      child: ListView.builder(
        key: const Key('transactions.list'),
        physics: const AlwaysScrollableScrollPhysics(),
        itemExtent: _TransactionTile.extent,
        addAutomaticKeepAlives: false,
        itemCount: state.itemCount + 1,
        itemBuilder: (context, index) {
          if (index == state.itemCount) {
            return _Footer(
              endReached: state.endReached,
              count: state.itemCount,
              error: error,
              onRetry: viewModel.retry,
            );
          }
          final transaction = viewModel.itemAt(index);
          return transaction == null
              ? _PlaceholderTile(key: ValueKey('placeholder-$index'))
              : _TransactionTile(transaction: transaction);
        },
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  const new({required this.transaction});

  static const double extent = 72;

  final Transaction transaction;

  static IconData _icon(TransactionCategory category) => switch (category) {
    TransactionCategory.groceries => Icons.shopping_basket_outlined,
    TransactionCategory.transport => Icons.directions_bus_outlined,
    TransactionCategory.salary => Icons.payments_outlined,
    TransactionCategory.utilities => Icons.bolt_outlined,
    TransactionCategory.leisure => Icons.local_activity_outlined,
  };

  @override
  Widget build(BuildContext context) => ListTile(
    leading: CircleAvatar(child: Icon(_icon(transaction.category))),
    title: Text(transaction.title),
    subtitle: Text(
      '#${transaction.id} · ${Formatters.date(transaction.bookedAt)}',
    ),
    trailing: Text(
      Formatters.money(transaction.amount, transaction.currency),
      style: TextStyle(
        color: transaction.isIncome ? AppColors.up : null,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

class _PlaceholderTile extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHighest;
    Widget bar(double width) => Container(
      width: width,
      height: 12,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
      child: Row(
        children: [
          CircleAvatar(backgroundColor: color),
          const SizedBox(width: Spacing.md),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                bar(140),
                const SizedBox(height: Spacing.sm),
                bar(90),
              ],
            ),
          ),
          bar(70),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const new({
    required this.endReached,
    required this.count,
    required this.error,
    required this.onRetry,
  });

  final bool endReached;
  final int count;
  final Object? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final error = this.error;
    final Widget child;
    if (error != null) {
      child = Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(child: Text('$error', overflow: TextOverflow.ellipsis)),
          TextButton(
            key: const Key('transactions.retry'),
            onPressed: onRetry,
            child: const Text('Retry'),
          ),
        ],
      );
    } else if (endReached) {
      child = Text('All ${Formatters.count(count)} transactions loaded');
    } else {
      child = const SizedBox.square(
        dimension: 24,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }
    return Center(child: child);
  }
}
