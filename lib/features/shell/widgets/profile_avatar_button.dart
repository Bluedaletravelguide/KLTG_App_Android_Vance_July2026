import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/data/models/member.dart';
import 'package:kltheguide/features/auth/auth_debug_page.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';
import 'package:kltheguide/features/profile/profile_page.dart';
import 'package:provider/provider.dart';

/// The round profile button at the top right (design: 44px, 2px light
/// ring, soft shadow).
///
/// * Guest: a person placeholder; opens the sign-in prompt.
/// * Signed in: the member's picture, or their initials; opens the profile.
class ProfileAvatarButton extends StatelessWidget {
  const ProfileAvatarButton({super.key});

  static const double size = AppSpacing.minTouch; // 44

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final member = auth.isAuthenticated ? auth.member : null;
    final c = context.tokenColors;

    return Semantics(
      button: true,
      label: auth.isAuthenticated ? 'Open profile' : 'Sign in',
      excludeSemantics: true,
      child: Material(
        type: MaterialType.circle,
        color: c.primaryContainer,
        elevation: 1,
        shadowColor: c.shadow.withValues(alpha: 0.3),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => auth.isAuthenticated
              ? _openProfile(context)
              : _openSignIn(context),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: c.brightness == Brightness.dark
                    ? c.surfaceContainerLow
                    : c.surfaceContainerLowest,
                width: 2,
              ),
            ),
            child: ClipOval(child: _content(context, member)),
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, Member? member) {
    final c = context.tokenColors;
    final placeholder = member == null || member.initials.isEmpty
        ? Icon(Icons.person_outline, size: 22, color: c.onPrimaryContainer)
        : Text(
            member.initials,
            style: AppTextStyles.textTheme.labelLarge
                ?.copyWith(color: c.onPrimaryContainer),
          );
    final picture = member?.picture ?? '';
    if (picture.isEmpty) return Center(child: placeholder);
    return CachedNetworkImage(
      imageUrl: picture,
      fit: BoxFit.cover,
      placeholder: (_, __) => Center(child: placeholder),
      errorWidget: (_, __, ___) => Center(child: placeholder),
    );
  }

  /// Profile and sign-in are outside the tabs: pushed on the root navigator,
  /// over the bottom bar.
  void _openProfile(BuildContext context) {
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(
        settings: const RouteSettings(name: ProfilePage.routeName),
        builder: (_) => const ProfilePage(),
      ),
    );
  }

  /// TEMPORARY until the real sign-in screen exists: the auth debug page in
  /// debug builds; release builds only get a message.
  void _openSignIn(BuildContext context) {
    if (kDebugMode) {
      Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute(
          settings: const RouteSettings(name: '/auth-debug'),
          builder: (_) => const AuthDebugPage(),
        ),
      );
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Sign-in is coming soon.')),
      );
  }
}
