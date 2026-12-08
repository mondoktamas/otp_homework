import 'package:flutter_sml/flutter_sml.dart';

class CounterViewModel extends ViewModel<int> {
  new({super.notifyRate}) : super(0);

  bool get listening => hasListeners;

  void increment() => update((value) => value + 1);

  void set(int value) => emit(value);
}
