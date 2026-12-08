import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const Color brand = Color(0xFF52AE30);
  static const Color up = Color(0xFF1E9E4A);
  static const Color down = Color(0xFFD64545);
}

abstract final class AppTheme {
  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.brand,
      brightness: brightness,
    );
    return ThemeData(
      colorScheme: scheme,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        centerTitle: false,
      ),
      cardTheme: const CardThemeData(margin: EdgeInsets.zero),
    );
  }
}

abstract final class Spacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
}
