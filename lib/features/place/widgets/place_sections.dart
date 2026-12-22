import 'package:cached_network_image/cached_network_image.dart';
import 'package:kltheguide/core/cache/app_image_cache.dart';
import 'package:flutter/material.dart';
import 'package:kltheguide/core/config/brand_config.dart';
import 'package:kltheguide/core/theme/app_colors.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/features/place/place_detail_view_model.dart';
import 'package:kltheguide/generated/l10n.dart';

// Place detail sections (design: docs/design/place_detail/09_place_detail.html).

Color _cardColor(ColorScheme c) => c.brightness == Brightness.dark
    ? c.surfaceContainerLow
    : c.surfaceContainerLowest;

/// Hero: swipeable photos under a dark gradient, back and save buttons,
/// the category chip, the title and (with more than one photo) "1 / N".
class PlaceHero extends StatelessWidget {
  const PlaceHero({
    super.key,
    required this.images,
    required this.imageIndex,
    required this.onImageChanged,
    required this.chipLabel,
    required this.title,
    required this.isSaved,
    required this.onBack,
    required this.onToggleSave,
  });

  final List<String> images;
  final int imageIndex;
  final ValueChanged<int> onImageChanged;

  /// Empty: no chip.
  final String chipLabel;
  final String title;
  final bool isSaved;
  final VoidCallback onBack;
  final VoidCallback onToggleSave;

  /// Photo height below the status bar (design: h-72).
  static const double height = 288;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    final topInset = MediaQuery.paddingOf(context).top;
    final placeholder = ColoredBox(
      color: c.surfaceContainerHigh,
      child: Center(
        child: Icon(Icons.image_outlined, size: 48, color: c.onSurfaceVariant),
      ),
    );

    return SizedBox(
      height: height + topInset,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (images.isEmpty)
            placeholder
          else
            PageView.builder(
              itemCount: images.length,
              onPageChanged: onImageChanged,
              itemBuilder: (_, i) => CachedNetworkImage(
                cacheManager: AppImageCache.instance,
                imageUrl: images[i],
                fit: BoxFit.cover,
                memCacheWidth: AppImageCache.coverCacheWidth(context,
                    width: MediaQuery.sizeOf(context).width,
                    height: height + topInset),
                placeholder: (_, __) => ColoredBox(color: c.surfaceContainerHigh),
                errorWidget: (_, __, ___) => placeholder,
              ),
            ),
          // Design: from-black/65 (bottom) via-transparent to-black/35 (top).
          const IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Color(0xA6000000),
                    Color(0x00000000),
                    Color(0x59000000),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: AppSpacing.page,
            right: AppSpacing.page,
            top: topInset + AppSpacing.lg,
            child: Row(
              children: [
                _RoundButton(
                  icon: Icons.arrow_back,
                  label: s.placeBack,
                  onTap: onBack,
                ),
                const Spacer(),
                _RoundButton(
                  icon: isSaved ? Icons.bookmark : Icons.bookmark_border,
                  label: isSaved ? s.placeUnsave : s.placeSave,
                  selected: isSaved,
                  onTap: onToggleSave,
                ),
              ],
            ),
          ),
          Positioned(
            left: AppSpacing.page,
            right: AppSpacing.page,
            bottom: AppSpacing.lg,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (chipLabel.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 2),
                          decoration: BoxDecoration(
                            color: BrandConfig.orange,
                            borderRadius:
                                BorderRadius.circular(AppRadius.full),
                          ),
                          child: Text(
                            chipLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.labelMedium
                                ?.copyWith(color: BrandConfig.onOrange),
                          ),
                        ),
                      const SizedBox(height: AppSpacing.xs),
                      Semantics(
                        header: true,
                        child: Text(
                          title,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: text.headlineLarge
                              ?.copyWith(color: BrandConfig.onNavy),
                        ),
                      ),
                    ],
                  ),
                ),
                if (images.length > 1) ...[
                  const SizedBox(width: AppSpacing.sm),
                  Semantics(
                    label: s.placePhotoOf(imageIndex + 1, images.length),
                    excludeSemantics: true,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: AppSpacing.xs),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                      child: Text(
                        '${imageIndex + 1} / ${images.length}',
                        style: text.labelMedium
                            ?.copyWith(color: BrandConfig.onNavy),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Back / save button over the photo: light in both modes, as designed.
class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  /// For toggles: announced as selected or not.
  final bool? selected;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      selected: selected,
      excludeSemantics: true,
      child: Material(
        color: AppColors.light.surfaceContainerLowest.withValues(alpha: 0.9),
        shape: const CircleBorder(),
        elevation: 1,
        shadowColor: Colors.black38,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox.square(
            dimension: AppSpacing.minTouch,
            child: Icon(icon, size: 20, color: AppColors.light.onSurface),
          ),
        ),
      ),
    );
  }
}

/// A rounded white card (dark: surface-container-low) with the design's
/// soft shadow.
class PlaceCard extends StatelessWidget {
  const PlaceCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: _cardColor(context.tokenColors),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

/// Hairline between parts of a card.
class PlaceDivider extends StatelessWidget {
  const PlaceDivider({super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Container(
          height: 1,
          color: context.tokenColors.outlineVariant.withValues(alpha: 0.4),
        ),
      );
}

/// Hours line: "Open now" / "Closed" (when the hours could be read) and
/// the hours as written.
class PlaceHoursRow extends StatelessWidget {
  const PlaceHoursRow({super.key, required this.hours, this.status});

  final String hours;
  final OpenStatus? status;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    final status = this.status;
    final hoursText = Text(
      hours,
      textAlign: status == null ? TextAlign.start : TextAlign.end,
      style: text.bodyMedium?.copyWith(color: c.onSurfaceVariant),
    );

    if (status == null) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.schedule, size: 20, color: c.onSurfaceVariant),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: hoursText),
        ],
      );
    }

    final color = status == OpenStatus.open
        ? context.tokenExtraColors.success
        : c.error;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.schedule, size: 20, color: color),
        const SizedBox(width: AppSpacing.sm),
        Text(
          status == OpenStatus.open ? s.placeOpenNow : s.placeClosed,
          style: text.labelLarge?.copyWith(color: color),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(child: hoursText),
      ],
    );
  }
}

/// A tappable contact row (phone, website): icon, value, chevron.
class PlaceLinkRow extends StatelessWidget {
  const PlaceLinkRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;

  /// What the row is ("Phone"), for screen readers.
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    return Semantics(
      button: true,
      label: '$label: $value',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSpacing.minTouch),
          child: Row(
            children: [
              Icon(icon, size: 20, color: c.primary),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.textTheme.bodyMedium
                      ?.copyWith(color: c.onSurface),
                ),
              ),
              Icon(Icons.chevron_right, size: 20, color: c.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

/// Location card: "Location" with "Open in Maps", then the address.
/// [mapPreview] is the slot for a map once places have coordinates.
class PlaceLocationCard extends StatelessWidget {
  const PlaceLocationCard({
    super.key,
    required this.address,
    required this.onOpenMaps,
    this.mapPreview,
  });

  /// Empty: only the header row.
  final String address;

  /// Null: no "Open in Maps" link.
  final VoidCallback? onOpenMaps;

  /// Not used yet: places have no coordinates. Shown under the address.
  final Widget? mapPreview;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    final preview = mapPreview;

    return PlaceCard(
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(s.location,
                    style: text.titleMedium?.copyWith(color: c.onSurface)),
              ),
            ),
            if (onOpenMaps != null)
              TextButton(
                onPressed: onOpenMaps,
                style: TextButton.styleFrom(
                  foregroundColor: c.secondary,
                  textStyle: text.labelMedium,
                  minimumSize:
                      const Size(AppSpacing.minTouch, AppSpacing.minTouch),
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                ),
                child: Text(s.placeOpenInMaps),
              ),
          ],
        ),
        if (address.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xs),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.location_on_outlined,
                  size: 20, color: c.onSurfaceVariant),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: SelectableText(address,
                    style: text.bodyMedium
                        ?.copyWith(color: c.onSurfaceVariant)),
              ),
            ],
          ),
        ],
        if (preview != null) ...[
          const SizedBox(height: AppSpacing.md),
          preview,
        ],
      ],
    );
  }
}

/// The sticky footer with "Add to My Trip".
class PlaceActionBar extends StatelessWidget {
  const PlaceActionBar({super.key, required this.onAddToTrip});

  final VoidCallback onAddToTrip;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final dark = c.brightness == Brightness.dark;
    final accent = dark ? c.primary : BrandConfig.navy;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: _cardColor(c),
        border: Border(
          top: BorderSide(color: c.outlineVariant.withValues(alpha: 0.4)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.page, vertical: AppSpacing.md),
          child: OutlinedButton.icon(
            onPressed: onAddToTrip,
            icon: const Icon(Icons.add_location_alt_outlined, size: 18),
            label: Text(S.of(context).placeAddToTrip),
            style: OutlinedButton.styleFrom(
              foregroundColor: accent,
              side: BorderSide(color: accent),
              minimumSize: const Size.fromHeight(AppSpacing.minTouch),
              shape: const StadiumBorder(),
              textStyle: AppTextStyles.textTheme.labelLarge,
            ),
          ),
        ),
      ),
    );
  }
}
