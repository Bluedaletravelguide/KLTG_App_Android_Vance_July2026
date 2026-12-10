import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_text_styles.dart';

abstract final class AppTheme {
  static final ThemeData light = _build(AppColors.light, AppExtraColors.light);
  static final ThemeData dark = _build(AppColors.dark, AppExtraColors.dark);

  static ThemeData _build(ColorScheme c, AppExtraColors extra) {
    final text = AppTextStyles.textTheme.apply(
      bodyColor: c.onSurface,
      displayColor: c.onSurface,
    );
    const pill = StadiumBorder();
    const buttonSize = Size(64, AppSpacing.minTouch);
    const buttonPadding = EdgeInsets.symmetric(horizontal: AppSpacing.section);

    return ThemeData(
      useMaterial3: true,
      colorScheme: c,
      textTheme: text,
      fontFamily: AppFonts.sans,
      scaffoldBackgroundColor: c.surface,
      extensions: [extra],

      appBarTheme: AppBarTheme(
        backgroundColor: c.surface,
        foregroundColor: c.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
      ),

      // Navy pill button ("Start exploring")
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: pill,
          minimumSize: buttonSize,
          padding: buttonPadding,
          textStyle: text.labelLarge,
        ),
      ),

      // White pill with outline ("Explore as guest")
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: pill,
          minimumSize: buttonSize,
          padding: buttonPadding,
          foregroundColor: c.primary,
          side: BorderSide(color: c.outlineVariant),
          textStyle: text.labelLarge,
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: pill,
          minimumSize: buttonSize,
          textStyle: text.labelLarge,
        ),
      ),

      cardTheme: CardThemeData(
        color: c.surfaceContainerLowest,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        // Stitch uses a soft shadow, not a border. For the exact shadow on
        // custom cards use BoxDecoration(boxShadow: AppShadows.card).
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
      ),

      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surfaceContainerLowest,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
        ),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: c.surfaceContainerLowest,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.xxl)),
      ),

      // Filter chips ("All Places" selected = navy, others = white)
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        showCheckmark: false,
        side: BorderSide(color: c.outlineVariant),
        color: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.primary : c.surfaceContainerLowest,
        ),
        labelStyle: text.labelLarge?.copyWith(color: c.onSurface),
        secondaryLabelStyle: text.labelLarge?.copyWith(color: c.onPrimary),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surfaceContainerLowest,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: c.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: c.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: c.primary, width: 2),
        ),
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.surfaceContainerLowest,
        indicatorColor: c.primaryContainer,
        labelTextStyle: WidgetStatePropertyAll(text.labelMedium),
      ),

      dividerTheme: DividerThemeData(color: c.outlineVariant, thickness: 1, space: 1),
    );
  }

  /// Orange call-to-action button ("Check in +50 pts", "Begin your KL journey").
  /// Text on orange is deep ink #191C1F (Stitch contrast rule).
  /// Usage: FilledButton(style: AppTheme.accentButton(context), ...)
  static ButtonStyle accentButton(BuildContext context) {
    final extra = context.extraColors;
    return FilledButton.styleFrom(
      backgroundColor: extra.accent,
      foregroundColor: extra.onAccent,
    );
  }
}

/// Shortcuts: context.colors.primary, context.text.titleLarge,
/// context.extraColors.success
extension ThemeContextX on BuildContext {
  /// The T02 colour tokens for the current brightness. Use these (not
  /// [colors]) until [AppTheme] replaces the old `lib/theme/app_theme.dart`
  /// in `MaterialApp`: [colors] still returns the old theme's scheme.
  ColorScheme get tokenColors => Theme.of(this).brightness == Brightness.dark
      ? AppColors.dark
      : AppColors.light;

  /// T02 extra colours (success, accent) for the current brightness. Safe
  /// before [AppTheme] is installed, unlike [extraColors].
  AppExtraColors get tokenExtraColors =>
      Theme.of(this).brightness == Brightness.dark
          ? AppExtraColors.dark
          : AppExtraColors.light;

  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;
  AppExtraColors get extraColors => Theme.of(this).extension<AppExtraColors>()!;
}
