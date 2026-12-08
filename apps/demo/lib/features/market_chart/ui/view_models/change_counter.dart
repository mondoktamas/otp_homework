import 'package:flutter_sml/flutter_sml.dart';

class ChangeCounter extends StateObserver {
  new();

  int _changes = 0;

  int get changes => _changes;

  @override
  void onChange(ViewModel<Object?> viewModel, Change<Object?> change) =>
      _changes++;
}
