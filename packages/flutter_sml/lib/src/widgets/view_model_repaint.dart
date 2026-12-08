import 'package:flutter/widgets.dart';
import 'package:flutter_sml/src/widgets/view_model_subscription.dart';
import 'package:sml/sml.dart';

class ViewModelRepaint<VM extends ViewModel<Object?>> extends StatefulWidget {
  const new({required this.builder, this.viewModel, super.key});

  final VM? viewModel;
  final Widget Function(BuildContext context, VM viewModel, Listenable repaint)
  builder;

  @override
  State<ViewModelRepaint<VM>> createState() => _ViewModelRepaintState<VM>();
}

class _RepaintNotifier extends ChangeNotifier {
  void repaint() => notifyListeners();
}

class _ViewModelRepaintState<VM extends ViewModel<Object?>>
    extends ViewModelSubscriptionState<ViewModelRepaint<VM>, VM> {
  final _RepaintNotifier _repaint = _RepaintNotifier();

  @override
  VM? get explicitViewModel => widget.viewModel;

  @override
  void onViewModelChanged() => _repaint.repaint();

  @override
  void dispose() {
    super.dispose();
    _repaint.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, viewModel, _repaint);
}
