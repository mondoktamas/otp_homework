import 'package:demo/core/ui/theme.dart';
import 'package:flutter_sml/flutter_sml.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

extension PumpScreen on WidgetTester {
  Future<void> pumpScreen<VM extends ViewModel<Object?>>({
    required VM Function(BuildContext context) create,
    required Widget child,
  }) => pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: ViewModelScope<VM>(create: create, child: child),
    ),
  );
}
