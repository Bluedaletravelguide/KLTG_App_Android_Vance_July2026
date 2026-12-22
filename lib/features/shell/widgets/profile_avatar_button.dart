import 'package:cached_network_image/cached_network_image.dart';
import 'package:kltheguide/core/cache/app_image_cache.dart';
import 'package:flutter/material.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/data/models/member.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';
import 'package:kltheguide/features/profile/profile_page.dart';
import 'package:kltheguide/generated/l10n.dart';
import 'package:provider/provider.dart';

/// The round profile button at the top right (design: 44px, 2px light
/// ring, soft shadow).
///
/// Opens the profile (guests get its sign-in card). Shows a person
/// placeholder for guests; the member's picture, or initials, when signed
/// in.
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
      label: S.of(context).profileTitle,
      excludeSemantics: true,
      child: Material(
        type: MaterialType.circle,
        color: c.primaryContainer,
        elevation: 1,
        shadowColor: c.shadow.withValues(alpha: 0.3),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => ProfilePage.open(context),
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
      cacheManager: AppImageCache.instance,
      imageUrl: picture,
      fit: BoxFit.cover,
      memCacheWidth:
          AppImageCache.coverCacheWidth(context, width: size, height: size),
      placeholder: (_, __) => Center(child: placeholder),
      errorWidget: (_, __, ___) => Center(child: placeholder),
    );
  }
}
