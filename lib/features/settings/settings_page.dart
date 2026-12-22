import 'package:flutter/material.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';
import 'package:kltheguide/features/profile/widgets/profile_widgets.dart';
import 'package:kltheguide/features/settings/delete_account_page.dart';
import 'package:kltheguide/features/settings/settings_view_model.dart';
import 'package:kltheguide/generated/l10n.dart';
import 'package:kltheguide/l10n/app_languages.dart';
import 'package:kltheguide/language_selection_page.dart';
import 'package:provider/provider.dart';

/// Settings, opened from the Profile's "Settings" row (guests too):
/// language, privacy (UMP ad consent), push notifications, promotional
/// popups, and "Delete account" (members only). Dark mode is
/// on the Profile page.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  static const routeName = '/settings';

  /// In the current tab: the bottom bar stays.
  static Route<void> route() => MaterialPageRoute(
        settings: const RouteSettings(name: routeName),
        builder: (_) => const SettingsPage(),
      );

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) =>
          SettingsViewModel(settings: context.read())..load(),
      child: const _SettingsView(),
    );
  }
}

class _SettingsView extends StatelessWidget {
  const _SettingsView();

  Future<void> _privacy(BuildContext context) async {
    final s = S.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final shown = await context.read<SettingsViewModel>().showPrivacyOptions();
    if (!shown) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(s.profilePrivacyNotNeeded),
        ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.tokenColors;
    final vm = context.watch<SettingsViewModel>();
    final isMember =
        context.select<AuthViewModel, bool>((auth) => auth.isAuthenticated);
    final language =
        languageForCode(Localizations.localeOf(context).languageCode);

    Widget switchRow({
      required IconData icon,
      required String title,
      required String subtitle,
      required bool value,
      required ValueChanged<bool> onChanged,
    }) =>
        ProfileListRow(
          icon: icon,
          title: title,
          subtitle: subtitle,
          onTap: vm.loaded ? () => onChanged(!value) : null,
          trailing: Switch(
            value: value,
            onChanged: vm.loaded ? onChanged : null,
          ),
        );

    return Scaffold(
      backgroundColor: c.surface,
      body: SafeArea(
        child: Column(
          children: [
            ProfileTopBar(title: s.settings),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(AppSpacing.page,
                    AppSpacing.lg, AppSpacing.page, AppSpacing.section),
                children: [
                  ProfileListCard(children: [
                    ProfileListRow(
                      icon: Icons.language,
                      title: s.language,
                      subtitle: '${language.flag}  ${language.nativeName}',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const LanguageSelectionPage()),
                      ),
                    ),
                    ProfileListRow(
                      icon: Icons.privacy_tip_outlined,
                      title: s.profilePrivacy,
                      subtitle: s.profilePrivacyHint,
                      onTap: () => _privacy(context),
                    ),
                    switchRow(
                      icon: Icons.campaign_outlined,
                      title: s.pushNotification,
                      subtitle: s.getAlertForNew,
                      value: vm.pushNotifications,
                      onChanged: vm.setPushNotifications,
                    ),
                    // Still read at launch (promo / e-book popups): without
                    // this switch, popups turned off could not come back.
                    switchRow(
                      icon: Icons.notifications_outlined,
                      title: s.promotionalPopups,
                      subtitle: s.showAdsAndVoucher,
                      value: vm.promoPopups,
                      onChanged: vm.setPromoPopups,
                    ),
                  ]),
                  if (isMember) ...[
                    const SizedBox(height: AppSpacing.xl),
                    ProfileListCard(children: [
                      ProfileListRow(
                        icon: Icons.person_remove_outlined,
                        iconColor: c.error,
                        title: s.profileDeleteAccount,
                        onTap: () => Navigator.of(context)
                            .push(DeleteAccountPage.route()),
                      ),
                    ]),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
