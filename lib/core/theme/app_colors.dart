import 'package:flutter/material.dart';

import '../config/brand_config.dart';

/// Colour tokens from the Stitch design system (DESIGN.md).
abstract final class AppColors {
  static const light = ColorScheme(
    brightness: Brightness.light,
    primary: BrandConfig.navy, // #1B1F5E
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFE0E0FF),
    onPrimaryContainer: Color(0xFF0E1153),
    secondary: Color(0xFF994700),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFFFDBC8),
    onSecondaryContainer: Color(0xFF321200),
    tertiary: Color(0xFF6E3819),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFFFDBCA),
    onTertiaryContainer: Color(0xFF341100),
    error: Color(0xFFBA1A1A),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF93000A),
    surface: Color(0xFFF5F6FA),
    onSurface: Color(0xFF191C1F),
    onSurfaceVariant: Color(0xFF464650),
    surfaceDim: Color(0xFFD9DADE),
    surfaceBright: Color(0xFFFFFFFF),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFEFF1F5),
    surfaceContainer: Color(0xFFEDEEF2),
    surfaceContainerHigh: Color(0xFFE7E8EC),
    surfaceContainerHighest: Color(0xFFE1E2E6),
    outline: Color(0xFF777681),
    outlineVariant: Color(0xFFC7C5D1),
    inverseSurface: Color(0xFF2E3134),
    onInverseSurface: Color(0xFFEFF1F5),
    inversePrimary: Color(0xFFBFC2FF),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
  );

  static const dark = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFBFC2FF),
    onPrimary: Color(0xFF252968),
    primaryContainer: BrandConfig.navy, // #1B1F5E
    onPrimaryContainer: Color(0xFFE0E0FF),
    secondary: Color(0xFFFFB68B),
    onSecondary: Color(0xFF522300),
    secondaryContainer: Color(0xFF994700),
    onSecondaryContainer: Color(0xFFFFDBC8),
    tertiary: Color(0xFFFFB690),
    onTertiary: Color(0xFF522305),
    tertiaryContainer: Color(0xFF461A00),
    onTertiaryContainer: Color(0xFFFFDBCA),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: Color(0xFF111416),
    onSurface: Color(0xFFE1E2E6),
    onSurfaceVariant: Color(0xFFC7C5D1),
    surfaceDim: Color(0xFF111416),
    surfaceBright: Color(0xFF37393D),
    surfaceContainerLowest: Color(0xFF0C0E11),
    surfaceContainerLow: Color(0xFF191C1F),
    surfaceContainer: Color(0xFF1D2023),
    surfaceContainerHigh: Color(0xFF272A2D),
    surfaceContainerHighest: Color(0xFF323538),
    outline: Color(0xFF918F9B),
    outlineVariant: Color(0xFF464650),
    inverseSurface: Color(0xFFE1E2E6),
    onInverseSurface: Color(0xFF2E3134),
    inversePrimary: Color(0xFF545899),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
  );
}

/// Colours that ColorScheme has no slot for: success (check-ins, unlocked
/// stamps, correct answers) and the orange accent (CTAs, points, streaks).
@immutable
class AppExtraColors extends ThemeExtension<AppExtraColors> {
  const AppExtraColors({
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.accent,
    required this.onAccent,
  });

  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color accent;
  final Color onAccent;

  static const light = AppExtraColors(
    success: Color(0xFF15803D),
    onSuccess: Color(0xFFFFFFFF),
    successContainer: Color(0xFFDCFCE7),
    onSuccessContainer: Color(0xFF14532D),
    accent: BrandConfig.orange,
    onAccent: BrandConfig.onOrange,
  );

  /// Stitch gives one success set only. On dark surfaces the light-mode green
  /// is too dark, so these are lighter equivalents. Check with Stitch.
  static const dark = AppExtraColors(
    success: Color(0xFF4ADE80),
    onSuccess: Color(0xFF052E16),
    successContainer: Color(0xFF14532D),
    onSuccessContainer: Color(0xFFDCFCE7),
    accent: BrandConfig.orange,
    onAccent: BrandConfig.onOrange,
  );

  @override
  AppExtraColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? accent,
    Color? onAccent,
  }) {
    return AppExtraColors(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
    );
  }

  @override
  AppExtraColors lerp(ThemeExtension<AppExtraColors>? other, double t) {
    if (other is! AppExtraColors) return this;
    return AppExtraColors(
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      successContainer: Color.lerp(successContainer, other.successContainer, t)!,
      onSuccessContainer: Color.lerp(onSuccessContainer, other.onSuccessContainer, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
    );
  }
}
