import 'package:flutter/material.dart';

/// Spacing from Stitch (4px base grid). Use these instead of raw numbers.
abstract final class AppSpacing {
  static const double xs = 4; // gutter-xs
  static const double sm = 8; // gutter-sm
  static const double md = 12; // gutter-md
  static const double lg = 16; // gutter-lg
  static const double xl = 20; // gutter-xl
  static const double section = 24; // between major sections
  static const double page = 16; // page-margin (left/right)

  /// Minimum touch target (Stitch and SRS NFR-06: at least 44px).
  static const double minTouch = 44;
}

/// Corner radius from Stitch.
abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 12; // buttons, search inputs
  static const double lg = 16; // photo cards
  static const double xl = 20; // hero banners
  static const double xxl = 24; // bottom sheet / modal top corners
  static const double full = 9999; // pills and chips
}

/// Card shadow from Stitch: 0 4px 20px rgba(27, 31, 94, 0.06).
/// Use on custom card containers. Stitch prefers this over borders.
abstract final class AppShadows {
  static const card = [
    BoxShadow(
      color: Color(0x0F1B1F5E), // navy at 6%
      offset: Offset(0, 4),
      blurRadius: 20,
    ),
  ];
}

/// Motion from Stitch.
abstract final class AppMotion {
  static const stateChange = Duration(milliseconds: 120);
  static const stateChangeCurve = Curves.easeOut;

  static const surfaceEnter = Duration(milliseconds: 260);
  static const surfaceEnterCurve = Cubic(0.2, 0, 0, 1);

  /// Passport stamp press-and-ink reveal (slight overshoot).
  static const stampReveal = Duration(milliseconds: 280);
  static const stampRevealCurve = Cubic(0.34, 1.56, 0.64, 1);
}
