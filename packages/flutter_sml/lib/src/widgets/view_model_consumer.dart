import 'package:flutter/widgets.dart';
import 'package:flutter_sml/src/widgets/view_model_builder.dart';
import 'package:flutter_sml/src/widgets/view_model_listener.dart';
import 'package:sml/sml.dart';

class ViewModelConsumer<VM extends ViewModel<Object?>, T>
    extends StatelessWidget {
  const new({
    required this.select,
    required this.listener,
    required this.builder,
    this.viewModel,
    super.key,
  });

  final VM? viewModel;
  final T Function(VM viewModel) select;
  final void Function(BuildContext context, T previous, T next) listener;
  final Widget Function(BuildContext context, VM viewModel) builder;

  @override
  Widget build(BuildContext context) => ViewModelListener<VM, T>(
    viewModel: viewModel,
    select: select,
    listener: listener,
    child: ViewModelBuilder<VM>(viewModel: viewModel, builder: builder),
  );
}
