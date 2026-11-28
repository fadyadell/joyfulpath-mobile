import 'package:material_ui/material_ui.dart';

/// Phase 1 baseline theme. Phase 2 aligns colors/typography with the web
/// design tokens.
class AppTheme {
  const AppTheme._();

  static const _seed = Color(0xFF6C4DF6);

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness b) => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: _seed, brightness: b),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      );
}
