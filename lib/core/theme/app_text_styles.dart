import 'package:flutter/material.dart';

/// Typography from Stitch: Plus Jakarta Sans for everything, JetBrains Mono
/// for voucher codes, stamp dates and point counters.
abstract final class AppFonts {
  static const sans = 'PlusJakartaSans';
  static const mono = 'JetBrainsMono';
}

TextStyle _sans(double size, double line, FontWeight weight, [double spacing = 0]) => TextStyle(
      fontFamily: AppFonts.sans,
      fontSize: size,
      height: line / size,
      fontWeight: weight,
      letterSpacing: spacing,
    );

abstract final class AppTextStyles {
  // Mapping: Stitch token -> Flutter TextTheme slot.
  // Slots marked (derived) are not in Stitch; they fill gaps in the scale.
  static final textTheme = TextTheme(
    displayLarge: _sans(36, 42, FontWeight.w800, -0.5), // display-lg
    displayMedium: _sans(28, 34, FontWeight.w800, -0.4), // display-lg-mobile
    displaySmall: _sans(24, 30, FontWeight.w800, -0.25), // (derived)
    headlineLarge: _sans(24, 30, FontWeight.w700, -0.25), // headline-lg
    headlineMedium: _sans(20, 26, FontWeight.w700, -0.2), // headline-md
    headlineSmall: _sans(18, 24, FontWeight.w700), // (derived)
    titleLarge: _sans(18, 24, FontWeight.w700), // title-lg
    titleMedium: _sans(16, 22, FontWeight.w600), // title-md
    titleSmall: _sans(14, 20, FontWeight.w600), // (derived)
    bodyLarge: _sans(16, 24, FontWeight.w400), // body-lg
    bodyMedium: _sans(14, 20, FontWeight.w400), // body-md
    bodySmall: _sans(12, 16, FontWeight.w400), // (derived)
    labelLarge: _sans(14, 20, FontWeight.w600, 0.1), // label-lg
    labelMedium: _sans(12, 16, FontWeight.w600, 0.2), // label-md
    labelSmall: _sans(11, 16, FontWeight.w600, 0.2), // (derived)
  );

  /// mono-md: voucher codes, stamp dates, point counters.
  static const monoMedium = TextStyle(
    fontFamily: AppFonts.mono,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
  );
}
