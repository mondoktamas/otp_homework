import 'package:flutter/widgets.dart';
import 'package:flutter_sml/src/widgets/view_model_subscription.dart';
import 'package:sml/sml.dart';

class ViewModelListener<VM extends ViewModel<Object?>, T>
    extends StatefulWidget {
  const new({
    required this.select,
    required this.listener,
    required this.child,
    this.viewModel,
    super.key,
  });

  final VM? viewModel;
  final T Function(VM viewModel) select;
  final void Function(BuildContext context, T previous, T next) listener;
  final Widget child;

  @override
  State<ViewModelListener<VM, T>> createState() =>
      _ViewModelListenerState<VM, T>();
}

class _ViewModelListenerState<VM extends ViewModel<Object?>, T>
    extends ViewModelSubscriptionState<ViewModelListener<VM, T>, VM> {
  late T _selected;

  @override
  VM? get explicitViewModel => widget.viewModel;

  @override
  void onViewModelAttached() => _selected = widget.select(viewModel);

  @override
  void onViewModelChanged() {
    final previous = _selected;
    final next = widget.select(viewModel);
    if (next == previous) {
      return;
    }
    _selected = next;
    widget.listener(context, previous, next);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
