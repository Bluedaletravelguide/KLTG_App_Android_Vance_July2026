import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:kltheguide/services/ad_config.dart';
import 'package:kltheguide/services/ad_coordinator.dart';
import 'package:kltheguide/widgets/ad_overlap.dart';

/// Inline AdMob anchored adaptive banner. One per screen, never inside a
/// dialog or overlay.
///
/// - Loads only while [AdCoordinator.adsEnabled] (consent + remote switch).
/// - Takes no space until an ad has loaded, then reserves exactly its
///   height plus [padding]; collapses back to zero if loading fails.
/// - Retries a failed load after 30s / 2 min / 5 min, then gives up for
///   this screen. Reloads if the available width changes (rotation, fold).
/// - Disposes its ad with the page.
/// - Registers its on-screen box with [AdOverlapRegistry] while visible, so
///   floating buttons ([AdAvoidingFloating]) get out of its way.
class AppBannerAd extends StatefulWidget {
  /// Space around the banner once it's shown; keeps it at least 8px from
  /// neighbouring tappable elements.
  final EdgeInsets padding;

  const AppBannerAd({
    super.key,
    this.padding = const EdgeInsets.symmetric(vertical: 8),
  });

  @override
  State<AppBannerAd> createState() => _AppBannerAdState();
}

class _AppBannerAdState extends State<AppBannerAd> {
  static const List<Duration> _retryDelays = [
    Duration(seconds: 30),
    Duration(minutes: 2),
    Duration(minutes: 5),
  ];

  final ValueNotifier<bool> _adsEnabled = AdCoordinator.instance.adsEnabled;

  /// On the box showing the ad; registered for overlap checks while loaded.
  final GlobalKey _adBoxKey = GlobalKey();
  ModalRoute<dynamic>? _route;

  BannerAd? _ad;
  bool _loaded = false;
  int? _width;
  int _failures = 0;
  Timer? _retryTimer;

  @override
  void initState() {
    super.initState();
    _adsEnabled.addListener(_onAdsEnabledChanged);
  }

  void _onAdsEnabledChanged() {
    if (!mounted) return;
    if (_adsEnabled.value) {
      final width = _width;
      if (width != null) _load(width);
    } else {
      _clear();
    }
  }

  void _onWidth(int width) {
    if (width <= 0 || width == _width) return;
    _width = width;
    _failures = 0;
    if (_adsEnabled.value) _load(width);
  }

  Future<void> _load(int width) async {
    _retryTimer?.cancel();
    AnchoredAdaptiveBannerAdSize? size;
    try {
      size = await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(
          width);
    } catch (_) {
      size = null;
    }
    if (!mounted || width != _width || !_adsEnabled.value) return;
    if (size == null) {
      _scheduleRetry();
      return;
    }

    _clear();
    final ad = BannerAd(
      adUnitId: AdConfig.bannerAdUnitId,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted || !identical(ad, _ad)) {
            ad.dispose();
            return;
          }
          _failures = 0;
          setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, _) {
          ad.dispose();
          if (!mounted || !identical(ad, _ad)) return;
          setState(() {
            _ad = null;
            _loaded = false;
          });
          _scheduleRetry();
        },
        // Tapping leaves for the advertiser; no app open ad on the return.
        onAdClicked: (_) => AdCoordinator.instance.markAdClicked(),
      ),
    );
    _ad = ad;
    ad.load();
  }

  void _scheduleRetry() {
    if (_failures >= _retryDelays.length) return; // give up on this screen
    final delay = _retryDelays[_failures++];
    _retryTimer?.cancel();
    _retryTimer = Timer(delay, () {
      final width = _width;
      if (mounted && width != null && _adsEnabled.value) _load(width);
    });
  }

  void _clear() {
    _retryTimer?.cancel();
    _ad?.dispose();
    _ad = null;
    if (_loaded && mounted) {
      setState(() => _loaded = false);
    } else {
      _loaded = false;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
  }

  void _syncOverlapRegistration() {
    if (_loaded && _ad != null) {
      AdOverlapRegistry.instance.register(_adBoxKey, _route);
    } else {
      AdOverlapRegistry.instance.unregister(_adBoxKey);
    }
  }

  @override
  void dispose() {
    AdOverlapRegistry.instance.unregister(_adBoxKey);
    _adsEnabled.removeListener(_onAdsEnabledChanged);
    _retryTimer?.cancel();
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final width = (constraints.maxWidth.isFinite
              ? constraints.maxWidth - widget.padding.horizontal
              : MediaQuery.sizeOf(context).width)
          .truncate();
      if (width != _width) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _onWidth(width);
        });
      }

      final ad = _ad;
      // Keep the overlap registry in step with what's actually shown.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _syncOverlapRegistration();
      });
      if (!_loaded || ad == null) return const SizedBox.shrink();
      return Padding(
        padding: widget.padding,
        child: Center(
          child: SizedBox(
            key: _adBoxKey,
            width: ad.size.width.toDouble(),
            height: ad.size.height.toDouble(),
            child: AdWidget(ad: ad),
          ),
        ),
      );
    });
  }
}

/// Puts an [AppBannerAd] at the top of a page body, directly below the
/// AppBar, scrolling away with the content (not pinned). Works with any
/// body built from a plain scrollable (list, grid, tabs of lists) that
/// doesn't set its own ScrollController.
class TopBannerAdLayout extends StatelessWidget {
  final Widget child;

  const TopBannerAdLayout({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return NestedScrollView(
      headerSliverBuilder: (_, __) =>
          const [SliverToBoxAdapter(child: AppBannerAd())],
      body: child,
    );
  }
}
