import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';
import 'package:provider/provider.dart';

/// PLACEHOLDER profile page, opened from the avatar when signed in. Shows
/// who is signed in and lets them sign out; the real profile comes later.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  static const routeName = '/profile';

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final member = auth.member;
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;

    // Signed out (here or because the session expired): nothing to show.
    if (!auth.isAuthenticated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // isCurrent: pop once, even if this frame built the page twice.
        if (context.mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
          Navigator.of(context).pop();
        }
      });
    }

    final initials = member?.initials ?? '';
    final picture = member?.picture ?? '';

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.page),
        children: [
          const SizedBox(height: AppSpacing.section),
          Center(
            child: CircleAvatar(
              radius: 44,
              backgroundColor: c.primaryContainer,
              foregroundImage:
                  picture.isEmpty ? null : CachedNetworkImageProvider(picture),
              child: initials.isEmpty
                  ? Icon(Icons.person_outline,
                      size: 40, color: c.onPrimaryContainer)
                  : Text(
                      initials,
                      style: text.headlineMedium
                          ?.copyWith(color: c.onPrimaryContainer),
                    ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            member?.displayName.isNotEmpty == true
                ? member!.displayName
                : 'KL Buddy member',
            textAlign: TextAlign.center,
            style: text.headlineMedium,
          ),
          if (member?.email.isNotEmpty == true) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              member!.email,
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: c.onSurfaceVariant),
            ),
          ],
          const SizedBox(height: AppSpacing.section),
          Text(
            'Your profile, trips and passport will appear here soon.',
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: c.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.section),
          Center(
            child: OutlinedButton.icon(
              onPressed: auth.isLoading ? null : auth.logout,
              icon: const Icon(Icons.logout),
              label: const Text('Sign out'),
            ),
          ),
        ],
      ),
    );
  }
}
