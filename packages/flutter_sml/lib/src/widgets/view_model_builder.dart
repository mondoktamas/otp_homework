import 'package:flutter/widgets.dart';
import 'package:flutter_sml/src/widgets/view_model_subscription.dart';
import 'package:sml/sml.dart';

class ViewModelBuilder<VM extends ViewModel<Object?>> extends StatefulWidget {
  const new({required this.builder, this.viewModel, super.key});

  final VM? viewModel;
  final Widget Function(BuildContext context, VM viewModel) builder;

  @override
  State<ViewModelBuilder<VM>> createState() => _ViewModelBuilderState<VM>();
}

class _ViewModelBuilderState<VM extends ViewModel<Object?>>
    extends ViewModelSubscriptionState<ViewModelBuilder<VM>, VM> {
  @override
  VM? get explicitViewModel => widget.viewModel;

  @override
  void onViewModelChanged() => setState(() {});

  @override
  Widget build(BuildContext context) => widget.builder(context, viewModel);
}
