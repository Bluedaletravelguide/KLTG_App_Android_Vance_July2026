import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:kltheguide/core/cache/app_image_cache.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:kltheguide/data/services/analytics_service.dart';
import 'package:kltheguide/models/home_banner.dart';
import 'package:kltheguide/services/api_service.dart';
import 'package:kltheguide/services/ad_coordinator.dart';
import 'package:kltheguide/services/url_service.dart';
import 'package:kltheguide/theme/app_component_colors.dart';
import 'package:provider/provider.dart';

/// Auto-sliding banner carousel at the top of the Home tab.
///
/// Fetches `appHomeBanners` once. Takes no space at all (including its
/// bottom gap) while loading, when the list is empty, when the request
/// fails, or when every image fails to load.
class HomeBannerCarousel extends StatefulWidget {
  /// Space around the carousel + dots; only applied while it's visible, so
  /// a hidden carousel leaves no gap.
  final EdgeInsets padding;

  const HomeBannerCarousel({
    super.key,
    this.padding = const EdgeInsets.only(bottom: 12),
  });

  @override
  State<HomeBannerCarousel> createState() => _HomeBannerCarouselState();
}

class _HomeBannerCarouselState extends State<HomeBannerCarousel> {
  static const Duration _autoPlayInterval = Duration(seconds: 5);

  /// Banner artwork is 1200×600.
  static const double _aspectRatio = 2 / 1;
  static const double _radius = 16;

  /// On screens at least this wide the banner height is capped, and the
  /// carousel (kept at 2:1) is centered.
  static const double _wideScreenWidth = 600;
  static const double _wideScreenMaxHeight = 240;

  /// Banners whose impression was already sent this app session, so
  /// rebuilding or revisiting Home doesn't count them again.
  static final Set<String> _impressionsSent = {};

  List<HomeBanner> _banners = const [];
  final Set<String> _failedImages = {};
  final Set<String> _loadedImages = {};
  int _current = 0;

  /// Auto-slide pauses while a full-screen ad (interstitial or app open)
  /// is showing.
  final ValueNotifier<bool> _adShowing =
      AdCoordinator.instance.isShowingFullScreenAd;

  void _onAdShowingChanged() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _adShowing.addListener(_onAdShowingChanged);
    fetchHomeBanners().then((banners) {
      if (mounted) setState(() => _banners = banners);
    }).catchError((_) {
      // Request failed: stay hidden.
    });
  }

  @override
  void dispose() {
    _adShowing.removeListener(_onAdShowingChanged);
    super.dispose();
  }

  List<HomeBanner> get _visible =>
      _banners.where((b) => !_failedImages.contains(b.image)).toList();

  static String _key(HomeBanner b) => '${b.name}|${b.filename}';

  /// Counts an impression once the current slide's image is on screen.
  void _maybeTrackImpression() {
    if (!mounted) return;
    final visible = _visible;
    if (_current >= visible.length) return;
    final banner = visible[_current];
    if (!_loadedImages.contains(banner.image)) return;
    if (_impressionsSent.add(_key(banner))) {
      postHomeBannerStat(banner, clicked: false);
      _analytics?.logBannerImpression(banner.name);
    }
  }

  /// Null where no provider is above this widget (e.g. widget tests).
  AnalyticsService? get _analytics {
    try {
      return context.read<AnalyticsService>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  void _onImageLoaded(HomeBanner banner) {
    if (_loadedImages.add(banner.image)) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _maybeTrackImpression());
    }
  }

  void _onImageFailed(HomeBanner banner) {
    if (_failedImages.contains(banner.image)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_failedImages.add(banner.image)) return;
      setState(() => _current = 0);
      _maybeTrackImpression();
    });
  }

  void _onTap(HomeBanner banner) {
    final url = banner.url;
    if (url == null) return;
    postHomeBannerStat(banner, clicked: true);
    _analytics?.logBannerClick(banner.name);
    UrlService.launchURL(url).catchError((_) {});
  }

  @override
  Widget build(BuildContext context) {
    final visible = _visible;
    if (visible.isEmpty) return const SizedBox.shrink();

    final colors = Theme.of(context).extension<AppComponentColors>()!;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final multiple = visible.length > 1;

    return Padding(
      padding: widget.padding,
      child: LayoutBuilder(builder: (context, constraints) {
        var width = constraints.maxWidth;
        var height = width / _aspectRatio;
        if (screenWidth >= _wideScreenWidth) {
          height = math.min(height, _wideScreenMaxHeight);
          width = height * _aspectRatio;
        }
        return Center(
          child: SizedBox(
            width: width,
            child: _buildCarousel(visible, colors, height, multiple),
          ),
        );
      }),
    );
  }

  Widget _buildCarousel(List<HomeBanner> visible, AppComponentColors colors,
      double height, bool multiple) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CarouselSlider.builder(
          // Restart cleanly when a failed slide is dropped.
          key: ValueKey(visible.length),
          itemCount: visible.length,
          options: CarouselOptions(
            height: height,
            viewportFraction: 1,
            autoPlay: multiple && !_adShowing.value,
            autoPlayInterval: _autoPlayInterval,
            pauseAutoPlayOnTouch: true,
            enableInfiniteScroll: multiple,
            onPageChanged: (index, _) {
              setState(() => _current = index);
              _maybeTrackImpression();
            },
          ),
          itemBuilder: (context, index, _) =>
              _buildSlide(visible[index], colors, height),
        ),
        if (multiple) ...[
          const SizedBox(height: 8),
          _buildDots(visible.length, colors),
        ],
      ],
    );
  }

  Widget _buildSlide(
      HomeBanner banner, AppComponentColors colors, double height) {
    final cacheWidth = AppImageCache.coverCacheWidth(context,
        width: height * _aspectRatio, height: height);
    return Semantics(
      label: banner.name.isEmpty ? null : banner.name,
      button: banner.url != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: banner.url == null ? null : () => _onTap(banner),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(_radius),
          child: CachedNetworkImage(
            cacheManager: AppImageCache.instance,
            imageUrl: banner.image,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            memCacheWidth: cacheWidth,
            placeholder: (_, __) => ColoredBox(color: colors.bannerPlaceholder),
            imageBuilder: (_, image) {
              _onImageLoaded(banner);
              // The builder gets the full-size provider; decode at the
              // same width as memCacheWidth (same cache key).
              return Image(
                image: ResizeImage(image, width: cacheWidth),
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
              );
            },
            errorWidget: (_, __, ___) {
              _onImageFailed(banner);
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildDots(int count, AppComponentColors colors) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (int i = 0; i < count; i++)
          Container(
            width: 6,
            height: 6,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i == _current
                  ? colors.bannerDotActive
                  : colors.bannerDotInactive,
            ),
          ),
      ],
    );
  }
}
