import 'package:cached_network_image/cached_network_image.dart';
import 'package:kltheguide/core/cache/app_image_cache.dart';
import 'package:flutter/material.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/generated/l10n.dart';

/// Height of a card's photo (design: h-32).
const double _imageHeight = 128;

/// Card background: white, or surface-container-low in dark mode.
Color _cardColor(ColorScheme c) => c.brightness == Brightness.dark
    ? c.surfaceContainerLow
    : c.surfaceContainerLowest;

/// The grid's layout: two columns, cards of one height (photo plus one
/// line each of title and subtitle, at the user's text size).
SliverGridDelegate exploreGridDelegate(BuildContext context) {
  final scaler = MediaQuery.textScalerOf(context);
  final text = AppTextStyles.textTheme;
  double line(TextStyle? style) =>
      scaler.scale(style!.fontSize!) * style.height!;
  return SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 2,
    mainAxisSpacing: AppSpacing.md,
    crossAxisSpacing: AppSpacing.md,
    mainAxisExtent: _imageHeight +
        AppSpacing.md * 2 +
        2 +
        line(text.titleMedium) +
        line(text.labelMedium) +
        2, // rounding headroom
  );
}

/// A photo card: image, name, and "location · sub-category".
class ExploreCard extends StatelessWidget {
  const ExploreCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.image,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String image;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    final radius = BorderRadius.circular(AppRadius.xl);

    return Semantics(
      button: true,
      label: subtitle.isEmpty ? title : '$title, $subtitle',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration:
            BoxDecoration(borderRadius: radius, boxShadow: AppShadows.card),
        child: Material(
          color: _cardColor(c),
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: _imageHeight,
                  child: image.isEmpty
                      ? _ImagePlaceholder(color: c.surfaceContainerHigh)
                      : CachedNetworkImage(
                          cacheManager: AppImageCache.instance,
                          imageUrl: image,
                          fit: BoxFit.cover,
                          memCacheWidth: 400,
                          fadeInDuration: AppMotion.stateChange,
                          placeholder: (_, __) =>
                              ColoredBox(color: c.surfaceContainerHigh),
                          errorWidget: (_, __, ___) => _ImagePlaceholder(
                              color: c.surfaceContainerHigh),
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleMedium?.copyWith(color: c.onSurface),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.labelMedium
                            ?.copyWith(color: c.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: color,
      child: Center(
        child: Icon(Icons.image_outlined,
            color: context.tokenColors.onSurfaceVariant),
      ),
    );
  }
}

/// A card-shaped grey block shown while cards load.
class ExploreCardSkeleton extends StatelessWidget {
  const ExploreCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final block = c.brightness == Brightness.dark
        ? c.surfaceContainer
        : c.surfaceContainerHigh;
    Widget bar(double widthFactor, double height) => FractionallySizedBox(
          widthFactor: widthFactor,
          child: Container(
            height: height,
            decoration: BoxDecoration(
              color: block,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
          ),
        );

    return ExcludeSemantics(
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: _cardColor(c),
          borderRadius: BorderRadius.circular(AppRadius.xl),
          boxShadow: AppShadows.card,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(height: _imageHeight, color: block),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  bar(0.8, 14),
                  const SizedBox(height: AppSpacing.sm),
                  bar(0.55, 10),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "You're offline" strip above cards that are saved content.
class ExploreOfflineBanner extends StatelessWidget {
  const ExploreOfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        decoration: BoxDecoration(
          color: c.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Row(
          children: [
            Icon(Icons.cloud_off_outlined, size: 18, color: c.onSurfaceVariant),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(S.of(context).exploreOffline,
                  style: AppTextStyles.textTheme.bodyMedium
                      ?.copyWith(color: c.onSurfaceVariant)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Centered icon and message, with an optional button: the empty and
/// error states.
class ExploreMessage extends StatelessWidget {
  const ExploreMessage({
    super.key,
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.section),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: c.onSurfaceVariant),
            const SizedBox(height: AppSpacing.md),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.textTheme.bodyMedium
                  ?.copyWith(color: c.onSurfaceVariant),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.lg),
              FilledButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.refresh),
                label: Text(actionLabel!),
                style: FilledButton.styleFrom(
                  backgroundColor: c.primary,
                  foregroundColor: c.onPrimary,
                  minimumSize: const Size(0, AppSpacing.minTouch),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md)),
                  textStyle: AppTextStyles.textTheme.labelLarge,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
