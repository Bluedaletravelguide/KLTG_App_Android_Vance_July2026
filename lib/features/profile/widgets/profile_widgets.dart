import 'package:flutter/material.dart';
import 'package:kltheguide/core/config/brand_config.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/generated/l10n.dart';

// Building blocks shared by Profile and Settings (design:
// docs/design/profile/18_profile.html).

Color profileCardColor(ColorScheme c) => c.brightness == Brightness.dark
    ? c.surfaceContainerLow
    : c.surfaceContainerLowest;

/// text-brand-navy dark:text-dark-primary.
Color profileAccent(ColorScheme c) =>
    c.brightness == Brightness.dark ? c.primary : BrandConfig.navy;

/// Sticky top bar: round back button and the title, hairline below.
class ProfileTopBar extends StatelessWidget {
  const ProfileTopBar({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final canPop = Navigator.of(context).canPop();
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(
          bottom: BorderSide(color: c.outlineVariant.withValues(alpha: 0.4)),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.page, vertical: AppSpacing.md),
        child: Row(
          children: [
            if (canPop) ...[
              Material(
                type: MaterialType.circle,
                color: profileCardColor(c),
                elevation: 1,
                shadowColor: c.shadow.withValues(alpha: 0.3),
                child: IconButton(
                  icon: Icon(Icons.arrow_back, size: 20, color: c.onSurface),
                  tooltip: S.of(context).placeBack,
                  onPressed: () => Navigator.of(context).maybePop(),
                  constraints: const BoxConstraints.tightFor(
                      width: AppSpacing.minTouch, height: AppSpacing.minTouch),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
            ],
            Expanded(
              child: Semantics(
                header: true,
                child:
                    Text(title, style: AppTextStyles.textTheme.titleLarge),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// White rounded card with soft shadow and hairlines between the rows
/// (design: divide-y).
class ProfileListCard extends StatelessWidget {
  const ProfileListCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final divider =
        Divider(height: 1, color: c.outlineVariant.withValues(alpha: 0.4));
    return Container(
      decoration: BoxDecoration(
        color: profileCardColor(c),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: AppShadows.card,
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) divider,
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}

/// A row: icon, title (subtitle), and a chevron when it opens something,
/// or [trailing] (switch, checkbox, …). min-h-12, px-4, gap-3.
class ProfileListRow extends StatelessWidget {
  const ProfileListRow({
    super.key,
    required this.icon,
    required this.title,
    this.iconColor,
    this.subtitle,
    this.subtitleColor,
    this.trailing,
    this.onTap,
    this.enabled = true,
  });

  final IconData icon;
  final String title;

  /// Default: navy (dark: primary).
  final Color? iconColor;
  final String? subtitle;
  final Color? subtitleColor;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    return ListTile(
      enabled: enabled,
      minTileHeight: 48,
      horizontalTitleGap: AppSpacing.md,
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      leading: Icon(icon,
          color: enabled ? (iconColor ?? profileAccent(c)) : c.onSurfaceVariant),
      title: Text(title, style: text.titleMedium),
      subtitle: subtitle == null
          ? null
          : Text(subtitle!,
              style: text.bodySmall
                  ?.copyWith(color: subtitleColor ?? c.onSurfaceVariant)),
      trailing: trailing ??
          (onTap == null ? null : Icon(Icons.chevron_right, color: c.outline)),
      onTap: onTap,
    );
  }
}
