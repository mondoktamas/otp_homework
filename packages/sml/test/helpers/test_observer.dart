import 'package:sml/sml.dart';

enum ObservedEventKind {
  created,
  changed,
  dropped,
  error,
  active,
  inactive,
  disposed,
}

final class ObservedEvent {
  const new(
    this.kind,
    this.viewModel, {
    this.change,
    this.dropReason,
    this.error,
  });

  final ObservedEventKind kind;
  final String viewModel;
  final Change<Object?>? change;
  final DropReason? dropReason;
  final Object? error;
}

class TestObserver extends StateObserver {
  new({this.onRecord});

  final void Function()? onRecord;
  final List<ObservedEvent> events = [];

  void _record(ObservedEvent event) {
    events.add(event);
    onRecord?.call();
  }

  @override
  void onCreate(ViewModel<Object?> viewModel) =>
      _record(ObservedEvent(ObservedEventKind.created, viewModel.debugLabel));

  @override
  void onChange(ViewModel<Object?> viewModel, Change<Object?> change) =>
      _record(
        ObservedEvent(
          ObservedEventKind.changed,
          viewModel.debugLabel,
          change: change,
        ),
      );

  @override
  void onDroppedEmit(
    ViewModel<Object?> viewModel,
    Change<Object?> change,
    DropReason reason,
  ) => _record(
    ObservedEvent(
      ObservedEventKind.dropped,
      viewModel.debugLabel,
      change: change,
      dropReason: reason,
    ),
  );

  @override
  void onError(
    ViewModel<Object?> viewModel,
    Object error,
    StackTrace stackTrace,
  ) => _record(
    ObservedEvent(ObservedEventKind.error, viewModel.debugLabel, error: error),
  );

  @override
  void onActive(ViewModel<Object?> viewModel) =>
      _record(ObservedEvent(ObservedEventKind.active, viewModel.debugLabel));

  @override
  void onInactive(ViewModel<Object?> viewModel) =>
      _record(ObservedEvent(ObservedEventKind.inactive, viewModel.debugLabel));

  @override
  void onDispose(ViewModel<Object?> viewModel) =>
      _record(ObservedEvent(ObservedEventKind.disposed, viewModel.debugLabel));
}
