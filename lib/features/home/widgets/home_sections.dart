import 'package:cached_network_image/cached_network_image.dart';
import 'package:kltheguide/core/cache/app_image_cache.dart';
import 'package:flutter/material.dart';
import 'package:kltheguide/core/config/brand_config.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/data/models/ebook_item.dart';
import 'package:kltheguide/features/explore/explore_category.dart';
import 'package:kltheguide/features/home/home_view_model.dart';
import 'package:kltheguide/features/home/widgets/home_common.dart';

// ----------------------------------------------------------- Latest e-book

/// Design section 4b: the newest KL The Guide e-book. Hidden when there is
/// none (or it couldn't be loaded and nothing is cached).
class HomeLatestEbookCard extends StatelessWidget {
  const HomeLatestEbookCard({
    super.key,
    required this.status,
    required this.ebook,
    required this.onRead,
  });

  final SectionStatus status;
  final EbookItem? ebook;
  final ValueChanged<EbookItem> onRead;

  @override
  Widget build(BuildContext context) {
    final ebook = this.ebook;
    if (status == SectionStatus.loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.page),
        child: HomeSkeleton(height: 140),
      );
    }
    if (ebook == null) return const SizedBox.shrink();

    final c = context.tokenColors;
    final extra = context.tokenExtraColors;
    final text = AppTextStyles.textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
      child: HomeCard(
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.sm),
              child: SizedBox(
                width: 80,
                height: 112,
                child: ebook.image.isEmpty
                    ? ColoredBox(color: c.surfaceContainerHigh)
                    : CachedNetworkImage(
                        cacheManager: AppImageCache.instance,
                        imageUrl: ebook.image,
                        fit: BoxFit.cover,
                        memCacheWidth: AppImageCache.coverCacheWidth(context,
                            width: 80, height: 112),
                        errorWidget: (_, __, ___) => ColoredBox(
                          color: c.surfaceContainerHigh,
                          child:
                              Icon(Icons.menu_book, color: c.onSurfaceVariant),
                        ),
                      ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Latest E-Book',
                      style: text.labelMedium?.copyWith(color: c.secondary)),
                  const SizedBox(height: 6),
                  Text(ebook.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleMedium?.copyWith(color: c.onSurface)),
                  const SizedBox(height: 6),
                  Text('Free to read in the app',
                      style:
                          text.bodyMedium?.copyWith(color: c.onSurfaceVariant)),
                  const SizedBox(height: AppSpacing.sm),
                  FilledButton.icon(
                    onPressed: () => onRead(ebook),
                    style: FilledButton.styleFrom(
                      backgroundColor: extra.accent,
                      foregroundColor: extra.onAccent,
                      minimumSize: const Size(0, AppSpacing.minTouch),
                      padding:
                          const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                      shape: const StadiumBorder(),
                      textStyle: text.labelMedium,
                    ),
                    icon: const Icon(Icons.menu_book, size: 16),
                    label: const Text('Read free'),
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

// ------------------------------------------------------ Browse by category

/// Design section 5: six category tiles, 3 per row.
class HomeCategoryGrid extends StatelessWidget {
  const HomeCategoryGrid({super.key, required this.onOpen});

  final ValueChanged<ExploreCategory> onOpen;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const HomeSectionHeader(title: 'Browse by category'),
        const SizedBox(height: AppSpacing.sm),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
          child: HomeIconTileGrid(
            tiles: [
              for (final category in ExploreCategory.values)
                HomeIconTile(
                  icon: category.icon,
                  label: category.label(context),
                  accent: category.accent,
                  onTap: () => onOpen(category),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// One icon + label tile (categories, suggested plans).
class HomeIconTile {
  const HomeIconTile({
    required this.icon,
    required this.label,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String label;

  /// Secondary (orange-brown) icon instead of navy.
  final bool accent;
  final VoidCallback onTap;
}

class HomeIconTileGrid extends StatelessWidget {
  const HomeIconTileGrid({super.key, required this.tiles});

  final List<HomeIconTile> tiles;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    const gap = 10.0;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - gap * 2) / 3;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final tile in tiles)
              SizedBox(
                width: width,
                child: HomeCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  onTap: tile.onTap,
                  child: Column(
                    children: [
                      Icon(
                        tile.icon,
                        size: 24,
                        color: tile.accent
                            ? c.secondary
                            : (c.brightness == Brightness.dark
                                ? c.primary
                                : BrandConfig.navy),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        tile.label,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.labelMedium?.copyWith(color: c.onSurface),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

// --------------------------------------------------------- Suggested plans

/// Design section 5b. Built but NOT shown: the suggested-plans feature
/// doesn't exist yet. Turn on with `HomeFeatures.suggestedPlans` once
/// there are real plans to pass in.
class HomeSuggestedPlansSection extends StatelessWidget {
  const HomeSuggestedPlansSection({
    super.key,
    required this.plans,
    required this.onSeeAll,
  });

  final List<HomeIconTile> plans;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    if (plans.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeSectionHeader(title: 'Suggested plans', onSeeAll: onSeeAll),
        const SizedBox(height: AppSpacing.sm),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
          child: HomeIconTileGrid(tiles: plans),
        ),
      ],
    );
  }
}

// -------------------------------------------------------------- Daily quiz

/// Design section 6, in its "Coming soon" state: no points, no streak, the
/// button disabled.
class HomeQuizCard extends StatelessWidget {
  const HomeQuizCard({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
      child: HomeCard(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.quiz_outlined, size: 22, color: c.secondary),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text('Daily KL Quiz',
                      style: text.titleMedium?.copyWith(color: c.onSurface)),
                ),
                HomeChip(
                  label: 'Coming soon',
                  background: c.secondaryContainer,
                  foreground: c.onSecondaryContainer,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Quick daily questions on Kuala Lumpur food & heritage.',
              style: text.bodyMedium?.copyWith(color: c.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.md),
            const FilledButton(
              onPressed: null,
              style: ButtonStyle(
                minimumSize: WidgetStatePropertyAll(
                    Size.fromHeight(AppSpacing.minTouch)),
                shape: WidgetStatePropertyAll(StadiumBorder()),
              ),
              child: Text('Coming soon'),
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------ KL Highlights

/// One KL Highlights card.
class HomeHighlight {
  const HomeHighlight({
    required this.title,
    required this.image,
    required this.onTap,
  });

  final String title;
  final String image;
  final VoidCallback onTap;
}

/// Design section 8: three image cards with the title over a dark fade.
class HomeHighlightsSection extends StatelessWidget {
  const HomeHighlightsSection({
    super.key,
    required this.title,
    required this.highlights,
  });

  final String title;
  final List<HomeHighlight> highlights;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeSectionHeader(
          title: title,
          description: 'Immerse yourself in the best of Kuala Lumpur with our '
              'curated selection of KL Highlights. Start planning your trip '
              'today!',
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          height: 144 + 12,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.page, 0, AppSpacing.page, 12),
            itemCount: highlights.length,
            separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
            itemBuilder: (context, i) => _ImageCard(
              width: 224,
              height: 144,
              image: highlights[i].image,
              onTap: highlights[i].onTap,
              title: highlights[i].title,
            ),
          ),
        ),
      ],
    );
  }
}

class _ImageCard extends StatelessWidget {
  const _ImageCard({
    required this.width,
    required this.height,
    required this.image,
    required this.title,
    required this.onTap,
  });

  final double width;
  final double height;
  final String image;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final radius = BorderRadius.circular(AppRadius.xl);
    return Semantics(
      button: true,
      label: title,
      excludeSemantics: true,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          borderRadius: radius,
          // Design: 0 4px 20px rgba(27,31,94,0.08)
          boxShadow: const [
            BoxShadow(
                color: Color(0x141B1F5E), offset: Offset(0, 4), blurRadius: 20),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(color: c.surfaceContainerHigh),
              if (image.isNotEmpty)
                CachedNetworkImage(
                  cacheManager: AppImageCache.instance,
                  imageUrl: image,
                  fit: BoxFit.cover,
                  memCacheWidth: AppImageCache.coverCacheWidth(context,
                      width: width, height: height),
                  errorWidget: (_, __, ___) => const SizedBox.shrink(),
                ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Color(0xBF000000),
                      Color(0x40000000),
                      Color(0x00000000),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: AppSpacing.md,
                right: AppSpacing.md,
                bottom: AppSpacing.md,
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.textTheme.titleMedium
                      ?.copyWith(color: BrandConfig.onNavy),
                ),
              ),
              Material(
                type: MaterialType.transparency,
                child: InkWell(onTap: onTap),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ----------------------------------------------------------- Insider picks

/// Design section 8b: big image cards with a title. The API only has an
/// image and a content key per pick, so there's no description and no
/// "Exclusive" / "Insider" badge (nothing in the data says which is which).
class HomeInsiderPicksSection extends StatelessWidget {
  const HomeInsiderPicksSection({
    super.key,
    required this.status,
    required this.picks,
    required this.titleOf,
    required this.onOpen,
    required this.onSeeAll,
  });

  final SectionStatus status;
  final List<InsiderPick> picks;
  final String Function(InsiderPick pick) titleOf;
  final ValueChanged<InsiderPick> onOpen;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    if (status == SectionStatus.failed) return const SizedBox.shrink();
    if (status == SectionStatus.ready && picks.isEmpty) {
      return const SizedBox.shrink();
    }
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeSectionHeader(title: 'Insider picks', onSeeAll: onSeeAll),
        const SizedBox(height: AppSpacing.sm),
        if (status == SectionStatus.loading)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.page),
            child: HomeSkeleton(height: 240),
          )
        else
          for (final pick in picks)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page, 0, AppSpacing.page, AppSpacing.lg),
              child: HomeCard(
                padding: EdgeInsets.zero,
                semanticLabel: titleOf(pick),
                onTap: pick.category == null ? null : () => onOpen(pick),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: 192,
                      child: pick.image.isEmpty
                          ? ColoredBox(color: c.surfaceContainerHigh)
                          : CachedNetworkImage(
                              cacheManager: AppImageCache.instance,
                              imageUrl: pick.image,
                              fit: BoxFit.cover,
                              memCacheWidth: AppImageCache.coverCacheWidth(
                                  context,
                                  width: MediaQuery.sizeOf(context).width,
                                  height: 192),
                              errorWidget: (_, __, ___) =>
                                  ColoredBox(color: c.surfaceContainerHigh),
                            ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Text(titleOf(pick),
                          style: text.titleLarge?.copyWith(color: c.onSurface)),
                    ),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}
