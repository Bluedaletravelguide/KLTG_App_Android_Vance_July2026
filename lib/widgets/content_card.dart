import 'package:cached_network_image/cached_network_image.dart';
import 'package:kltheguide/core/cache/app_image_cache.dart';
import 'package:flutter/material.dart';
import 'package:kltheguide/constants/app_colors.dart';
import 'package:kltheguide/generated/l10n.dart';
import 'package:kltheguide/home_page_v2.dart';
import 'package:kltheguide/theme/app_surface.dart';

/// One optional "icon + label: value" line under a card's description
/// (location, hours, phone, website...). Rows with an empty [value] are
/// skipped, so pages can pass every field they have without checks.
class ContentDetail {
  final IconData icon;
  final String label;
  final String value;

  /// Makes the row a link (accent color, underlined).
  final VoidCallback? onTap;

  const ContentDetail({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });
}

/// The shared list card for every content listing page: image with a
/// numbered badge, brand-blue title, 3-line description with "Read more",
/// optional detail rows and an optional footer. Background alternates by
/// [index] (odd cards plain, even cards blue-tinted).
class ContentCard extends StatefulWidget {
  /// 0-based position in the list. Drives the badge ("01") and background.
  final int index;
  final String title;
  final String imageUrl;

  /// Replaces the network image (e.g. an icon banner). Badge still shows.
  final Widget? media;
  final String description;
  final List<ContentDetail> details;

  /// Whole-card tap (existing page behavior). Null = card not tappable.
  final VoidCallback? onTap;

  /// Opens the detail page. When null, "Read more" expands the text in place.
  final VoidCallback? onReadMore;

  /// Extra widgets stacked on the image, normally [Positioned] at top-right.
  final List<Widget> imageOverlays;

  /// Page-specific content under the details (action buttons, map row...).
  final Widget? footer;

  final double imageHeight;
  final int memCacheHeight;
  final double borderRadius;
  final EdgeInsetsGeometry contentPadding;
  final double titleFontSize;
  final double descriptionFontSize;

  const ContentCard({
    super.key,
    required this.index,
    required this.title,
    this.imageUrl = '',
    this.media,
    this.description = '',
    this.details = const [],
    this.onTap,
    this.onReadMore,
    this.imageOverlays = const [],
    this.footer,
    this.imageHeight = 200,
    this.memCacheHeight = 600,
    this.borderRadius = 28,
    this.contentPadding = const EdgeInsets.all(16),
    this.titleFontSize = 20,
    this.descriptionFontSize = 15,
  });

  @override
  State<ContentCard> createState() => _ContentCardState();
}

class _ContentCardState extends State<ContentCard> {
  static const _previewLines = 3;
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final palette = HomePalette.of(context);
    final background = AppSurface.color(context);
    final radius = BorderRadius.circular(widget.borderRadius);
    final details = widget.details.where((d) => d.value.trim().isNotEmpty);

    // White card + soft shadow + 1px outline (light); dark surface +
    // outline, no shadow (dark). See theme/app_surface.dart.
    return AppSurfaceCard(
      borderRadius: radius,
      lightBorder: AppColors.contentCardBorderLight,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: widget.onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                widget.media ?? _buildImage(background, palette),
                Positioned(
                  top: 12,
                  left: 12,
                  child: _NumberBadge(number: widget.index + 1),
                ),
                ...widget.imageOverlays,
              ],
            ),
            Padding(
              padding: widget.contentPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title,
                    style: TextStyle(
                      fontSize: widget.titleFontSize,
                      fontWeight: FontWeight.bold,
                      color: AppColors.contentCardTitle(context),
                    ),
                  ),
                  if (widget.description.trim().isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _buildDescription(palette),
                  ],
                  for (final d in details) ...[
                    const SizedBox(height: 10),
                    _DetailRow(detail: d, palette: palette),
                  ],
                  if (widget.footer != null) ...[
                    const SizedBox(height: 12),
                    widget.footer!,
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImage(Color background, HomePalette palette) {
    return CachedNetworkImage(
      cacheManager: AppImageCache.instance,
      imageUrl: widget.imageUrl,
      fit: BoxFit.cover,
      height: widget.imageHeight,
      width: double.infinity,
      memCacheHeight: widget.memCacheHeight,
      placeholder: (context, url) => Container(
        height: widget.imageHeight,
        color: background,
        child: Center(child: CircularProgressIndicator(color: palette.accent)),
      ),
      errorWidget: (context, url, error) => Container(
        height: widget.imageHeight,
        color: background,
        child: const Icon(Icons.error, size: 50),
      ),
    );
  }

  Widget _buildDescription(HomePalette palette) {
    final text = widget.description.replaceAll('\\n', '\n');
    final style = TextStyle(
      fontSize: widget.descriptionFontSize,
      color: palette.textSecondary,
      height: 1.4,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: text, style: style),
          maxLines: _previewLines,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: constraints.maxWidth);
        final overflows = painter.didExceedMaxLines;

        // With a detail page, "Read more" always leads there. Without one it
        // only appears when there's hidden text to reveal in place.
        final hasDetailPage = widget.onReadMore != null;
        final showButton = hasDetailPage || overflows;
        final collapsed = hasDetailPage || !_expanded;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              text,
              style: style,
              maxLines: collapsed ? _previewLines : null,
              overflow: collapsed ? TextOverflow.ellipsis : null,
            ),
            if (showButton)
              TextButton(
                onPressed: hasDetailPage
                    ? widget.onReadMore
                    : () => setState(() => _expanded = !_expanded),
                style: TextButton.styleFrom(
                  foregroundColor: palette.accent,
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  minimumSize: const Size(0, 32),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  textStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: Text(
                  !hasDetailPage && _expanded
                      ? S.of(context).showLess
                      : S.of(context).readMore,
                ),
              ),
          ],
        );
      },
    );
  }
}

class _NumberBadge extends StatelessWidget {
  final int number;
  const _NumberBadge({required this.number});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.numberBadgeBackground,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        number.toString().padLeft(2, '0'),
        style: const TextStyle(
          color: AppColors.numberBadgeText,
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final ContentDetail detail;
  final HomePalette palette;
  const _DetailRow({required this.detail, required this.palette});

  @override
  Widget build(BuildContext context) {
    final isLink = detail.onTap != null;
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(detail.icon, size: 18, color: palette.accent),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            '${detail.label}: ${detail.value}',
            style: TextStyle(
              fontSize: 15,
              color: isLink ? palette.accent : palette.textPrimary,
              decoration: isLink ? TextDecoration.underline : null,
            ),
          ),
        ),
      ],
    );
    return isLink ? InkWell(onTap: detail.onTap, child: row) : row;
  }
}
