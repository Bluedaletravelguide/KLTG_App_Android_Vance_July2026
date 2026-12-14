import 'package:flutter/material.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/features/shell/widgets/profile_avatar_button.dart';
import 'package:kltheguide/generated/l10n.dart';
import 'package:kltheguide/home_page_v2.dart';
import 'package:kltheguide/settings_page.dart';
import 'package:kltheguide/widgets/app_bar_more.dart';
import 'package:kltheguide/widgets/kl_logo.dart';

/// The top bar on the Home, Maps, E-Book and Passport tab roots: the logo
/// on the left; settings, the more menu and the profile avatar on the
/// right. Same look as the old main-screen AppBar, plus the avatar from
/// the design. (Explore keeps its own AppBar, as in its design.)
///
/// Use [ShellTopBar.sized] for `Scaffold.appBar`.
class ShellTopBar extends StatelessWidget {
  const ShellTopBar({super.key, this.onLogoTap});

  /// The bar wrapped in [PreferredSize] at the right height for [context].
  static PreferredSizeWidget sized(
    BuildContext context, {
    VoidCallback? onLogoTap,
  }) =>
      PreferredSize(
        preferredSize:
            Size.fromHeight(logoHeight(MediaQuery.sizeOf(context)) + 16),
        child: ShellTopBar(onLogoTap: onLogoTap),
      );

  /// Home: tapping the logo scrolls Home back to the top.
  final VoidCallback? onLogoTap;

  /// Logo height: 44 in landscape, 56 on narrow phones (<360), 64
  /// otherwise; the bar is the logo + 16.
  static double logoHeight(Size size) {
    if (size.width > size.height) return 44;
    return size.width < 360 ? 56 : 64;
  }

  @override
  Widget build(BuildContext context) {
    final palette = HomePalette.of(context);
    final logo = logoHeight(MediaQuery.sizeOf(context));

    return AppBar(
      backgroundColor: palette.background,
      surfaceTintColor: Colors.transparent,
      iconTheme: IconThemeData(color: palette.accent),
      elevation: 0,
      automaticallyImplyLeading: false,
      toolbarHeight: logo + 16,
      titleSpacing: AppSpacing.md,
      title: onLogoTap == null
          ? KlLogo(height: logo)
          : KlLogo(height: logo, onTap: onLogoTap, tapHint: 'Scroll to top'),
      actions: [
        IconButton(
          icon: const Icon(Icons.settings_outlined),
          color: palette.accent,
          tooltip: S.of(context).settings,
          // Outside the tabs, as before: over the bottom bar.
          onPressed: () => Navigator.of(context, rootNavigator: true).push(
            MaterialPageRoute(
              settings: const RouteSettings(name: '/settings'),
              builder: (_) => const SettingsPage(),
            ),
          ),
        ),
        AppBarMore(iconColor: palette.accent),
        const Padding(
          padding: EdgeInsets.only(left: AppSpacing.xs, right: AppSpacing.page),
          child: Center(child: ProfileAvatarButton()),
        ),
      ],
    );
  }
}
