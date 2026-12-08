import 'dart:async';

import 'package:demo/app/dependencies.dart';
import 'package:demo/app/router.dart';
import 'package:demo/core/ui/theme.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class App extends StatefulWidget {
  const new({required this.dependencies, super.key});

  final AppDependencies dependencies;

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final GoRouter _router = buildRouter();

  @override
  void dispose() {
    _router.dispose();
    unawaited(widget.dependencies.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => DependencyScope(
    dependencies: widget.dependencies,
    child: MaterialApp.router(
      title: 'sml demo',
      restorationScopeId: 'app',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      routerConfig: _router,
    ),
  );
}
