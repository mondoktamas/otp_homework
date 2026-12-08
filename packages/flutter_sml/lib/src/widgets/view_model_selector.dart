import 'package:flutter/widgets.dart';
import 'package:flutter_sml/src/widgets/view_model_subscription.dart';
import 'package:sml/sml.dart';

class ViewModelSelector<VM extends ViewModel<Object?>, T>
    extends StatefulWidget {
  const new({
    required this.selector,
    required this.builder,
    this.viewModel,
    super.key,
  });

  final VM? viewModel;
  final T Function(VM viewModel) selector;
  final Widget Function(BuildContext context, T value) builder;

  @override
  State<ViewModelSelector<VM, T>> createState() =>
      _ViewModelSelectorState<VM, T>();
}

class _ViewModelSelectorState<VM extends ViewModel<Object?>, T>
    extends ViewModelSubscriptionState<ViewModelSelector<VM, T>, VM> {
  late T _selected;

  @override
  VM? get explicitViewModel => widget.viewModel;

  @override
  void onViewModelAttached() => _selected = widget.selector(viewModel);

  @override
  void didUpdateWidget(ViewModelSelector<VM, T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    _selected = widget.selector(viewModel);
  }

  @override
  void onViewModelChanged() {
    final next = widget.selector(viewModel);
    if (next != _selected) {
      setState(() => _selected = next);
    }
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _selected);
}
