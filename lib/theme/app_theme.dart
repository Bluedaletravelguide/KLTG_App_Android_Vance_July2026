import 'package:flutter/material.dart';
import 'package:kltheguide/constants/app_colors.dart';
import 'app_component_colors.dart';
import 'color_schemes.g.dart';

class AppTheme {
  static ThemeData get light => _build(
        colorScheme: lightColorScheme.copyWith(
          primary: AppColors.brandAccent,
          onPrimary: AppColors.onBrandAccent,
        ),
        page: AppColors.pageBackgroundLight,
        surface: AppColors.surfaceLight,
        nav: const _NavColors(
          background: AppColors.navBackgroundLight,
          indicator: AppColors.navIndicatorLight,
          selectedIcon: AppColors.navSelectedIconLight,
          selectedLabel: AppColors.navSelectedLabelLight,
          unselected: AppColors.navUnselectedLight,
        ),
        components: AppComponentColors.light,
        roundedElevatedButtons: true,
      );

  static ThemeData get dark => _build(
        colorScheme: darkColorScheme,
        page: AppColors.pageBackgroundDark,
        surface: AppColors.surfaceDark,
        nav: const _NavColors(
          background: AppColors.navBackgroundDark,
          indicator: AppColors.navIndicatorDark,
          selectedIcon: AppColors.navSelectedIconDark,
          selectedLabel: AppColors.navSelectedLabelDark,
          unselected: AppColors.navUnselectedDark,
        ),
        components: AppComponentColors.dark,
        roundedElevatedButtons: false,
      );

  static ThemeData _build({
    required ColorScheme colorScheme,
    required Color page,
    required Color surface,
    required _NavColors nav,
    required AppComponentColors components,
    // Only the light theme ever had this button shape; dark keeps defaults.
    required bool roundedElevatedButtons,
  }) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: page,
      extensions: [components],
      cardTheme:
          CardThemeData(color: surface, surfaceTintColor: Colors.transparent),

      // Bottom navigation: colors live here, not in main.dart.
      navigationBarTheme: NavigationBarThemeData(
        elevation: 0,
        backgroundColor: nav.background,
        surfaceTintColor: Colors.transparent,
        indicatorColor: nav.indicator,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? nav.selectedIcon
                : nav.unselected,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? nav.selectedLabel : nav.unselected,
          );
        }),
      ),

      // AppBar blends into the page: same background, no shadow, and no
      // Material 3 tint/elevation when content scrolls underneath.
      appBarTheme: AppBarTheme(
        backgroundColor: page,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
      ),

      elevatedButtonTheme: roundedElevatedButtons
          ? ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            )
          : null,
    );
  }
}

class _NavColors {
  final Color background;
  final Color indicator;
  final Color selectedIcon;
  final Color selectedLabel;
  final Color unselected;

  const _NavColors({
    required this.background,
    required this.indicator,
    required this.selectedIcon,
    required this.selectedLabel,
    required this.unselected,
  });
}
