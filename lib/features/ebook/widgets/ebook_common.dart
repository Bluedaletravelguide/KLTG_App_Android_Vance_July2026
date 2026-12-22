import 'package:cached_network_image/cached_network_image.dart';
import 'package:kltheguide/core/cache/app_image_cache.dart';
import 'package:flutter/material.dart';
import 'package:kltheguide/core/config/brand_config.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';

/// "RM 17.90".
String formatRm(double value) => 'RM ${value.toStringAsFixed(2)}';

/// Card surface from Stitch: surface-container-lowest, -low in dark mode.
Color ebookCardColor(BuildContext context) {
  final c = context.tokenColors;
  return c.brightness == Brightness.dark
      ? c.surfaceContainerLow
      : c.surfaceContainerLowest;
}

/// A 3:4 book cover from the network, with a quiet placeholder.
class EbookCover extends StatelessWidget {
  const EbookCover({
    super.key,
    required this.url,
    this.greyedOut = false,
    this.borderRadius = BorderRadius.zero,
    this.semanticLabel,
  });

  final String url;
  final bool greyedOut;
  final BorderRadius borderRadius;
  final String? semanticLabel;

  static const _greyscale = ColorFilter.matrix([
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0, 0, 0, 1, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    Widget placeholder() => ColoredBox(
          color: c.surfaceContainerHigh,
          child: Center(
            child: Icon(Icons.menu_book_outlined,
                color: c.onSurfaceVariant, size: 28),
          ),
        );
    Widget image = url.isEmpty
        ? placeholder()
        : CachedNetworkImage(
            cacheManager: AppImageCache.instance,
            imageUrl: url,
            fit: BoxFit.cover,
            memCacheWidth: 540,
            placeholder: (_, __) => placeholder(),
            errorWidget: (_, __, ___) => placeholder(),
          );
    if (greyedOut) {
      image = Opacity(
        opacity: 0.55,
        child: ColorFiltered(colorFilter: _greyscale, child: image),
      );
    }
    return Semantics(
      image: true,
      label: semanticLabel,
      excludeSemantics: semanticLabel == null,
      child: ClipRRect(
        borderRadius: borderRadius,
        child: AspectRatio(aspectRatio: 3 / 4, child: image),
      ),
    );
  }
}

/// The rounded info strip with an icon (delivery notes).
class EbookNoteStrip extends StatelessWidget {
  const EbookNoteStrip({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: c.brightness == Brightness.dark
            ? c.surfaceContainer
            : c.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: c.secondary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.textTheme.bodyMedium
                  ?.copyWith(color: c.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

/// A small pill on a cover: "Latest", "Only 3 left", "Sold out".
class EbookBadge extends StatelessWidget {
  const EbookBadge({
    super.key,
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Text(
        label,
        style: AppTextStyles.textTheme.labelMedium?.copyWith(color: foreground),
      ),
    );
  }
}

/// The round basket button with a live item count (hidden at 0).
class BasketButton extends StatelessWidget {
  const BasketButton({super.key, required this.count, required this.onPressed});

  final int count;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final label = count == 0
        ? 'Open print basket'
        : 'Open print basket with $count ${count == 1 ? 'item' : 'items'}';
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: SizedBox(
        width: AppSpacing.minTouch,
        height: AppSpacing.minTouch,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: ebookCardColor(context),
                shape: BoxShape.circle,
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x141B1F5E),
                    blurRadius: 14,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Material(
                type: MaterialType.transparency,
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onPressed,
                  child: SizedBox.expand(
                    child: Icon(Icons.shopping_basket_outlined,
                        size: 22, color: c.onSurface),
                  ),
                ),
              ),
            ),
            if (count > 0)
              Positioned(
                top: -2,
                right: -2,
                child: Container(
                  constraints: const BoxConstraints(minWidth: 20),
                  height: 20,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: BrandConfig.orange,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: Text(
                    count > 99 ? '99+' : '$count',
                    style: AppTextStyles.monoMedium.copyWith(
                      fontSize: 11,
                      height: 1,
                      color: BrandConfig.onOrange,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Navy pill button (brand-navy / on-brand-navy in both modes).
ButtonStyle navyPillStyle({double minHeight = AppSpacing.minTouch}) =>
    FilledButton.styleFrom(
      backgroundColor: BrandConfig.navy,
      foregroundColor: BrandConfig.onNavy,
      minimumSize: Size(0, minHeight),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      shape: const StadiumBorder(),
      textStyle: AppTextStyles.textTheme.labelLarge,
    );

/// Orange pill button (brand-orange / on-brand-orange).
ButtonStyle orangePillStyle({double minHeight = AppSpacing.minTouch}) =>
    FilledButton.styleFrom(
      backgroundColor: BrandConfig.orange,
      foregroundColor: BrandConfig.onOrange,
      minimumSize: Size(0, minHeight),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      shape: const StadiumBorder(),
      textStyle: AppTextStyles.textTheme.labelLarge,
    );
