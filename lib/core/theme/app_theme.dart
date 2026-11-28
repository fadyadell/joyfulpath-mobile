import 'package:material_ui/material_ui.dart';

import 'app_tokens.dart';

/// Material theme built from the web design tokens.
class AppTheme {
  const AppTheme._();

  static const _arabicFont = 'Cairo';
  static const _latinFont = 'Inter';

  /// Cairo leads for Arabic and Inter for everything else, as on the web.
  static ThemeData light(Locale locale) {
    final arabic = locale.languageCode == 'ar';
    final family = arabic ? _arabicFont : _latinFont;
    final fallback = [arabic ? _latinFont : _arabicFont];
    const scheme = AppColors.scheme;

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: family,
      fontFamilyFallback: fallback,
    );

    // Both fonts are variable: set the weight axis along with fontWeight.
    TextStyle? weighted(TextStyle? s, FontWeight w) => s?.copyWith(
          fontWeight: w,
          fontVariations: [FontVariation('wght', w.value.toDouble())],
        );
    final t = base.textTheme;
    final text = t.copyWith(
      headlineLarge: weighted(t.headlineLarge, FontWeight.w800),
      headlineMedium: weighted(t.headlineMedium, FontWeight.w800),
      headlineSmall: weighted(t.headlineSmall, FontWeight.w700),
      titleLarge: weighted(t.titleLarge, FontWeight.w700),
      titleMedium: weighted(t.titleMedium, FontWeight.w600),
      titleSmall: weighted(t.titleSmall, FontWeight.w600),
      labelLarge: weighted(t.labelLarge, FontWeight.w700),
    );

    final buttonText = text.labelLarge?.copyWith(fontSize: 16);
    const buttonSize = Size(64, 48);
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.xl),
    );

    OutlineInputBorder inputBorder(Color color) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: BorderSide(color: color, width: 2),
        );

    return base.copyWith(
      textTheme: text,
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surfaceContainerLowest,
        foregroundColor: scheme.onSurface,
        titleTextStyle: text.titleLarge?.copyWith(color: scheme.onSurface),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLowest,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: buttonSize,
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: buttonSize,
          shape: buttonShape,
          textStyle: buttonText,
          side: BorderSide(color: scheme.primary, width: 2),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainer,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: inputBorder(Colors.transparent),
        enabledBorder: inputBorder(Colors.transparent),
        disabledBorder: inputBorder(Colors.transparent),
        focusedBorder: inputBorder(scheme.primary),
        errorBorder: inputBorder(scheme.error),
        focusedErrorBorder: inputBorder(scheme.error),
      ),
    );
  }
}
