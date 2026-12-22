import 'package:flutter/material.dart';
import 'package:kltheguide/services/interstitial_ad_manager.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:kltheguide/core/cache/app_image_cache.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'constants/app_colors.dart';
import 'theme/app_component_colors.dart';
import 'theme/app_surface.dart';
import 'generated/l10n.dart';
import 'bookmarks_page.dart';
import 'camera_scanner_page.dart';
import 'travel_buddy_page.dart';
import 'contact_us.dart';
import 'notification_inbox_page.dart';
import 'search_page.dart';
import 'services/api_service.dart';
import 'services/url_service.dart';
import 'services/weather_service.dart';
import 'travel_tools_page.dart';
import 'package:kltheguide/features/trip/my_trip_page.dart';
import 'widgets/home_banner_carousel.dart';
import 'widgets/action_card.dart';
import 'widgets/guidebook_chip.dart';
import 'widgets/purchase_book_popup.dart' show kPurchaseRoute;
import 'widgets/ad_overlap.dart';
import 'widgets/app_banner_ad.dart';
import 'widgets/travel_buddy_button.dart';
import 'widgets/responsive_grid.dart';

// Redesigned Home tab (magazine-style greeting + weather + highlight cards).
// Kept alongside the classic `HomeScreen` in home_page.dart — see the
// "Home Design" toggle in Settings, which lets users switch back instantly.
class HomeScreenV2 extends StatefulWidget {
  final ValueChanged<int>? onNavigateToTab;

  /// Owned by the main screen so its AppBar logo can scroll Home to the top
  /// and show a divider once Home is scrolled.
  final ScrollController? scrollController;

  /// False inside the app shell, which shows its own Travel Buddy button
  /// on every tab.
  final bool showTravelBuddyButton;

  const HomeScreenV2({
    super.key,
    this.onNavigateToTab,
    this.scrollController,
    this.showTravelBuddyButton = true,
  });

  @override
  State<HomeScreenV2> createState() => _HomeScreenV2State();
}

class _HomeScreenV2State extends State<HomeScreenV2> {
  Map<String, dynamic> _siteInfo = {};
  WeatherInfo? _weather;
  bool _weatherFailed = false;

  static const List<String> _highlightsKeys = [
    'glance',
    'getaround',
    'traveltips'
  ];
  static const List<String> _recommendationsKeys = [
    'explorekl',
    'shop',
    'stay',
    'spa',
    'medical',
    'beyondkl',
  ];

  // appHomeHighlights/appHomeRecommendations' backing DB tables don't exist
  // on the live server (never migrated), so these card images are hardcoded
  // from kltheguide.com.my's own homepage rather than fetched.
  static const Map<String, dynamic> _highlightsImages = {
    'glance':
        'https://new.kltheguide.com.my/assets/img/highlights/kl@aglance.jpg',
    'getaround':
        'https://new.kltheguide.com.my/assets/img/highlights/gettingaroundkl.jpg',
    'traveltips':
        'https://new.kltheguide.com.my/assets/img/highlights/traveltips.jpg',
  };
  static const Map<String, dynamic> _recommendationsImages = {
    'explorekl':
        'https://new.kltheguide.com.my/assets/img/recommendation/ExploringKL.jpg',
    'shop':
        'https://new.kltheguide.com.my/assets/img/recommendation/ShopLikeLocal.jpg',
    'stay':
        'https://new.kltheguide.com.my/assets/img/recommendation/PlaceToStay.jpg',
    'spa':
        'https://new.kltheguide.com.my/assets/img/recommendation/SpaTime.jpg',
    'medical':
        'https://new.kltheguide.com.my/assets/img/recommendation/MedicalTourism.jpg',
    'beyondkl':
        'https://new.kltheguide.com.my/assets/img/recommendation/BeyondKL.jpg',
  };

  @override
  void initState() {
    super.initState();
    fetchSiteInfo().then((info) {
      if (mounted) setState(() => _siteInfo = info);
    }).catchError((_) {});
    WeatherService.fetchKLWeather().then((w) {
      if (mounted) setState(() => _weather = w);
    }).catchError((_) {
      if (mounted) setState(() => _weatherFailed = true);
    });
  }

  void _launchSocial(String key, {String Function(String)? transform}) {
    final raw = field(_siteInfo, key);
    if (raw.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Link unavailable, please try again later.')),
      );
      return;
    }
    UrlService.launchURL(transform != null ? transform(raw) : raw);
  }

  void _openHighlight(int index, List<String> titles) {
    pushNamedWithAd(context, '/highlights-$index',
        arguments: {'index': index, 'titles': titles});
  }

  void _openRecommendation(int index, List<String> titles) {
    pushNamedWithAd(context, '/rmd-$index',
        arguments: {'index': index, 'titles': titles});
  }

  @override
  Widget build(BuildContext context) {
    final palette = HomePalette.of(context);

    final titlesHighlights = [
      S.of(context).klAtAGlance,
      S.of(context).gettingAroundKL,
      S.of(context).travelTips,
    ];
    final titlesRmd = [
      S.of(context).exploreKL,
      S.of(context).shopLikeLocals,
      S.of(context).placesToStay,
      S.of(context).spaTime,
      S.of(context).medicalTourism,
      S.of(context).beyondKL,
    ];
    final highlightImages =
        _highlightsKeys.map((k) => field(_highlightsImages, k)).toList();
    final rmdImages = _recommendationsKeys
        .map((k) => field(_recommendationsImages, k))
        .toList();

    // Side gutter scales a little with screen width: tight on small phones,
    // roomier on tablets, while content is capped so it never stretches
    // edge-to-edge on very wide screens.
    final screenWidth = MediaQuery.sizeOf(context).width;
    final gutter = screenWidth < 360 ? 12.0 : 16.0;

    return Scaffold(
      backgroundColor: palette.background,
      body: Stack(
        children: [
          SingleChildScrollView(
            controller: widget.scrollController,
            // Bottom padding = button offset + button height + 16, so every
            // item (incl. the banner) can scroll fully clear above it.
            padding: EdgeInsets.fromLTRB(gutter, 8, gutter,
                TravelBuddyButton.contentBottomPadding(context)),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTopSection(palette),
                    const SizedBox(height: 16),
                    _buildQuickAccess(palette),
                    // Inline banner: 12px below the cards, then the usual
                    // 20px gap; takes no space until an ad loads.
                    const AppBannerAd(padding: EdgeInsets.only(top: 12)),
                    const SizedBox(height: 20),
                    _buildSectionTitle(S.of(context).klHighlights, palette),
                    const SizedBox(height: 10),
                    _buildHighlightsGrid(
                        highlightImages, titlesHighlights, palette),
                    const SizedBox(height: 20),
                    _buildSectionTitle(S.of(context).recommendations, palette),
                    const SizedBox(height: 10),
                    _buildRecommendationsGrid(rmdImages, titlesRmd, palette),
                    const SizedBox(height: 20),
                    _buildSectionTitle('Stay Connected', palette),
                    const SizedBox(height: 10),
                    _buildStayConnected(palette),
                  ],
                ),
              ),
            ),
          ),
          if (widget.showTravelBuddyButton)
          Positioned(
            right: gutter,
            bottom: TravelBuddyButton.bottomOffset,
            // Hidden while it would cover the AdMob banner.
            child: AdAvoidingFloating(
              child: TravelBuddyButton(
                palette: palette,
                maxWidth: screenWidth - gutter * 2,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const TravelBuddyPage()),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Top of Home: search bar (full width), then the banner carousel 12px
  // below it, then the camera + weather row. The logo lives in the AppBar.
  Widget _buildTopSection(HomePalette palette) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSearchBar(palette),
        // Collapses to nothing (gap included) when there are no banners, so
        // the camera + weather row moves up under the search bar.
        const HomeBannerCarousel(padding: EdgeInsets.only(top: 12)),
        const SizedBox(height: 10),
        Row(
          children: [
            _buildScanButton(palette),
            const SizedBox(width: 10),
            Expanded(child: _buildWeatherAndGuidebook(palette)),
          ],
        ),
      ],
    );
  }

  /// Weather chip, 8px gap, then the "Get the Guidebook" chip filling the
  /// rest of the row at the weather chip's height. The weather chip keeps
  /// its natural width (max 200) but gives way, ellipsizing its text, so the
  /// guidebook chip always keeps a usable minimum width.
  Widget _buildWeatherAndGuidebook(HomePalette palette) {
    final compact = MediaQuery.sizeOf(context).width < 380;
    return LayoutBuilder(builder: (context, constraints) {
      const gap = 8.0;
      final minGuidebook = compact ? 112.0 : 150.0;
      final weatherMax =
          (constraints.maxWidth - gap - minGuidebook).clamp(0.0, 200.0);
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Centered so the stretch doesn't change the weather chip.
            Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: weatherMax),
                child: _buildWeatherCard(palette),
              ),
            ),
            const SizedBox(width: gap),
            Expanded(
              child: GuidebookChip(
                compact: compact,
                // Same destination as the physical-copy popup's "Buy Now".
                onTap: () => Navigator.of(context).pushNamed(kPurchaseRoute),
              ),
            ),
          ],
        ),
      );
    });
  }

  static const double _searchBarHeight = 52;

  Widget _buildSearchBar(HomePalette palette) {
    // A tappable "fake" search bar, not a real text field — matches the
    // pattern used by Maps/Airbnb: opens SearchPage with its own field
    // already focused, and Hero-flies into that page's real search bar so
    // the transition reads as one continuous element rather than a new page.
    return Hero(
      tag: 'home-search-bar',
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SearchPage()),
          ),
          child: Semantics(
            button: true,
            label: 'Search shops, stays, spas, medical tourism, and Beyond KL',
            child: Container(
              height: _searchBarHeight,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: AppSurface.decoration(context,
                  borderRadius: BorderRadius.circular(16)),
              foregroundDecoration: AppSurface.outline(context,
                  borderRadius: BorderRadius.circular(16)),
              child: Row(
                children: [
                  Icon(Icons.search, color: palette.textSecondary, size: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    // Never truncated: on very narrow widths or large font
                    // settings the placeholder scales down instead.
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Search shops, stays, spas…',
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                            color: palette.textSecondary, fontSize: 14.5),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildScanButton(HomePalette palette) {
    return Tooltip(
      message: 'Scan a landmark',
      child: AppSurfaceCard(
        circle: true,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CameraScannerPage()),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(13),
            child:
                Icon(Icons.camera_alt_rounded, color: palette.accent, size: 21),
          ),
        ),
      ),
    );
  }

  void _showForecastSheet(HomePalette palette) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: palette.card,
      builder: (_) => _ForecastSheet(palette: palette),
    );
  }

  Widget _buildWeatherCard(HomePalette palette) {
    final weather = _weather;
    return Material(
      color: palette.card,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => _showForecastSheet(palette),
        child: Semantics(
          button: true,
          label: 'Weather, view 6-day forecast',
          child: Container(
            constraints: const BoxConstraints(maxWidth: 200),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: AppSurface.decoration(context,
                borderRadius: BorderRadius.circular(20)),
            foregroundDecoration: AppSurface.outline(context,
                borderRadius: BorderRadius.circular(20)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(weather?.icon ?? Icons.wb_cloudy_outlined,
                    color: palette.accent, size: 24),
                const SizedBox(width: 8),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Kuala Lumpur',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12.5,
                          color: palette.textPrimary,
                        ),
                      ),
                      Text(
                        weather != null
                            ? '${weather.temperatureC.round()}°C, ${weather.description}'
                            : (_weatherFailed ? 'Unavailable' : 'Loading…'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 11.5, color: palette.textSecondary),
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

  Widget _buildSectionTitle(String text, HomePalette palette) {
    return Text(
      text,
      style: TextStyle(
        fontFamily: 'Raleway',
        fontSize: 21,
        fontWeight: FontWeight.w800,
        color: palette.textPrimary,
      ),
    );
  }

  Widget _buildHighlightsGrid(
      List<String> images, List<String> titles, HomePalette palette) {
    // Defensive fallback: if the backend ever returns a different item
    // count, degrade to a simple stacked list instead of an index error.
    if (images.length < 3 || titles.length < 3) {
      return Column(
        children: [
          for (int i = 0; i < images.length; i++) ...[
            if (i != 0) const SizedBox(height: 12),
            SizedBox(
              height: 180,
              width: double.infinity,
              child: _HighlightTile(
                imageUrl: images[i],
                title: titles.length > i ? titles[i] : '',
                titleFontSize: 16,
                palette: palette,
                onTap: () => _openHighlight(i, titles),
              ),
            ),
          ],
        ],
      );
    }
    // Height follows the available width so the mosaic keeps its shape on
    // small phones and doesn't become a thin strip on tablets.
    return LayoutBuilder(
      builder: (context, constraints) => SizedBox(
      height: (constraints.maxWidth * 0.68).clamp(200.0, 380.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 6,
            child: _HighlightTile(
              imageUrl: images[0],
              title: titles[0],
              titleFontSize: 19,
              palette: palette,
              onTap: () => _openHighlight(0, titles),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 5,
            child: Column(
              children: [
                Expanded(
                  child: _HighlightTile(
                    imageUrl: images[1],
                    title: titles[1],
                    titleFontSize: 14,
                    palette: palette,
                    onTap: () => _openHighlight(1, titles),
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: _HighlightTile(
                    imageUrl: images[2],
                    title: titles[2],
                    titleFontSize: 14,
                    palette: palette,
                    onTap: () => _openHighlight(2, titles),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
    );
  }

  // Recommendations as a static grid of cards (no horizontal slider), styled
  // like the website: photo card with a white label pill + accent arrow
  // anchored to the bottom. Uses the shared ResponsiveGrid breakpoints
  // (2 / 3 / 4 columns), so it matches the category pages.
  Widget _buildRecommendationsGrid(
      List<String> images, List<String> titles, HomePalette palette) {
    const spacing = 10.0;
    return LayoutBuilder(
      builder: (context, constraints) {
        final tileWidth =
            ResponsiveGrid.tileWidthFor(constraints.maxWidth, spacing: spacing);
        return ResponsiveGrid(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          spacing: spacing,
          // Slightly taller cards on narrow tiles so the photo still reads.
          childAspectRatio: tileWidth < 200 ? 1.15 : 1.5,
          itemCount: images.length,
          itemBuilder: (context, index, _) => _RecommendationCard(
            imageUrl: images[index],
            title: titles.length > index ? titles[index] : '',
            palette: palette,
            onTap: () => _openRecommendation(index, titles),
          ),
        );
      },
    );
  }

  // Frequently-used features get a first-class spot on Home instead of being
  // buried in the shared ⋮ menu — Home is always one tap away via the
  // bottom nav, so this costs nothing extra for the common case.
  Widget _buildQuickAccess(HomePalette palette) {
    final colors = Theme.of(context).extension<AppComponentColors>()!;
    final actions = <(IconData, String, VoidCallback, ActionCardColors)>[
      (
        Icons.card_travel,
        'My Trip',
        () => MyTripPage.open(context),
        colors.myTrip,
      ),
      (
        Icons.bookmark_outline,
        'Saved',
        () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const BookmarkPage()),
            ),
        colors.saved,
      ),
      (
        Icons.explore_outlined,
        'Tools',
        () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const TravelToolsPage()),
            ),
        colors.tools,
      ),
      (
        Icons.notifications_none_rounded,
        'Alerts',
        () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NotificationInboxPage()),
            ),
        colors.alerts,
      ),
    ];
    return _buildActionRow(actions);
  }

  Widget _buildStayConnected(HomePalette palette) {
    final colors = Theme.of(context).extension<AppComponentColors>()!;
    final actions = <(IconData, String, VoidCallback, ActionCardColors)>[
      (
        FontAwesomeIcons.instagram,
        'Instagram',
        () => _launchSocial('instagram_url'),
        colors.instagram,
      ),
      (
        FontAwesomeIcons.whatsapp,
        'WhatsApp',
        () => _launchSocial('whatsapp', transform: whatsappUri),
        colors.whatsapp,
      ),
      (
        Icons.support_agent_rounded,
        'Support',
        () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ContactUsPage()),
            ),
        colors.support,
      ),
    ];
    return _buildActionRow(actions);
  }

  Widget _buildActionRow(
    List<(IconData, String, VoidCallback, ActionCardColors)> actions,
  ) {
    return Row(
      children: [
        for (int i = 0; i < actions.length; i++) ...[
          if (i != 0) const SizedBox(width: 10),
          Expanded(
            child: ActionCard(
              icon: actions[i].$1,
              label: actions[i].$2,
              onTap: actions[i].$3,
              backgroundColor: actions[i].$4.background,
              borderColor: actions[i].$4.border,
              iconColor: actions[i].$4.icon,
              iconCircleColor: actions[i].$4.iconCircle,
              labelColor: actions[i].$4.label,
            ),
          ),
        ],
      ],
    );
  }
}

class _HighlightTile extends StatelessWidget {
  final String imageUrl;
  final String title;
  final VoidCallback onTap;
  final HomePalette palette;
  final double titleFontSize;

  const _HighlightTile({
    required this.imageUrl,
    required this.title,
    required this.onTap,
    required this.palette,
    this.titleFontSize = 16,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: palette.card,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            LayoutBuilder(
              builder: (context, box) => CachedNetworkImage(
                cacheManager: AppImageCache.instance,
                imageUrl: imageUrl,
                fit: BoxFit.cover,
                memCacheWidth: AppImageCache.coverCacheWidth(context,
                    width: box.maxWidth, height: box.maxHeight),
                placeholder: (context, url) => Container(color: palette.card),
                errorWidget: (context, url, error) => Container(
                  color: palette.card,
                  child: Icon(Icons.image_not_supported_outlined,
                      color: palette.textSecondary),
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.78)
                  ],
                  stops: const [0.35, 1.0],
                ),
              ),
            ),
            Positioned(
              left: 14,
              right: 14,
              bottom: 14,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Raleway',
                      color: Colors.white,
                      fontSize: titleFontSize,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: palette.accent,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      S.of(context).readMore,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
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

// Website-style recommendation card: full-bleed photo, rounded corners, and a
// compact white label pill with an accent "open" icon at the bottom centre.
class _RecommendationCard extends StatelessWidget {
  final String imageUrl;
  final String title;
  final VoidCallback onTap;
  final HomePalette palette;

  const _RecommendationCard({
    required this.imageUrl,
    required this.title,
    required this.onTap,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: title,
      child: Material(
        color: palette.card,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        elevation: 1,
        shadowColor: Colors.black26,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CachedNetworkImage(
                cacheManager: AppImageCache.instance,
                imageUrl: imageUrl,
                fit: BoxFit.cover,
                memCacheWidth: 600,
                placeholder: (context, url) => Container(color: palette.card),
                errorWidget: (context, url, error) => Container(
                  color: palette.card,
                  child: Icon(Icons.image_not_supported_outlined,
                      color: palette.textSecondary),
                ),
              ),
              Positioned(
                left: 8,
                right: 8,
                bottom: 10,
                child: Center(
                  child: ExcludeSemantics(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 5),
                            // Secondary small card style: white + soft
                            // shadow (light), outlined surface (dark).
                            decoration: AppSurface.decoration(context,
                                borderRadius: const BorderRadius.horizontal(
                                    left: Radius.circular(6))),
                            foregroundDecoration: AppSurface.outline(context,
                                borderRadius: const BorderRadius.horizontal(
                                    left: Radius.circular(6))),
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: palette.textPrimary,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 5, vertical: 4),
                          decoration: BoxDecoration(
                            color: palette.accent,
                            borderRadius: const BorderRadius.horizontal(
                                right: Radius.circular(6)),
                          ),
                          child: const Icon(Icons.open_in_new_rounded,
                              color: Colors.white, size: 15),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Entry point to the AI chat: KL The Guide logo + "Chat with Travel Buddy".
// Shrinks its label (never overflows) on narrow screens.
class _ForecastSheet extends StatefulWidget {
  final HomePalette palette;

  const _ForecastSheet({required this.palette});

  @override
  State<_ForecastSheet> createState() => _ForecastSheetState();
}

class _ForecastSheetState extends State<_ForecastSheet> {
  List<DailyForecast>? _forecast;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    WeatherService.fetchKLForecast().then((forecast) {
      if (mounted) setState(() => _forecast = forecast);
    }).catchError((_) {
      if (mounted) setState(() => _error = true);
    });
  }

  String _weekday(DateTime date) {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return names[date.weekday - 1];
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.palette;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '6-Day Forecast · Kuala Lumpur',
              style: TextStyle(
                fontFamily: 'Raleway',
                fontWeight: FontWeight.w800,
                fontSize: 17,
                color: palette.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            if (_error)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  'Could not load the forecast. Try again later.',
                  style: TextStyle(color: palette.textSecondary),
                ),
              )
            else if (_forecast == null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Center(
                    child: CircularProgressIndicator(color: palette.accent)),
              )
            else
              for (final day in _forecast!)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 44,
                        child: Text(
                          _weekday(day.date),
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: palette.textPrimary,
                          ),
                        ),
                      ),
                      Icon(day.icon, color: palette.accent, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          day.description,
                          style: TextStyle(
                              color: palette.textSecondary, fontSize: 13.5),
                        ),
                      ),
                      Text(
                        '${day.maxC.round()}° / ${day.minC.round()}°',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: palette.textPrimary,
                        ),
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

// User-selectable accent color for HomePalette (see Settings > Appearance).
// Blue is the default; Coral is the original hue the cream/coral redesign
// shipped with. Each preset carries a light- and dark-mode variant so it
// keeps the same lightness/contrast relationship the original coral did.
enum AccentPreset {
  blue,
  coral,
  green,
  purple,
  teal;

  String get label => switch (this) {
        AccentPreset.blue => 'Blue',
        AccentPreset.coral => 'Coral',
        AccentPreset.green => 'Green',
        AccentPreset.purple => 'Purple',
        AccentPreset.teal => 'Teal',
      };

  Color get lightAccent => switch (this) {
        AccentPreset.blue => AppColors.brandAccent,
        AccentPreset.coral => AppColors.accentCoralLight,
        AccentPreset.green => AppColors.accentGreenLight,
        AccentPreset.purple => AppColors.accentPurpleLight,
        AccentPreset.teal => AppColors.accentTealLight,
      };

  Color get darkAccent => switch (this) {
        AccentPreset.blue => AppColors.brandAccentDarkMode,
        AccentPreset.coral => AppColors.accentCoralDark,
        AccentPreset.green => AppColors.accentGreenDark,
        AccentPreset.purple => AppColors.accentPurpleDark,
        AccentPreset.teal => AppColors.accentTealDark,
      };
}

// Exposes the app-wide accent preset (set via Settings > Appearance) to
// every screen that reads `HomePalette.of(context)`. Lives above
// `MaterialApp` in main.dart's `_MyAppState.build()`.
class AccentScope extends InheritedWidget {
  final AccentPreset preset;

  const AccentScope({super.key, required this.preset, required super.child});

  static AccentPreset of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AccentScope>();
    return scope?.preset ?? AccentPreset.blue;
  }

  @override
  bool updateShouldNotify(AccentScope oldWidget) => oldWidget.preset != preset;
}

class HomePalette {
  final Color background;
  final Color card;
  final Color textPrimary;
  final Color textSecondary;
  final Color accent;

  const HomePalette({
    required this.background,
    required this.card,
    required this.textPrimary,
    required this.textSecondary,
    required this.accent,
  });

  factory HomePalette.of(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final preset = AccentScope.of(context);
    final accent = isDark ? preset.darkAccent : preset.lightAccent;

    if (isDark) {
      return HomePalette(
        background: AppColors.pageBackgroundDark,
        card: AppColors.surfaceDark,
        textPrimary: const Color(0xFFF5EFE6),
        textSecondary: const Color(0xFFBBB2A4),
        accent: accent,
      );
    }
    return HomePalette(
      background: AppColors.pageBackgroundLight,
      card: AppColors.surfaceLight,
      textPrimary: const Color(0xFF2B2420),
      textSecondary: const Color(0xFF7A7168),
      accent: accent,
    );
  }
}
