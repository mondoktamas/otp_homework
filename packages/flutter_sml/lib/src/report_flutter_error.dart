import 'package:flutter/foundation.dart';
import 'package:sml/sml.dart';

void reportFlutterError(
  ViewModel<Object?> viewModel,
  Object error,
  StackTrace stackTrace,
) => FlutterError.reportError(
  FlutterErrorDetails(
    exception: error,
    stack: stackTrace,
    library: 'sml',
    context: ErrorDescription('in ${viewModel.debugLabel}'),
  ),
);
