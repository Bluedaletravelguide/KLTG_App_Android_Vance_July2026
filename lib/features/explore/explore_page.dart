import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:kltheguide/blog_page.dart' show ArticlePage;
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/data/models/explore_item.dart';
import 'package:kltheguide/features/explore/explore_catalog.dart';
import 'package:kltheguide/features/explore/explore_view_model.dart';
import 'package:kltheguide/features/explore/widgets/explore_grid.dart';
import 'package:kltheguide/features/explore/widgets/explore_header.dart';
import 'package:kltheguide/features/shell/shell_view_model.dart';
import 'package:kltheguide/features/place/place_detail_page.dart';
import 'package:kltheguide/generated/l10n.dart';
import 'package:kltheguide/services/interstitial_ad_manager.dart';
import 'package:kltheguide/features/trip/my_trip_page.dart';
import 'package:kltheguide/widgets/app_banner_ad.dart';
import 'package:provider/provider.dart';

/// The Explore tab (design: docs/design/explore/08_explore.html): category
/// tabs, sub-category chips and a photo grid.
///
/// Opens on the tab and chip asked for with `ShellViewModel.openExplore`
/// (Home's category tiles), and follows later requests while it is alive.
class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  late final ExploreViewModel _vm;

  /// Null when shown outside the app shell (tests).
  ShellViewModel? _shell;
  int _handledRequest = 0;

  @override
  void initState() {
    super.initState();
    try {
      _shell = context.read<ShellViewModel>();
    } on ProviderNotFoundException {
      _shell = null;
    }
    final shell = _shell;
    _handledRequest = shell?.exploreRequest ?? 0;
    _vm = ExploreViewModel(
      repository: context.read(),
      initial: shell?.exploreTarget,
    );
    shell?.addListener(_onShellChanged);
  }

  void _onShellChanged() {
    final shell = _shell!;
    final target = shell.exploreTarget;
    if (shell.exploreRequest == _handledRequest || target == null) return;
    _handledRequest = shell.exploreRequest;
    _vm.open(target);
  }

  @override
  void dispose() {
    _shell?.removeListener(_onShellChanged);
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _vm,
      child: const _ExploreView(),
    );
  }
}

class _ExploreView extends StatelessWidget {
  const _ExploreView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ExploreViewModel>();

    return ColoredBox(
      color: context.tokenColors.surface,
      child: Column(
        children: [
          ExploreHeader(
            tab: vm.tab,
            chips: vm.chips,
            selectedChipId: vm.chip.id,
            onTabSelected: vm.selectTab,
            onChipSelected: vm.selectChip,
            onMyTrip: () => _openMyTrip(context),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: vm.refresh,
              child: _ExploreGrid(
                // A new scroll view per tab and chip: starts at the top.
                key: ValueKey('${vm.tab.name}/${vm.chip.id}'),
                tab: vm.tab,
                grid: vm.grid,
                onRetry: vm.retry,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openMyTrip(BuildContext context) => MyTripPage.open(context);
}

class _ExploreGrid extends StatelessWidget {
  const _ExploreGrid({
    super.key,
    required this.tab,
    required this.grid,
    required this.onRetry,
  });

  /// The tab the cards belong to (category of the places opened).
  final ExploreTab tab;
  final ExploreGridState grid;
  final VoidCallback onRetry;

  /// Skeleton cards while loading (a full screen of them).
  static const _skeletonCount = 6;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    const padding = EdgeInsets.symmetric(
        horizontal: AppSpacing.page, vertical: AppSpacing.md);

    final slivers = <Widget>[
      switch (grid.status) {
        ExploreGridStatus.loading => SliverPadding(
            padding: padding,
            sliver: SliverGrid.builder(
              gridDelegate: exploreGridDelegate(context),
              itemCount: _skeletonCount,
              itemBuilder: (_, __) => const ExploreCardSkeleton(),
            ),
          ),
        ExploreGridStatus.empty => SliverFillRemaining(
            hasScrollBody: false,
            child: ExploreMessage(
              icon: Icons.travel_explore,
              message: s.exploreEmpty,
            ),
          ),
        ExploreGridStatus.error => SliverFillRemaining(
            hasScrollBody: false,
            child: ExploreMessage(
              icon: Icons.cloud_off_outlined,
              message: s.exploreLoadError,
              actionLabel: s.exploreRetry,
              onAction: onRetry,
            ),
          ),
        ExploreGridStatus.ready => SliverMainAxisGroup(
            slivers: [
              if (grid.isOffline)
                const SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                      AppSpacing.page, AppSpacing.md, AppSpacing.page, 0),
                  sliver: SliverToBoxAdapter(child: ExploreOfflineBanner()),
                ),
              SliverPadding(
                padding: padding,
                sliver: SliverGrid.builder(
                  gridDelegate: exploreGridDelegate(context),
                  // Two skeletons after the cards while more are coming.
                  itemCount:
                      grid.entries.length + (grid.isLoadingMore ? 2 : 0),
                  itemBuilder: (context, i) => i < grid.entries.length
                      ? _card(context, grid.entries[i])
                      : const ExploreCardSkeleton(),
                ),
              ),
              const SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.page),
                sliver: SliverToBoxAdapter(child: AppBannerAd()),
              ),
            ],
          ),
      },
      // Clear of the Travel Buddy button.
      const SliverToBoxAdapter(child: SizedBox(height: 96)),
    ];

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: slivers,
    );
  }

  Widget _card(BuildContext context, ExploreEntry entry) {
    final s = S.of(context);
    final item = entry.item;
    return ExploreCard(
      title: _titleOf(s, item),
      subtitle: _subtitleOf(context, entry),
      image: item.image,
      onTap: () => _open(context, entry),
    );
  }

  static String _titleOf(S s, ExploreItem item) =>
      switch (item.highlightKey) {
        'glance' => s.klAtAGlance,
        'getaround' => s.gettingAroundKL,
        'traveltips' => s.travelTips,
        _ => item.title,
      };

  /// "Bukit Bintang · Street Food"; for blog posts, the date.
  static String _subtitleOf(BuildContext context, ExploreEntry entry) {
    final item = entry.item;
    final label = entry.source.label(S.of(context));
    final String lead;
    if (item.kind == ExploreItemKind.blogPost) {
      final date = item.published;
      lead = date == null
          ? ''
          : DateFormat.yMMMd(Localizations.localeOf(context).toString())
              .format(date.toLocal());
    } else {
      lead = item.shortLocation;
    }
    return lead.isEmpty ? label : '$lead · $label';
  }

  /// Opens the item's page: the place detail page, a highlights page or
  /// a blog article.
  void _open(BuildContext context, ExploreEntry entry) {
    final item = entry.item;
    switch (item.kind) {
      case ExploreItemKind.place:
        pushWithAd(
          context,
          PlaceDetailPage.route(item.toPlace(
            category: tab.placeCategory,
            subCategory: entry.source.label(S.of(context)),
          )),
        );
      case ExploreItemKind.highlight:
        final s = S.of(context);
        pushNamedWithAd(
          context,
          '/highlights-${item.highlightIndex}',
          arguments: {
            'index': item.highlightIndex,
            'titles': [s.klAtAGlance, s.gettingAroundKL, s.travelTips],
          },
        );
      case ExploreItemKind.blogPost:
        pushWithAd(
          context,
          MaterialPageRoute(
            settings: const RouteSettings(name: '/explore/blog-post'),
            builder: (_) => ArticlePage(article: item.article),
          ),
        );
    }
  }
}
