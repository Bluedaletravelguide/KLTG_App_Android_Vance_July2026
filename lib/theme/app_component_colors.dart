import 'package:flutter/material.dart';
import 'package:kltheguide/constants/app_colors.dart';

/// Resolved colors for one [ActionCard] in the current brightness.
@immutable
class ActionCardColors {
  final Color background;
  final Color border;
  final Color icon;
  final Color iconCircle;
  final Color label;

  const ActionCardColors({
    required this.background,
    required this.border,
    required this.icon,
    required this.iconCircle,
    required this.label,
  });

  /// Light mode: pastel card, 1px tinted border, solid white icon circle.
  const ActionCardColors.light({
    required this.background,
    required this.border,
    required this.icon,
    required this.label,
  }) : iconCircle = AppColors.actionCardIconCircleLight;

  /// Dark mode: deep tinted card, 1px border, white 10% icon circle.
  const ActionCardColors.dark({
    required this.background,
    required this.border,
    required this.icon,
    required this.label,
  }) : iconCircle = AppColors.actionCardIconCircleDark;

  static ActionCardColors lerp(ActionCardColors a, ActionCardColors b, double t) =>
      ActionCardColors(
        background: Color.lerp(a.background, b.background, t)!,
        border: Color.lerp(a.border, b.border, t)!,
        icon: Color.lerp(a.icon, b.icon, t)!,
        iconCircle: Color.lerp(a.iconCircle, b.iconCircle, t)!,
        label: Color.lerp(a.label, b.label, t)!,
      );
}

/// Component colors that [ThemeData] has no built-in slot for. Read with
/// `Theme.of(context).extension<AppComponentColors>()!`.
@immutable
class AppComponentColors extends ThemeExtension<AppComponentColors> {
  /// 1px line above the bottom navigation bar; null = no border.
  final Color? navTopBorder;

  /// 1px line under the Home AppBar once the page is scrolled.
  final Color appBarDivider;

  /// Home "Get the Guidebook" chip; [guidebookChipBorder] null = no border.
  final Color guidebookChipBackground;
  final Color guidebookChipForeground;
  final Color? guidebookChipBorder;

  // Home banner carousel.
  final Color bannerDotActive;
  final Color bannerDotInactive;
  final Color bannerPlaceholder;

  // Quick Access.
  final ActionCardColors myTrip;
  final ActionCardColors saved;
  final ActionCardColors tools;
  final ActionCardColors alerts;

  // Stay Connected.
  final ActionCardColors instagram;
  final ActionCardColors whatsapp;
  final ActionCardColors support;

  // Travel Tools.
  final ActionCardColors currencyTool;
  final ActionCardColors phrasebookTool;
  final ActionCardColors safetyTool;

  // About Us: Find Us cards (Instagram reuses [instagram]) and App Version.
  final ActionCardColors facebook;
  final ActionCardColors tiktok;
  final ActionCardColors website;
  final ActionCardColors appVersion;

  const AppComponentColors({
    required this.navTopBorder,
    required this.appBarDivider,
    required this.guidebookChipBackground,
    required this.guidebookChipForeground,
    required this.guidebookChipBorder,
    required this.bannerDotActive,
    required this.bannerDotInactive,
    required this.bannerPlaceholder,
    required this.myTrip,
    required this.saved,
    required this.tools,
    required this.alerts,
    required this.instagram,
    required this.whatsapp,
    required this.support,
    required this.currencyTool,
    required this.phrasebookTool,
    required this.safetyTool,
    required this.facebook,
    required this.tiktok,
    required this.website,
    required this.appVersion,
  });

  static const AppComponentColors light = AppComponentColors(
    navTopBorder: null,
    appBarDivider: AppColors.appBarDividerLight,
    guidebookChipBackground: AppColors.guidebookChipBackground,
    guidebookChipForeground: AppColors.guidebookChipForeground,
    guidebookChipBorder: null,
    bannerDotActive: AppColors.bannerDotActiveLight,
    bannerDotInactive: AppColors.bannerDotInactiveLight,
    bannerPlaceholder: AppColors.bannerPlaceholderLight,
    myTrip: ActionCardColors.light(
      background: AppColors.myTripBackground,
      border: AppColors.myTripBorder,
      icon: AppColors.myTripIcon,
      label: AppColors.myTripLabel,
    ),
    saved: ActionCardColors.light(
      background: AppColors.savedBackground,
      border: AppColors.savedBorder,
      icon: AppColors.savedIcon,
      label: AppColors.savedLabel,
    ),
    tools: ActionCardColors.light(
      background: AppColors.toolsBackground,
      border: AppColors.toolsBorder,
      icon: AppColors.toolsIcon,
      label: AppColors.toolsLabel,
    ),
    alerts: ActionCardColors.light(
      background: AppColors.alertsBackground,
      border: AppColors.alertsBorder,
      icon: AppColors.alertsIcon,
      label: AppColors.alertsLabel,
    ),
    instagram: ActionCardColors.light(
      background: AppColors.instagramBackground,
      border: AppColors.instagramBorder,
      icon: AppColors.instagramIcon,
      label: AppColors.instagramLabel,
    ),
    whatsapp: ActionCardColors.light(
      background: AppColors.whatsappBackground,
      border: AppColors.whatsappBorder,
      icon: AppColors.whatsappIcon,
      label: AppColors.whatsappLabel,
    ),
    support: ActionCardColors.light(
      background: AppColors.supportBackground,
      border: AppColors.supportBorder,
      icon: AppColors.supportIcon,
      label: AppColors.supportLabel,
    ),
    currencyTool: ActionCardColors.light(
      background: AppColors.currencyToolBackground,
      border: AppColors.currencyToolBorder,
      icon: AppColors.currencyToolIcon,
      label: AppColors.currencyToolLabel,
    ),
    phrasebookTool: ActionCardColors.light(
      background: AppColors.phrasebookToolBackground,
      border: AppColors.phrasebookToolBorder,
      icon: AppColors.phrasebookToolIcon,
      label: AppColors.phrasebookToolLabel,
    ),
    safetyTool: ActionCardColors.light(
      background: AppColors.safetyToolBackground,
      border: AppColors.safetyToolBorder,
      icon: AppColors.safetyToolIcon,
      label: AppColors.safetyToolLabel,
    ),
    facebook: ActionCardColors.light(
      background: AppColors.actionCardBackgroundLight,
      border: AppColors.actionCardBorderLight,
      icon: AppColors.facebookIcon,
      label: AppColors.actionCardLabelLight,
    ),
    tiktok: ActionCardColors.light(
      background: AppColors.actionCardBackgroundLight,
      border: AppColors.actionCardBorderLight,
      icon: AppColors.tiktokIcon,
      label: AppColors.actionCardLabelLight,
    ),
    website: ActionCardColors.light(
      background: AppColors.actionCardBackgroundLight,
      border: AppColors.actionCardBorderLight,
      icon: AppColors.websiteIcon,
      label: AppColors.actionCardLabelLight,
    ),
    appVersion: ActionCardColors.light(
      background: AppColors.actionCardBackgroundLight,
      border: AppColors.actionCardBorderLight,
      icon: AppColors.appVersionIcon,
      label: AppColors.actionCardLabelLight,
    ),
  );

  static const AppComponentColors dark = AppComponentColors(
    navTopBorder: AppColors.navBorderDark,
    appBarDivider: AppColors.appBarDividerDark,
    guidebookChipBackground: AppColors.guidebookChipBackground,
    guidebookChipForeground: AppColors.guidebookChipForeground,
    guidebookChipBorder: AppColors.guidebookChipBorderDark,
    bannerDotActive: AppColors.bannerDotActiveDark,
    bannerDotInactive: AppColors.bannerDotInactiveDark,
    bannerPlaceholder: AppColors.bannerPlaceholderDark,
    myTrip: ActionCardColors.dark(
      background: AppColors.myTripBackgroundDark,
      border: AppColors.myTripBorderDark,
      icon: AppColors.myTripIconDark,
      label: AppColors.myTripLabelDark,
    ),
    saved: ActionCardColors.dark(
      background: AppColors.savedBackgroundDark,
      border: AppColors.savedBorderDark,
      icon: AppColors.savedIconDark,
      label: AppColors.savedLabelDark,
    ),
    tools: ActionCardColors.dark(
      background: AppColors.toolsBackgroundDark,
      border: AppColors.toolsBorderDark,
      icon: AppColors.toolsIconDark,
      label: AppColors.toolsLabelDark,
    ),
    alerts: ActionCardColors.dark(
      background: AppColors.alertsBackgroundDark,
      border: AppColors.alertsBorderDark,
      icon: AppColors.alertsIconDark,
      label: AppColors.alertsLabelDark,
    ),
    instagram: ActionCardColors.dark(
      background: AppColors.instagramBackgroundDark,
      border: AppColors.instagramBorderDark,
      icon: AppColors.instagramIconDark,
      label: AppColors.instagramLabelDark,
    ),
    whatsapp: ActionCardColors.dark(
      background: AppColors.whatsappBackgroundDark,
      border: AppColors.whatsappBorderDark,
      icon: AppColors.whatsappIconDark,
      label: AppColors.whatsappLabelDark,
    ),
    support: ActionCardColors.dark(
      background: AppColors.supportBackgroundDark,
      border: AppColors.supportBorderDark,
      icon: AppColors.supportIconDark,
      label: AppColors.supportLabelDark,
    ),
    currencyTool: ActionCardColors.dark(
      background: AppColors.currencyToolBackgroundDark,
      border: AppColors.currencyToolBorderDark,
      icon: AppColors.currencyToolIconDark,
      label: AppColors.currencyToolLabelDark,
    ),
    phrasebookTool: ActionCardColors.dark(
      background: AppColors.phrasebookToolBackgroundDark,
      border: AppColors.phrasebookToolBorderDark,
      icon: AppColors.phrasebookToolIconDark,
      label: AppColors.phrasebookToolLabelDark,
    ),
    safetyTool: ActionCardColors.dark(
      background: AppColors.safetyToolBackgroundDark,
      border: AppColors.safetyToolBorderDark,
      icon: AppColors.safetyToolIconDark,
      label: AppColors.safetyToolLabelDark,
    ),
    facebook: ActionCardColors.dark(
      background: AppColors.actionCardBackgroundDark,
      border: AppColors.actionCardBorderDark,
      icon: AppColors.facebookIconDark,
      label: AppColors.actionCardLabelDark,
    ),
    tiktok: ActionCardColors.dark(
      background: AppColors.actionCardBackgroundDark,
      border: AppColors.actionCardBorderDark,
      icon: AppColors.tiktokIconDark,
      label: AppColors.actionCardLabelDark,
    ),
    website: ActionCardColors.dark(
      background: AppColors.actionCardBackgroundDark,
      border: AppColors.actionCardBorderDark,
      icon: AppColors.websiteIconDark,
      label: AppColors.actionCardLabelDark,
    ),
    appVersion: ActionCardColors.dark(
      background: AppColors.actionCardBackgroundDark,
      border: AppColors.actionCardBorderDark,
      icon: AppColors.appVersionIconDark,
      label: AppColors.actionCardLabelDark,
    ),
  );

  @override
  AppComponentColors copyWith({
    Color? navTopBorder,
    Color? appBarDivider,
    Color? guidebookChipBackground,
    Color? guidebookChipForeground,
    Color? guidebookChipBorder,
    Color? bannerDotActive,
    Color? bannerDotInactive,
    Color? bannerPlaceholder,
    ActionCardColors? myTrip,
    ActionCardColors? saved,
    ActionCardColors? tools,
    ActionCardColors? alerts,
    ActionCardColors? instagram,
    ActionCardColors? whatsapp,
    ActionCardColors? support,
    ActionCardColors? currencyTool,
    ActionCardColors? phrasebookTool,
    ActionCardColors? safetyTool,
    ActionCardColors? facebook,
    ActionCardColors? tiktok,
    ActionCardColors? website,
    ActionCardColors? appVersion,
  }) =>
      AppComponentColors(
        navTopBorder: navTopBorder ?? this.navTopBorder,
        appBarDivider: appBarDivider ?? this.appBarDivider,
        guidebookChipBackground:
            guidebookChipBackground ?? this.guidebookChipBackground,
        guidebookChipForeground:
            guidebookChipForeground ?? this.guidebookChipForeground,
        guidebookChipBorder: guidebookChipBorder ?? this.guidebookChipBorder,
        bannerDotActive: bannerDotActive ?? this.bannerDotActive,
        bannerDotInactive: bannerDotInactive ?? this.bannerDotInactive,
        bannerPlaceholder: bannerPlaceholder ?? this.bannerPlaceholder,
        myTrip: myTrip ?? this.myTrip,
        saved: saved ?? this.saved,
        tools: tools ?? this.tools,
        alerts: alerts ?? this.alerts,
        instagram: instagram ?? this.instagram,
        whatsapp: whatsapp ?? this.whatsapp,
        support: support ?? this.support,
        currencyTool: currencyTool ?? this.currencyTool,
        phrasebookTool: phrasebookTool ?? this.phrasebookTool,
        safetyTool: safetyTool ?? this.safetyTool,
        facebook: facebook ?? this.facebook,
        tiktok: tiktok ?? this.tiktok,
        website: website ?? this.website,
        appVersion: appVersion ?? this.appVersion,
      );

  @override
  AppComponentColors lerp(AppComponentColors? other, double t) {
    if (other == null) return this;
    return AppComponentColors(
      navTopBorder: Color.lerp(navTopBorder, other.navTopBorder, t),
      appBarDivider: Color.lerp(appBarDivider, other.appBarDivider, t)!,
      guidebookChipBackground: Color.lerp(
          guidebookChipBackground, other.guidebookChipBackground, t)!,
      guidebookChipForeground: Color.lerp(
          guidebookChipForeground, other.guidebookChipForeground, t)!,
      guidebookChipBorder:
          Color.lerp(guidebookChipBorder, other.guidebookChipBorder, t),
      bannerDotActive: Color.lerp(bannerDotActive, other.bannerDotActive, t)!,
      bannerDotInactive:
          Color.lerp(bannerDotInactive, other.bannerDotInactive, t)!,
      bannerPlaceholder:
          Color.lerp(bannerPlaceholder, other.bannerPlaceholder, t)!,
      myTrip: ActionCardColors.lerp(myTrip, other.myTrip, t),
      saved: ActionCardColors.lerp(saved, other.saved, t),
      tools: ActionCardColors.lerp(tools, other.tools, t),
      alerts: ActionCardColors.lerp(alerts, other.alerts, t),
      instagram: ActionCardColors.lerp(instagram, other.instagram, t),
      whatsapp: ActionCardColors.lerp(whatsapp, other.whatsapp, t),
      support: ActionCardColors.lerp(support, other.support, t),
      currencyTool:
          ActionCardColors.lerp(currencyTool, other.currencyTool, t),
      phrasebookTool:
          ActionCardColors.lerp(phrasebookTool, other.phrasebookTool, t),
      safetyTool: ActionCardColors.lerp(safetyTool, other.safetyTool, t),
      facebook: ActionCardColors.lerp(facebook, other.facebook, t),
      tiktok: ActionCardColors.lerp(tiktok, other.tiktok, t),
      website: ActionCardColors.lerp(website, other.website, t),
      appVersion: ActionCardColors.lerp(appVersion, other.appVersion, t),
    );
  }
}
