import 'package:cached_network_image/cached_network_image.dart';
import 'package:kltheguide/core/cache/app_image_cache.dart';
import 'package:flutter/material.dart';
import 'package:kltheguide/bookmarks_page.dart';
import 'package:kltheguide/core/config/brand_config.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/data/models/member.dart';
import 'package:kltheguide/features/auth/auth_flow.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';
import 'package:kltheguide/features/profile/edit_profile_page.dart';
import 'package:kltheguide/features/profile/profile_view_model.dart';
import 'package:kltheguide/features/profile/widgets/profile_widgets.dart';
import 'package:kltheguide/features/settings/settings_page.dart';
import 'package:kltheguide/features/trip/my_trip_page.dart';
import 'package:kltheguide/generated/l10n.dart';
import 'package:kltheguide/main.dart' show MyApp;
import 'package:provider/provider.dart';

/// Profile (design: docs/design/profile/18_profile.html), opened from the
/// avatar, inside the current tab so the bottom bar stays.
///
/// * Member: header card (opens Edit profile), Saved places and My Trip,
///   then Dark mode and Settings, and Log out.
/// * Guest: the sign-in card, then Dark mode and Settings.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  static const routeName = '/profile';

  static Route<void> route() => MaterialPageRoute(
        settings: const RouteSettings(name: routeName),
        builder: (_) => const ProfilePage(),
      );

  /// Opens the profile in the current tab's navigator.
  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(route());

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) =>
          ProfileViewModel(bookmarks: context.read())..load(),
      child: const _ProfileView(),
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.tokenColors;
    final auth = context.watch<AuthViewModel>();
    const gap = SizedBox(height: AppSpacing.xl); // gap-5

    final List<Widget> content;
    if (auth.isAuthenticated) {
      content = [
        _MemberCard(member: auth.member),
        gap,
        const _LinksCard(),
        gap,
        const _PreferencesCard(),
        gap,
        _LogoutButton(busy: auth.isLoading),
      ];
    } else if (auth.isGuest) {
      content = const [
        _GuestCard(),
        gap,
        _PreferencesCard(),
      ];
    } else {
      content = const [
        Padding(
          padding: EdgeInsets.all(AppSpacing.section),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }

    return Scaffold(
      backgroundColor: c.surface,
      body: SafeArea(
        child: Column(
          children: [
            ProfileTopBar(title: s.profileTitle),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(AppSpacing.page,
                    AppSpacing.lg, AppSpacing.page, AppSpacing.section + 8),
                children: content,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Opens Edit profile; "Profile updated" once saved.
Future<void> _editProfile(BuildContext context) async {
  final s = S.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final saved = await Navigator.of(context).push(EditProfilePage.route());
  if (saved == true) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(s.profileUpdated),
      ));
  }
}

/// Avatar, name, email and the "X pts · Y Stamps" chip; opens Edit profile.
class _MemberCard extends StatelessWidget {
  const _MemberCard({required this.member});

  /// Null when the launch check couldn't reach the server.
  final Member? member;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    final vm = context.read<ProfileViewModel>();
    final m = member;
    final name = m == null || m.displayName.isEmpty
        ? s.profileMemberFallback
        : m.displayName;
    final picture = m?.picture ?? '';
    final initials = m?.initials ?? '';
    final placeholder = initials.isEmpty
        ? Icon(Icons.person_outline, size: 28, color: c.onPrimaryContainer)
        : Text(initials,
            style: text.titleLarge?.copyWith(color: c.onPrimaryContainer));

    return Container(
      decoration: BoxDecoration(
        color: profileCardColor(c),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: AppShadows.card,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          onTap: () => _editProfile(context),
          child: Semantics(
            button: true,
            hint: s.profileEdit,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: c.primaryContainer,
                    foregroundImage: picture.isEmpty
                        ? null
                        : ResizeImage(
                            CachedNetworkImageProvider(picture,
                                cacheManager: AppImageCache.instance),
                            width: AppImageCache.coverCacheWidth(context,
                                width: 56, height: 56),
                          ),
                    child: placeholder,
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: text.headlineMedium),
                        if (m != null && m.email.isNotEmpty)
                          Text(
                            m.email,
                            style: text.bodyMedium
                                ?.copyWith(color: c.onSurfaceVariant),
                          ),
                        const SizedBox(height: AppSpacing.xs),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 2),
                          decoration: BoxDecoration(
                            color: BrandConfig.orange,
                            borderRadius:
                                BorderRadius.circular(AppRadius.full),
                          ),
                          child: Text(
                            s.profilePointsStamps(vm.points, vm.stamps),
                            style: AppTextStyles.monoMedium.copyWith(
                              fontSize: 12,
                              color: BrandConfig.onOrange,
                              fontFeatures: const [
                                FontFeature.tabularFigures()
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Guests: become a member. The button opens the Sign In screen.
class _GuestCard extends StatelessWidget {
  const _GuestCard();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: profileCardColor(c),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            s.guestPassportLabel.toUpperCase(),
            style: text.labelMedium?.copyWith(
                color: context.tokenExtraColors.accent, letterSpacing: 0.6),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(s.guestBecomeMember, style: text.headlineMedium),
          const SizedBox(height: AppSpacing.sm),
          Text(
            s.guestMemberPitch,
            style: text.bodyMedium?.copyWith(color: c.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.lg),
          // Opens the Sign In screen (Google, Apple, email).
          FilledButton(
            onPressed: () => showSignIn(context),
            style: FilledButton.styleFrom(
              backgroundColor: BrandConfig.navy,
              foregroundColor: BrandConfig.onNavy,
              minimumSize: const Size.fromHeight(48),
              shape: const StadiumBorder(),
              textStyle: text.labelLarge,
            ),
            child: Text(s.authSignInOrJoin, textAlign: TextAlign.center),
          ),
        ],
      ),
    );
  }
}

/// Saved places and My Trip.
class _LinksCard extends StatelessWidget {
  const _LinksCard();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final count = context.select<ProfileViewModel, int?>((vm) => vm.savedCount);
    // "Points history" comes with the Passport feature.
    return ProfileListCard(children: [
      ProfileListRow(
        icon: Icons.bookmark,
        title: s.profileSavedPlaces(count ?? 0),
        onTap: () async {
          final vm = context.read<ProfileViewModel>();
          await Navigator.of(context).push(MaterialPageRoute(
            settings: const RouteSettings(name: '/bookmarks'),
            builder: (_) => const BookmarkPage(),
          ));
          await vm.refreshSavedCount();
        },
      ),
      ProfileListRow(
        icon: Icons.luggage,
        title: s.profileMyTrip,
        onTap: () => MyTripPage.open(context),
      ),
    ]);
  }
}

/// Dark mode and Settings.
class _PreferencesCard extends StatelessWidget {
  const _PreferencesCard();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.tokenColors;
    final dark = c.brightness == Brightness.dark;

    void setDark(bool on) =>
        MyApp.setThemeMode(context, on ? ThemeMode.dark : ThemeMode.light);

    return ProfileListCard(children: [
      ProfileListRow(
        icon: Icons.dark_mode,
        title: s.profileDarkMode,
        onTap: () => setDark(!dark),
        trailing: Switch(value: dark, onChanged: setDark),
      ),
      ProfileListRow(
        icon: Icons.settings_outlined,
        iconColor: c.secondary,
        title: s.settings,
        onTap: () => Navigator.of(context).push(SettingsPage.route()),
      ),
    ]);
  }
}

class _LogoutButton extends StatelessWidget {
  const _LogoutButton({required this.busy});

  final bool busy;

  Future<void> _confirm(BuildContext context) async {
    final s = S.of(context);
    final auth = context.read<AuthViewModel>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.profileLogoutTitle),
        content: Text(s.profileLogoutBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(s.actionCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
                foregroundColor: context.tokenColors.error),
            child: Text(s.profileLogout),
          ),
        ],
      ),
    );
    if (confirmed == true) await auth.logout();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    return OutlinedButton.icon(
      onPressed: busy ? null : () => _confirm(context),
      icon: const Icon(Icons.logout, size: 20),
      label: Text(S.of(context).profileLogout),
      style: OutlinedButton.styleFrom(
        foregroundColor: c.error,
        side: BorderSide(color: c.error),
        minimumSize: const Size.fromHeight(48),
        shape: const StadiumBorder(),
        textStyle: AppTextStyles.textTheme.labelLarge,
      ),
    );
  }
}
