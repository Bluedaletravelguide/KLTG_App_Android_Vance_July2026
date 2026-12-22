import 'package:cached_network_image/cached_network_image.dart';
import 'package:kltheguide/core/cache/app_image_cache.dart';
import 'package:flutter/material.dart';
import 'package:kltheguide/core/config/brand_config.dart';
import 'package:kltheguide/core/theme/app_colors.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/core/widgets/skyline_background.dart';
import 'package:kltheguide/data/models/weather.dart';
import 'package:kltheguide/features/home/widgets/home_common.dart';
import 'package:kltheguide/features/home/widgets/home_header.dart';
import 'package:kltheguide/generated/l10n.dart';

// Guest Home sections (design: docs/design/home/06_home_guest.html).

/// Section 1: the skyline hero with "Guest Mode", the greeting, the
/// weather chip and the search bar. Runs under the status bar.
class GuestHero extends StatelessWidget {
  const GuestHero({
    super.key,
    required this.greeting,
    required this.weather,
    required this.onSearch,
  });

  final String greeting;

  /// Null while loading or unavailable: the chip is hidden.
  final WeatherInfo? weather;
  final ValueChanged<String> onSearch;

  /// Hero height below the status bar (design: h-64).
  static const double height = 256;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final text = AppTextStyles.textTheme;
    final topInset = MediaQuery.paddingOf(context).top;
    final weather = this.weather;
    const radius = BorderRadius.vertical(
        bottom: Radius.circular(AppRadius.xxl)); // rounded-b-2xl

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: kElevationToShadow[1],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: SizedBox(
          height: height + topInset,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // No skyline photo in the app's assets: the brand skyline
              // silhouette stands in for the design's photo.
              const SkylineBackground(opacity: 0.35, heightFactor: 0.75),
              // Design: from-black/45 via-black/25 to-black/75.
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x73000000),
                      Color(0x40000000),
                      Color(0xBF000000),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: AppSpacing.page,
                right: AppSpacing.page,
                top: topInset + AppSpacing.lg,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Opacity(
                            opacity: 0.9,
                            child: Text(s.guestMode,
                                style: text.labelMedium
                                    ?.copyWith(color: BrandConfig.onNavy)),
                          ),
                          Semantics(
                            header: true,
                            child: Text(
                              greeting,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: text.headlineMedium
                                  ?.copyWith(color: BrandConfig.onNavy),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (weather != null) ...[
                      const SizedBox(width: AppSpacing.sm),
                      HomeWeatherChip(weather: weather),
                    ],
                  ],
                ),
              ),
              Positioned(
                left: AppSpacing.page,
                right: AppSpacing.page,
                bottom: AppSpacing.lg,
                child: HomeSearchBar(
                  onSearch: onSearch,
                  hintText: s.guestSearchHint,
                  fieldLabel: s.guestSearchLabel,
                  buttonIcon: Icons.tune,
                  buttonLabel: s.guestSearchLabel,
                  boxShadow: kElevationToShadow[3]!, // shadow-md
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Section 3: the navy "Become a member" card with a white Google button.
class GuestPassportCard extends StatelessWidget {
  const GuestPassportCard({super.key, required this.onSignIn});

  /// Opens the Sign In screen.
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final text = AppTextStyles.textTheme;
    final radius = BorderRadius.circular(AppRadius.xl);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          color: BrandConfig.navy,
          borderRadius: radius,
          // Design: 0 8px 24px rgba(27,31,94,0.18)
          boxShadow: const [
            BoxShadow(
                color: Color(0x2E1B1F5E), offset: Offset(0, 8), blurRadius: 24),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.guestPassportLabel.toUpperCase(),
                        style: text.labelMedium?.copyWith(
                            color: BrandConfig.orange, letterSpacing: 1.2),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Semantics(
                        header: true,
                        child: Text(s.guestBecomeMember,
                            style: text.titleLarge
                                ?.copyWith(color: BrandConfig.onNavy)),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(s.guestMemberPitch,
                          style: text.bodyMedium?.copyWith(
                              color: AppColors.light.primaryContainer)),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                const ExcludeSemantics(
                  child:
                      Icon(Icons.approval, size: 28, color: BrandConfig.orange),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              onPressed: onSignIn,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.light.surfaceContainerLowest,
                foregroundColor: BrandConfig.navy,
                minimumSize: const Size.fromHeight(AppSpacing.minTouch),
                shape: const StadiumBorder(),
                textStyle: text.labelLarge,
              ),
              child: Text(s.authSignInOrJoin, textAlign: TextAlign.center),
            ),
          ],
        ),
      ),
    );
  }
}

/// One tile of the "Free & Member Preview" grid.
class GuestPreviewItem {
  const GuestPreviewItem({
    required this.icon,
    required this.title,
    required this.status,
    required this.locked,
    required this.onTap,
    this.accent = false,
  });

  final IconData icon;
  final String title;
  final String status;
  final bool locked;
  final VoidCallback onTap;

  /// Secondary (orange-brown) icon instead of navy.
  final bool accent;
}

/// Section 4: "Free & Member Preview", a 2x2 grid of open and locked
/// features.
class GuestPreviewGrid extends StatelessWidget {
  const GuestPreviewGrid({super.key, required this.items});

  /// Four items, in reading order.
  final List<GuestPreviewItem> items;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;

    Widget row(int start) => IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _PreviewTile(item: items[start])),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: _PreviewTile(item: items[start + 1])),
            ],
          ),
        );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(s.guestPreviewTitle,
                      style: text.titleLarge?.copyWith(color: c.onSurface)),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(s.guestPreviewHint,
                  style: text.labelMedium?.copyWith(color: c.onSurfaceVariant)),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          row(0),
          const SizedBox(height: AppSpacing.md),
          row(2),
        ],
      ),
    );
  }
}

class _PreviewTile extends StatelessWidget {
  const _PreviewTile({required this.item});

  final GuestPreviewItem item;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final dark = c.brightness == Brightness.dark;
    final text = AppTextStyles.textTheme;
    final radius = BorderRadius.circular(AppRadius.xl);
    final iconColor = item.accent ? c.secondary : c.primary;
    final statusColor = item.locked
        ? (dark ? c.outline : c.onSurfaceVariant)
        : context.tokenExtraColors.success;

    return Semantics(
      button: true,
      label: '${item.title}, ${item.status}',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration:
            BoxDecoration(borderRadius: radius, boxShadow: AppShadows.card),
        child: Material(
          color: homeCardColor(c),
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: item.locked
                ? BorderSide(color: c.outlineVariant.withValues(alpha: 0.4))
                : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: item.onTap,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(item.icon, size: 24, color: iconColor),
                      const Spacer(),
                      if (item.locked)
                        Icon(Icons.lock_outline,
                            size: 18, color: c.onSurfaceVariant),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(item.title,
                      style: text.titleMedium?.copyWith(color: c.onSurface)),
                  const SizedBox(height: AppSpacing.sm),
                  Text(item.status,
                      style: text.labelMedium?.copyWith(color: statusColor)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Section 5: the e-book card. Shows the latest e-book's cover when there
/// is one.
///
/// E-books are free for everyone in the app, so this card opens them
/// instead of asking guests to sign in.
class GuestEbookCard extends StatelessWidget {
  const GuestEbookCard({
    super.key,
    required this.coverUrl,
    required this.onOpen,
  });

  /// Empty: a placeholder cover.
  final String coverUrl;

  /// Opens the E-Book tab.
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    final placeholder = ColoredBox(
      color: c.surfaceContainerHigh,
      child: Icon(Icons.menu_book, color: c.onSurfaceVariant),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
      child: HomeCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            ExcludeSemantics(
              child: Container(
                width: 80,
                height: 112,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  boxShadow: kElevationToShadow[1],
                ),
                child: coverUrl.isEmpty
                    ? placeholder
                    : CachedNetworkImage(
                        cacheManager: AppImageCache.instance,
                        imageUrl: coverUrl,
                        fit: BoxFit.cover,
                        memCacheWidth: 240,
                        placeholder: (_, __) => placeholder,
                        errorWidget: (_, __, ___) => placeholder,
                      ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.guestEbooksLabel,
                      style: text.labelMedium?.copyWith(color: c.secondary)),
                  const SizedBox(height: 6),
                  Text(s.guestEbooksFreeTitle,
                      style: text.titleMedium?.copyWith(color: c.onSurface)),
                  const SizedBox(height: AppSpacing.sm),
                  FilledButton(
                    onPressed: onOpen,
                    style: FilledButton.styleFrom(
                      backgroundColor: BrandConfig.navy,
                      foregroundColor: BrandConfig.onNavy,
                      shape: const StadiumBorder(),
                      padding:
                          const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                      textStyle: text.labelMedium,
                    ),
                    child: Text(s.guestReadEbooks),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
