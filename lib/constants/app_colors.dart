import 'package:flutter/material.dart';

/// Every app color lives here. Widgets read these through [HomePalette],
/// [AppTheme] or the helpers in `theme/app_surface.dart` instead of
/// hardcoding values.
class AppColors {
  AppColors._();

  // ---------------------------------------------------------------- Brand
  /// Brand accent: "Read more", primary buttons, selected nav item. It is
  /// the light-mode accent of the default (Blue) preset in Settings.
  static const Color brandAccent = Color(0xFF2E2B70);
  static const Color onBrandAccent = Color(0xFFFFFFFF);

  /// Accent presets (Settings > Appearance). Blue is the brand default.
  static const Color brandAccentDarkMode = Color(0xFF1A4FA0); // Blue, dark
  static const Color accentCoralLight = Color(0xFFE07856);
  static const Color accentCoralDark = Color(0xFFE8836F);
  static const Color accentGreenLight = Color(0xFF3F9D63);
  static const Color accentGreenDark = Color(0xFF6BC28A);
  static const Color accentPurpleLight = Color(0xFF8B5FBF);
  static const Color accentPurpleDark = Color(0xFFAB85D9);
  static const Color accentTealLight = Color(0xFF2E9C9C);
  static const Color accentTealDark = Color(0xFF5DC2C2);

  // ------------------------------------------------------- Page / surfaces
  /// Scaffold + AppBar background on every page.
  static const Color pageBackgroundLight = Color(0xFFCCDFF5);
  static const Color pageBackgroundDark = Color(0xFF12141C);

  /// Cards, small cards and secondary buttons.
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF1C1F2A);

  /// Light-mode shadow under cards and secondary buttons.
  static const Color surfaceShadow = Color(0x141B2A41);

  /// Dark-mode outline on cards and secondary buttons (they have no shadow).
  static const Color surfaceBorderDark = Color(0xFF2A3644);

  // ------------------------------------------------- Content listing cards
  /// 1px outline on listing-page ContentCards (light mode).
  static const Color contentCardBorderLight = Color(0xFFBCD2EE);
  static const Color contentCardTitleLight = Color(0xFF1B2A41); // dark navy
  static const Color contentCardTitleDark = Color(0xFFFFFFFF);
  static const Color numberBadgeBackground = Color(0x80000000); // black 50%
  static const Color numberBadgeText = Color(0xFFFFFFFF);

  // --------------------------------------------------------- Home AppBar
  /// 1px line under the Home AppBar once the page is scrolled.
  static const Color appBarDividerLight = Color(0xFFBCD2EE);
  static const Color appBarDividerDark = surfaceBorderDark; // #2A3644

  // ------------------------------------------- Home "Get the Guidebook" chip
  // Same navy in both modes; dark mode adds a 1px lavender border.
  static const Color guidebookChipBackground = brandAccent; // #2E2B70
  static const Color guidebookChipForeground = Color(0xFFFFFFFF);
  static const Color guidebookChipBorderDark = Color(0xFFA9A5F0);

  // ----------------------------------------------------- Bottom navigation
  // Light: brand-navy bar, white pill behind the selected icon, no border.
  static const Color navBackgroundLight = brandAccent; // #2E2B70
  static const Color navIndicatorLight = Color(0xFFFFFFFF);
  static const Color navSelectedIconLight = brandAccent; // #2E2B70
  static const Color navSelectedLabelLight = Color(0xFFFFFFFF);
  static const Color navUnselectedLight = Color(0xFFB9B7E0);

  // Dark: brand-navy pill with a white icon, lavender label, 1px top border.
  static const Color navBackgroundDark = Color(0xFF171A23);
  static const Color navBorderDark = surfaceBorderDark; // #2A3644
  static const Color navIndicatorDark = brandAccent; // #2E2B70
  static const Color navSelectedIconDark = Color(0xFFFFFFFF);
  static const Color navSelectedLabelDark = Color(0xFFA9A5F0);
  static const Color navUnselectedDark = Color(0xFF9CA3AF);

  // ------------------------------------------------- Action cards (shared)
  // Home's Quick Access and Stay Connected cards share one blue card; only
  // the icon color differs per card.
  static const Color actionCardBackgroundLight = Color(0xFF2F5FC4);
  /// Light mode has no visible border.
  static const Color actionCardBorderLight = Color(0x00000000);
  static const Color actionCardLabelLight = Color(0xFFFFFFFF);

  static const Color actionCardBackgroundDark = Color(0xFF1E3466);
  static const Color actionCardBorderDark = Color(0xFF2F4A85);
  static const Color actionCardLabelDark = Color(0xFFE5E7EB);

  // --------------------------------------------- Action cards, per card (light)
  // Home's Quick Access and Stay Connected rows. Background, border and
  // label use the shared blue card colors above; icons keep their own.

  // Quick Access (by function).
  static const Color myTripBackground = actionCardBackgroundLight;
  static const Color myTripBorder = actionCardBorderLight;
  static const Color myTripIcon = Color(0xFF0F9D7A);
  static const Color myTripLabel = actionCardLabelLight;

  static const Color savedBackground = actionCardBackgroundLight;
  static const Color savedBorder = actionCardBorderLight;
  static const Color savedIcon = Color(0xFFE04848);
  static const Color savedLabel = actionCardLabelLight;

  static const Color toolsBackground = actionCardBackgroundLight;
  static const Color toolsBorder = actionCardBorderLight;
  static const Color toolsIcon = Color(0xFF8B44D6);
  static const Color toolsLabel = actionCardLabelLight;

  static const Color alertsBackground = actionCardBackgroundLight;
  static const Color alertsBorder = actionCardBorderLight;
  static const Color alertsIcon = Color(0xFFE07E2A);
  static const Color alertsLabel = actionCardLabelLight;

  // Stay Connected (by brand).
  static const Color instagramBackground = actionCardBackgroundLight;
  static const Color instagramBorder = actionCardBorderLight;
  static const Color instagramIcon = Color(0xFFE4405F);
  static const Color instagramLabel = actionCardLabelLight;

  static const Color whatsappBackground = actionCardBackgroundLight;
  static const Color whatsappBorder = actionCardBorderLight;
  static const Color whatsappIcon = Color(0xFF1FAF54);
  static const Color whatsappLabel = actionCardLabelLight;

  static const Color supportBackground = actionCardBackgroundLight;
  static const Color supportBorder = actionCardBorderLight;
  static const Color supportIcon = brandAccent; // #2E2B70
  static const Color supportLabel = actionCardLabelLight;

  /// Icon circle behind every action-card icon (light mode).
  static const Color actionCardIconCircleLight = Color(0xFFFFFFFF);

  // ---------------------------------------------- Action cards, per card (dark)
  // Shared dark blue card with a 1px border; icons keep their own colors.

  // Quick Access (by function).
  static const Color myTripBackgroundDark = actionCardBackgroundDark;
  static const Color myTripBorderDark = actionCardBorderDark;
  static const Color myTripIconDark = Color(0xFF4FD1AE);
  static const Color myTripLabelDark = actionCardLabelDark;

  static const Color savedBackgroundDark = actionCardBackgroundDark;
  static const Color savedBorderDark = actionCardBorderDark;
  static const Color savedIconDark = Color(0xFFF27A7A);
  static const Color savedLabelDark = actionCardLabelDark;

  static const Color toolsBackgroundDark = actionCardBackgroundDark;
  static const Color toolsBorderDark = actionCardBorderDark;
  static const Color toolsIconDark = Color(0xFFB98AF0);
  static const Color toolsLabelDark = actionCardLabelDark;

  static const Color alertsBackgroundDark = actionCardBackgroundDark;
  static const Color alertsBorderDark = actionCardBorderDark;
  static const Color alertsIconDark = Color(0xFFF5A55A);
  static const Color alertsLabelDark = actionCardLabelDark;

  // Stay Connected (by brand).
  static const Color instagramBackgroundDark = actionCardBackgroundDark;
  static const Color instagramBorderDark = actionCardBorderDark;
  static const Color instagramIconDark = Color(0xFFF06292);
  static const Color instagramLabelDark = actionCardLabelDark;

  static const Color whatsappBackgroundDark = actionCardBackgroundDark;
  static const Color whatsappBorderDark = actionCardBorderDark;
  static const Color whatsappIconDark = Color(0xFF4ADE80);
  static const Color whatsappLabelDark = actionCardLabelDark;

  static const Color supportBackgroundDark = actionCardBackgroundDark;
  static const Color supportBorderDark = actionCardBorderDark;
  static const Color supportIconDark = Color(0xFFA9A5F0);
  static const Color supportLabelDark = actionCardLabelDark;

  /// Icon circle behind every action-card icon (dark mode): white at 10%.
  static const Color actionCardIconCircleDark = Color(0x1AFFFFFF);

  // ------------------------------------------------- Home banner carousel
  static const Color bannerDotActiveLight = brandAccent; // #2E2B70
  static const Color bannerDotInactiveLight = Color(0xFFBCD2EE);
  static const Color bannerDotActiveDark = Color(0xFFA9A5F0);
  static const Color bannerDotInactiveDark = surfaceBorderDark; // #2A3644

  /// Shown behind a banner image while it loads.
  static const Color bannerPlaceholderLight = Color(0xFFBCD2EE);
  static const Color bannerPlaceholderDark = surfaceDark; // #1C1F2A

  // ------------------------------------------------------------- Helpers
  static bool _isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color contentCardTitle(BuildContext context) =>
      _isDark(context) ? contentCardTitleDark : contentCardTitleLight;

  // ------------------------------------------------- Travel Tools cards
  // Same pastel style as Home's quick access cards.
  // Light.
  static const Color currencyToolBackground = Color(0xFFFDF3D7);
  static const Color currencyToolBorder = Color(0xFFF3DC9A);
  static const Color currencyToolIcon = Color(0xFFC9900B);
  static const Color currencyToolLabel = Color(0xFF7A5506);

  static const Color phrasebookToolBackground = Color(0xFFDDF3EC);
  static const Color phrasebookToolBorder = Color(0xFFB5E3D3);
  static const Color phrasebookToolIcon = Color(0xFF0F9D7A);
  static const Color phrasebookToolLabel = Color(0xFF0B5E4A);

  static const Color safetyToolBackground = Color(0xFFFDE6E6);
  static const Color safetyToolBorder = Color(0xFFF6C6C6);
  static const Color safetyToolIcon = Color(0xFFE04848);
  static const Color safetyToolLabel = Color(0xFF8E2424);

  // Dark.
  static const Color currencyToolBackgroundDark = Color(0xFF3A2E12);
  static const Color currencyToolBorderDark = Color(0xFF5C4A1E);
  static const Color currencyToolIconDark = Color(0xFFF2C14E);
  static const Color currencyToolLabelDark = Color(0xFFF8E3A8);

  static const Color phrasebookToolBackgroundDark = Color(0xFF12302A);
  static const Color phrasebookToolBorderDark = Color(0xFF1F4D43);
  static const Color phrasebookToolIconDark = Color(0xFF4FD1AE);
  static const Color phrasebookToolLabelDark = Color(0xFFA7F0DA);

  static const Color safetyToolBackgroundDark = Color(0xFF3A1A1D);
  static const Color safetyToolBorderDark = Color(0xFF5C2A2F);
  static const Color safetyToolIconDark = Color(0xFFF27A7A);
  static const Color safetyToolLabelDark = Color(0xFFF8C1C1);

  // ------------------------------------------- About Us: Find Us + version
  // Shared blue card (actionCard* colors above); only the icon differs.
  static const Color facebookIcon = Color(0xFF1877F2);
  static const Color facebookIconDark = Color(0xFF4C9AFF);
  static const Color tiktokIcon = Color(0xFF000000);
  static const Color tiktokIconDark = Color(0xFFFFFFFF);
  static const Color websiteIcon = brandAccent; // #2E2B70
  static const Color websiteIconDark = Color(0xFFA9A5F0);
  static const Color appVersionIcon = brandAccent; // #2E2B70
  static const Color appVersionIconDark = Color(0xFFA9A5F0);
}
