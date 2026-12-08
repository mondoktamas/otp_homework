import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_sml/src/restorable_view_model.dart';
import 'package:sml/sml.dart';

class ViewModelScope<VM extends ViewModel<Object?>> extends StatefulWidget {
  const new({
    required VM Function(BuildContext context) this._create,
    required this.child,
    this.restorationId,
    super.key,
  }) : _value = null;

  const new value({required VM this._value, required this.child, super.key})
    : _create = null,
      restorationId = null;

  final VM Function(BuildContext context)? _create;
  final VM? _value;
  final Widget child;
  final String? restorationId;

  static VM of<VM extends ViewModel<Object?>>(BuildContext context) {
    final viewModel = maybeOf<VM>(context);
    if (viewModel == null) {
      throw FlutterError(
        'No ViewModelScope<$VM> found above ${context.widget.runtimeType}.\n'
        'Wrap the widget in ViewModelScope<$VM>(create: ...) or '
        'ViewModelScope<$VM>.value(...).',
      );
    }
    return viewModel;
  }

  static VM? maybeOf<VM extends ViewModel<Object?>>(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<_InheritedViewModel<VM>>()
          ?.viewModel;

  @override
  State<ViewModelScope<VM>> createState() => _ViewModelScopeState<VM>();
}

class _ViewModelScopeState<VM extends ViewModel<Object?>>
    extends State<ViewModelScope<VM>>
    with RestorationMixin {
  VM? _owned;
  _ViewModelRestoration? _restoration;

  VM get _viewModel => widget._value ?? (_owned ??= widget._create!(context));

  @override
  String? get restorationId => widget.restorationId;

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    if (widget.restorationId == null) {
      return;
    }
    final viewModel = _viewModel;
    if (viewModel is! RestorableViewModel<Object?>) {
      throw FlutterError(
        'ViewModelScope<$VM> has a restorationId, but $VM does not mix in '
        'RestorableViewModel.',
      );
    }
    registerForRestoration(
      _restoration ??= _ViewModelRestoration(viewModel),
      'state',
    );
  }

  @override
  Widget build(BuildContext context) =>
      _InheritedViewModel<VM>(viewModel: _viewModel, child: widget.child);

  @override
  void dispose() {
    _restoration?.dispose();
    _owned?.dispose();
    super.dispose();
  }
}

class _ViewModelRestoration extends RestorableProperty<Object?> {
  new(this._viewModel) {
    _viewModel.addListener(_save);
  }

  final RestorableViewModel<Object?> _viewModel;

  @override
  Object? createDefaultValue() => null;

  @override
  Object? fromPrimitives(Object? data) => data;

  @override
  void initWithValue(Object? value) => _viewModel.restore(value);

  @override
  Object? toPrimitives() => _viewModel.encodeCurrentState();

  void _save() {
    notifyListeners();
    SchedulerBinding.instance.ensureVisualUpdate();
  }

  @override
  void dispose() {
    _viewModel.removeListener(_save);
    super.dispose();
  }
}

class _InheritedViewModel<VM extends ViewModel<Object?>>
    extends InheritedWidget {
  const new({required this.viewModel, required super.child});

  final VM viewModel;

  @override
  bool updateShouldNotify(_InheritedViewModel<VM> oldWidget) =>
      !identical(oldWidget.viewModel, viewModel);
}

extension ViewModelContext on BuildContext {
  VM viewModel<VM extends ViewModel<Object?>>() => ViewModelScope.of<VM>(this);
}
