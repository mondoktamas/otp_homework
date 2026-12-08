import 'package:flutter_sml/flutter_sml.dart';

enum ObservedEventKind { changed, active, inactive }

class TestObserver extends StateObserver {
  final List<ObservedEventKind> events = [];
  final List<String> causes = [];

  void _record(ObservedEventKind kind) => events.add(kind);

  @override
  void onChange(ViewModel<Object?> viewModel, Change<Object?> change) {
    causes.add(change.cause);
    _record(ObservedEventKind.changed);
  }

  @override
  void onActive(ViewModel<Object?> viewModel) =>
      _record(ObservedEventKind.active);

  @override
  void onInactive(ViewModel<Object?> viewModel) =>
      _record(ObservedEventKind.inactive);
}
