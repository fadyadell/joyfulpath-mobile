import 'package:material_ui/material_ui.dart';

/// Design tokens copied from the web app
/// (`apps/web/src/app/globals.css`, `@theme`). Change them there first.
class AppColors {
  const AppColors._();

  static const success = Color(0xFF16A34A);
  static const successContainer = Color(0xFFDCFCE7);
  static const onSuccess = Color(0xFFFFFFFF);
  static const onSuccessContainer = Color(0xFF14532D);
  static const warning = Color(0xFFD97706);
  static const warningContainer = Color(0xFFFEF3C7);
  static const onWarning = Color(0xFFFFFFFF);

  static const background = Color(0xFFF7F9FB);

  /// The web is light-only, so there is no dark scheme.
  static const scheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF214FC7),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFF4169E1),
    onPrimaryContainer: Color(0xFFF8F7FF),
    primaryFixed: Color(0xFFDCE1FF),
    primaryFixedDim: Color(0xFFB6C4FF),
    onPrimaryFixed: Color(0xFF00164E),
    onPrimaryFixedVariant: Color(0xFF003BAF),
    secondary: Color(0xFF705D00),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFFCD400),
    onSecondaryContainer: Color(0xFF6E5C00),
    secondaryFixed: Color(0xFFFFE16D),
    secondaryFixedDim: Color(0xFFE9C400),
    onSecondaryFixed: Color(0xFF221B00),
    onSecondaryFixedVariant: Color(0xFF544600),
    tertiary: Color(0xFF006732),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFF008342),
    onTertiaryContainer: Color(0xFFE2FFE3),
    tertiaryFixed: Color(0xFF83FBA5),
    tertiaryFixedDim: Color(0xFF66DD8B),
    onTertiaryFixed: Color(0xFF00210C),
    onTertiaryFixedVariant: Color(0xFF005227),
    error: Color(0xFFBA1A1A),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF93000A),
    surface: Color(0xFFFAF8FF),
    onSurface: Color(0xFF1A1B23),
    onSurfaceVariant: Color(0xFF434654),
    surfaceDim: Color(0xFFD9D9E3),
    surfaceBright: Color(0xFFFAF8FF),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF3F2FD),
    surfaceContainer: Color(0xFFEDEDF7),
    surfaceContainerHigh: Color(0xFFE8E7F2),
    surfaceContainerHighest: Color(0xFFE2E1EC),
    outline: Color(0xFF727785),
    outlineVariant: Color(0xFFC2C6D6),
    inverseSurface: Color(0xFF2F3038),
    onInverseSurface: Color(0xFFF0F0FA),
    inversePrimary: Color(0xFFB6C4FF),
    surfaceTint: Color(0xFF2854CC),
  );
}

class AppRadius {
  const AppRadius._();

  static const double sm = 4;
  static const double md = 8;
  static const double lg = 12;
  static const double xl = 16;
  static const double xxl = 24;
  static const double full = 9999;
}

class AppShadows {
  const AppShadows._();

  static const card = [
    BoxShadow(color: Color(0x140058BE), blurRadius: 12, offset: Offset(0, 4)),
  ];
  static const elevated = [
    BoxShadow(color: Color(0x290058BE), blurRadius: 36, offset: Offset(0, 12)),
  ];

  /// Solid "3D push" edge under primary buttons.
  static const tactile = [
    BoxShadow(color: Color(0xFF004395), offset: Offset(0, 4)),
  ];
}
