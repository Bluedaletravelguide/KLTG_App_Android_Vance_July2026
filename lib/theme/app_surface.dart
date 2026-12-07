import 'package:flutter/material.dart';
import 'package:kltheguide/constants/app_colors.dart';

/// Shared look for cards, small cards and secondary buttons:
/// light mode = white + soft shadow (optional 1px outline),
/// dark mode  = dark surface + 1px outline, no shadow.
///
/// Outlines are painted on top of the content (never as padding), so
/// switching a widget to this style doesn't move anything by a pixel.
class AppSurface {
  AppSurface._();

  static bool _isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color color(BuildContext context) =>
      _isDark(context) ? AppColors.surfaceDark : AppColors.surfaceLight;

  /// Light-mode shadow; null in dark mode.
  static List<BoxShadow>? shadow(BuildContext context) => _isDark(context)
      ? null
      : const [
          BoxShadow(
            color: AppColors.surfaceShadow,
            blurRadius: 12,
            offset: Offset(0, 3),
          ),
        ];

  /// Outline color, or null for none. [lightBorder] is only used in light
  /// mode; dark mode always gets the dark outline.
  static Color? borderColor(BuildContext context, {Color? lightBorder}) =>
      _isDark(context) ? AppColors.surfaceBorderDark : lightBorder;

  /// Background + shadow, for a Container's `decoration`.
  static BoxDecoration decoration(
    BuildContext context, {
    BorderRadiusGeometry? borderRadius,
    BoxShape shape = BoxShape.rectangle,
    List<BoxShadow>? shadowOverride,
  }) =>
      BoxDecoration(
        color: color(context),
        borderRadius: borderRadius,
        shape: shape,
        boxShadow: shadowOverride ?? shadow(context),
      );

  /// Outline only, for a Container's `foregroundDecoration`. Null when
  /// there's no outline to draw.
  static BoxDecoration? outline(
    BuildContext context, {
    BorderRadiusGeometry? borderRadius,
    BoxShape shape = BoxShape.rectangle,
    Color? lightBorder,
  }) {
    final c = borderColor(context, lightBorder: lightBorder);
    if (c == null) return null;
    return BoxDecoration(
      borderRadius: borderRadius,
      shape: shape,
      border: Border.all(color: c, width: 1),
    );
  }
}

/// Tappable surface: [AppSurface] look on a [Material] so InkWell ripples
/// show. Use with a rounded rectangle ([borderRadius]) or a circle.
class AppSurfaceCard extends StatelessWidget {
  final Widget child;
  final BorderRadius borderRadius;
  final bool circle;
  final Color? lightBorder;
  final Clip clipBehavior;

  const AppSurfaceCard({
    super.key,
    required this.child,
    this.borderRadius = BorderRadius.zero,
    this.circle = false,
    this.lightBorder,
    this.clipBehavior = Clip.none,
  });

  @override
  Widget build(BuildContext context) {
    final border = AppSurface.borderColor(context, lightBorder: lightBorder);
    final side =
        border == null ? BorderSide.none : BorderSide(color: border, width: 1);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: circle ? null : borderRadius,
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
        boxShadow: AppSurface.shadow(context),
      ),
      child: Material(
        color: AppSurface.color(context),
        // The side is stroked on the shape, so it adds no size or padding.
        shape: circle
            ? CircleBorder(side: side)
            : RoundedRectangleBorder(borderRadius: borderRadius, side: side),
        clipBehavior: clipBehavior,
        child: child,
      ),
    );
  }
}
