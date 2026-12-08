import 'package:sml/sml.dart';

mixin RestorableViewModel<S> on ViewModel<S> {
  Object? encodeState(S state);

  S decodeState(Object data);

  Object? encodeCurrentState() => encodeState(state);

  void restore(Object? data) {
    if (data != null) {
      emit(decodeState(data), cause: 'restore');
    }
  }
}
