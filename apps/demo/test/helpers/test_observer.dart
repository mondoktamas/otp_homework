import 'package:flutter_sml/flutter_sml.dart';

enum ObservedEventKind { changed, dropped, active, inactive }

final class ObservedEvent {
  const new(this.kind, [this.change, this.reason]);

  final ObservedEventKind kind;
  final Change<Object?>? change;
  final DropReason? reason;
}

class TestObserver extends StateObserver {
  final List<ObservedEvent> events = [];

  @override
  void onChange(ViewModel<Object?> viewModel, Change<Object?> change) =>
      events.add(ObservedEvent(ObservedEventKind.changed, change));

  @override
  void onDroppedEmit(
    ViewModel<Object?> viewModel,
    Change<Object?> change,
    DropReason reason,
  ) => events.add(ObservedEvent(ObservedEventKind.dropped, change, reason));

  @override
  void onActive(ViewModel<Object?> viewModel) =>
      events.add(const ObservedEvent(ObservedEventKind.active));

  @override
  void onInactive(ViewModel<Object?> viewModel) =>
      events.add(const ObservedEvent(ObservedEventKind.inactive));
}
