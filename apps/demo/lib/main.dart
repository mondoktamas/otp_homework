import 'dart:developer';

import 'package:demo/app/app.dart';
import 'package:demo/app/dependencies.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_sml/flutter_sml.dart';

void main() {
  FlutterError.onError = (details) {
    log(details.exceptionAsString(), stackTrace: details.stack);
  };
  ViewModel.errorReporter = reportFlutterError;

  runApp(App(dependencies: AppDependencies.simulated()));
}
