import 'package:flutter/widgets.dart';
import 'package:flutter_sml/src/widgets/view_model_scope.dart';
import 'package:sml/sml.dart';

abstract class ViewModelSubscriptionState<
  W extends StatefulWidget,
  VM extends ViewModel<Object?>
>
    extends State<W> {
  late final AppLifecycleListener _lifecycle;
  VM? _viewModel;
  bool _listening = false;
  bool _tickersEnabled = true;

  VM get viewModel => _viewModel!;

  VM? get explicitViewModel;

  void onViewModelChanged();

  void onViewModelAttached() {}

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onStateChange: (_) => _sync());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _tickersEnabled = TickerMode.valuesOf(context).enabled;
    _attach(explicitViewModel ?? ViewModelScope.of<VM>(context));
  }

  @override
  void didUpdateWidget(W oldWidget) {
    super.didUpdateWidget(oldWidget);
    _attach(explicitViewModel ?? ViewModelScope.of<VM>(context));
  }

  bool get _shouldListen =>
      _tickersEnabled &&
      switch (WidgetsBinding.instance.lifecycleState) {
        AppLifecycleState.hidden ||
        AppLifecycleState.paused ||
        AppLifecycleState.detached => false,
        _ => true,
      };

  void _attach(VM next) {
    final previous = _viewModel;
    if (!identical(previous, next)) {
      if (_listening) {
        previous!.removeListener(onViewModelChanged);
        _listening = false;
      }
      _viewModel = next;
      onViewModelAttached();
    }
    _sync(resumed: identical(previous, next));
  }

  void _sync({bool resumed = true}) {
    final viewModel = _viewModel!;
    final listen = _shouldListen && !viewModel.isDisposed;
    if (listen == _listening) {
      return;
    }
    _listening = listen;
    if (!listen) {
      if (!viewModel.isDisposed) {
        viewModel.removeListener(onViewModelChanged);
      }
      return;
    }
    viewModel.addListener(onViewModelChanged);
    if (resumed) {
      WidgetsBinding.instance
        ..ensureVisualUpdate()
        ..addPostFrameCallback((_) {
          if (mounted && _listening && identical(_viewModel, viewModel)) {
            onViewModelChanged();
          }
        });
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    final viewModel = _viewModel;
    if (_listening && viewModel != null && !viewModel.isDisposed) {
      viewModel.removeListener(onViewModelChanged);
    }
    super.dispose();
  }
}
