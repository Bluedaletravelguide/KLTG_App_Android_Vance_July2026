import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:kltheguide/core/cache/app_image_cache.dart';
import 'package:flutter/material.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/models/home_banner.dart';
import 'package:kltheguide/services/ad_coordinator.dart';
import 'package:kltheguide/services/url_service.dart';

/// The 16:9 banner carousel (design section 2): one slide at a time with
/// the next one peeking in from the right, snapping as you swipe, with page
/// dots underneath.
///
/// With more than one banner it slides on by itself every
/// [autoSlideInterval] and loops endlessly. Auto-slide pauses while a
/// finger is on it (resuming [autoSlideInterval] after release), and while
/// the carousel is not actually seen: scrolled off-screen, Home's tab or
/// route hidden, app in the background, a full-screen ad showing. It is off
/// while a screen reader is running.
///
/// Banners are the advertisers' own artwork, shown as-is (no text overlay:
/// the API sends no titles). [onShown] fires when the current slide's image
/// has loaded and the carousel is seen; it fires again for the same banner
/// when the loop comes back to it, so the receiver must de-duplicate (see
/// `HomeViewModel.bannerShown`). A tap is reported, then its link opens.
class HomeBannerStrip extends StatefulWidget {
  const HomeBannerStrip({
    super.key,
    required this.banners,
    required this.onShown,
    required this.onTapped,
  });

  final List<HomeBanner> banners;
  final ValueChanged<HomeBanner> onShown;
  final ValueChanged<HomeBanner> onTapped;

  /// Share of the width one slide takes; the rest shows the next slide.
  static const double viewportFraction = 0.88;

  static const Duration autoSlideInterval = Duration(seconds: 5);
  static const Duration _slideDuration = Duration(milliseconds: 450);

  /// The carousel counts as on screen when at least this share of its
  /// height is inside the scroll view.
  static const double _onScreenShare = 0.5;

  /// Endless looping: pages run from 0 up, and page `p` shows banner
  /// `p % count`. Starting this many loops in lets the user swipe back.
  static const int _startLoops = 1000;

  @override
  State<HomeBannerStrip> createState() => _HomeBannerStripState();
}

class _HomeBannerStripState extends State<HomeBannerStrip>
    with WidgetsBindingObserver {
  PageController? _controller;

  /// Whether [_controller] was made for an endless (several banners) list.
  bool _controllerLooping = false;

  /// The current page (not banner index: see [_index]).
  int _page = 0;
  final Set<String> _loaded = {};
  final Set<String> _failed = {};

  // ---- Auto-slide pause conditions
  Timer? _timer;
  final Set<int> _pointers = {};
  bool _tickersOn = true;
  bool _routeCurrent = true;
  bool _appResumed = true;
  bool _onScreen = false;
  bool _screenReader = false;
  final ValueNotifier<bool> _adShowing =
      AdCoordinator.instance.isShowingFullScreenAd;
  ScrollPosition? _scrollPosition;

  List<HomeBanner> get _visible =>
      widget.banners.where((b) => !_failed.contains(b.image)).toList();

  int _index(int count) => count == 0 ? 0 : _page % count;

  /// Whether the user can see the carousel right now.
  bool get _seen =>
      _tickersOn &&
      _routeCurrent &&
      _appResumed &&
      _onScreen &&
      !_adShowing.value;

  bool get _canAutoSlide =>
      _seen && _pointers.isEmpty && !_screenReader && _visible.length > 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final state = WidgetsBinding.instance.lifecycleState;
    _appResumed = state == null || state == AppLifecycleState.resumed;
    _adShowing.addListener(_onConditionsChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Off when Home's tab is hidden or a page is pushed over Home.
    _tickersOn = TickerMode.valuesOf(context).enabled;
    // Off under a dialog or sheet opened from Home.
    _routeCurrent = ModalRoute.isCurrentOf(context) ?? true;
    _screenReader = MediaQuery.accessibleNavigationOf(context);

    final position = Scrollable.maybeOf(context)?.position;
    if (position != _scrollPosition) {
      _scrollPosition?.removeListener(_checkOnScreen);
      _scrollPosition = position?..addListener(_checkOnScreen);
    }
    _onConditionsChanged();
  }

  @override
  void didUpdateWidget(HomeBannerStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The list may have gone from one banner to several, or back.
    WidgetsBinding.instance.addPostFrameCallback((_) => _onConditionsChanged());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _appResumed = state == AppLifecycleState.resumed;
    _onConditionsChanged();
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _adShowing.removeListener(_onConditionsChanged);
    _scrollPosition?.removeListener(_checkOnScreen);
    _controller?.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------ Visibility

  /// Recomputes [_onScreen] from where the carousel sits in the scroll
  /// view (no scroll view: on screen).
  void _checkOnScreen() {
    if (!mounted) return;
    final onScreen = _computeOnScreen();
    if (onScreen != _onScreen) {
      _onScreen = onScreen;
      _onConditionsChanged();
    }
  }

  bool _computeOnScreen() {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return false;
    if (box.size.height <= 0) return false;
    final scrollable = Scrollable.maybeOf(context);
    if (scrollable == null) return true;
    final viewport = scrollable.context.findRenderObject();
    if (viewport is! RenderBox || !viewport.attached || !viewport.hasSize) {
      return false;
    }
    final rect = box.localToGlobal(Offset.zero, ancestor: viewport) & box.size;
    final shown = rect.intersect(Offset.zero & viewport.size);
    if (shown.width <= 0 || shown.height <= 0) return false;
    return shown.height >= box.size.height * HomeBannerStrip._onScreenShare;
  }

  /// Any pause condition changed: restart or stop the timer, and report
  /// the current slide if it has just come into view.
  void _onConditionsChanged() {
    if (!mounted) return;
    _restartTimer();
    _maybeReportShown();
  }

  // ------------------------------------------------------------ Auto-slide

  /// (Re)starts the countdown to the next slide, or stops it while
  /// auto-slide is paused.
  void _restartTimer() {
    _timer?.cancel();
    _timer = null;
    if (_canAutoSlide) {
      _timer = Timer(HomeBannerStrip.autoSlideInterval, _advance);
    }
  }

  void _advance() {
    _timer = null;
    final controller = _controller;
    if (!mounted || !_canAutoSlide || controller == null) return;
    if (!controller.hasClients) return;
    // onPageChanged restarts the timer once the slide changes.
    controller.nextPage(
      duration: HomeBannerStrip._slideDuration,
      curve: Curves.easeInOut,
    );
  }

  void _onPointerDown(PointerDownEvent e) {
    _pointers.add(e.pointer);
    _timer?.cancel();
    _timer = null;
  }

  void _onPointerUp(PointerEvent e) {
    // The full interval starts again once the last finger lifts.
    if (_pointers.remove(e.pointer) && _pointers.isEmpty) _restartTimer();
  }

  // ----------------------------------------------------------- Impressions

  void _maybeReportShown() {
    if (!mounted || !_seen) return;
    final visible = _visible;
    if (visible.isEmpty) return;
    final banner = visible[_index(visible.length)];
    if (_loaded.contains(banner.image)) widget.onShown(banner);
  }

  void _onLoaded(HomeBanner banner) {
    if (_loaded.add(banner.image)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _maybeReportShown());
    }
  }

  void _onFailed(HomeBanner banner) {
    if (_failed.contains(banner.image)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_failed.add(banner.image)) return;
      // Back to the first banner of the shorter list.
      final count = _visible.length;
      final controller = _controller;
      if (count > 1 && controller != null && controller.hasClients) {
        final first = (_page ~/ count) * count;
        controller.jumpToPage(first);
        _page = first;
      }
      setState(() {});
      _onConditionsChanged();
    });
  }

  void _onTap(HomeBanner banner) {
    widget.onTapped(banner);
    final url = banner.url;
    if (url != null) UrlService.launchURL(url).catchError((_) {});
  }

  // ----------------------------------------------------------------- Build

  /// The page controller for the current list: replaced when the list
  /// switches between one banner and several.
  PageController _controllerFor(bool looping) {
    final old = _controller;
    if (old != null && _controllerLooping == looping) return old;
    if (old != null) {
      // Still attached to the PageView until this frame is built.
      WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
    }
    _controllerLooping = looping;
    _page = looping ? _visible.length * HomeBannerStrip._startLoops : 0;
    return _controller = PageController(
      initialPage: _page,
      viewportFraction: HomeBannerStrip.viewportFraction,
    );
  }

  @override
  Widget build(BuildContext context) {
    final visible = _visible;
    if (visible.isEmpty) return const SizedBox.shrink();

    final count = visible.length;
    final looping = count > 1;
    final controller = _controllerFor(looping);

    // Its position may have changed (sections above it loading).
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkOnScreen());

    return LayoutBuilder(
      builder: (context, constraints) {
        // Slide = (width - page margin) * fraction, minus the 12px gap.
        final slideWidth = (constraints.maxWidth - AppSpacing.page) *
                HomeBannerStrip.viewportFraction -
            AppSpacing.md;
        final height = slideWidth * 9 / 16;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: height + 16, // room for the shadow
              child: Padding(
                padding: const EdgeInsets.only(left: AppSpacing.page),
                child: Listener(
                  onPointerDown: _onPointerDown,
                  onPointerUp: _onPointerUp,
                  onPointerCancel: _onPointerUp,
                  child: PageView.builder(
                    controller: controller,
                    padEnds: false,
                    // Endless when looping (page p shows banner p % count).
                    itemCount: looping ? null : 1,
                    onPageChanged: (page) {
                      setState(() => _page = page);
                      _restartTimer();
                      _maybeReportShown();
                    },
                    itemBuilder: (context, page) => Padding(
                      padding: const EdgeInsets.only(
                          right: AppSpacing.md, bottom: 16),
                      child: _Slide(
                        banner: visible[page % count],
                        cacheWidth: AppImageCache.coverCacheWidth(context,
                            width: slideWidth, height: height),
                        onLoaded: _onLoaded,
                        onFailed: _onFailed,
                        onTap: _onTap,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (looping) _PageDots(count: count, current: _index(count)),
          ],
        );
      },
    );
  }
}

/// One dot per banner; the current one is a wider pill.
class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    return ExcludeSemantics(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: i == current ? 16 : 6,
              height: 6,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(3),
                color: i == current ? c.primary : c.outlineVariant,
              ),
            ),
        ],
      ),
    );
  }
}

class _Slide extends StatelessWidget {
  const _Slide({
    required this.banner,
    required this.cacheWidth,
    required this.onLoaded,
    required this.onFailed,
    required this.onTap,
  });

  final HomeBanner banner;

  /// Decode width (physical px) for the slide's image.
  final int cacheWidth;
  final ValueChanged<HomeBanner> onLoaded;
  final ValueChanged<HomeBanner> onFailed;
  final ValueChanged<HomeBanner> onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final radius = BorderRadius.circular(AppRadius.xl);
    return Semantics(
      image: true,
      button: banner.url != null,
      label: banner.name.isEmpty ? 'Banner' : banner.name,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          // Design: 0 6px 24px rgba(27,31,94,0.12)
          boxShadow: const [
            BoxShadow(
              color: Color(0x1F1B1F5E),
              offset: Offset(0, 6),
              blurRadius: 24,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Material(
            color: c.surfaceContainerHigh,
            child: InkWell(
              onTap: () => onTap(banner),
              child: CachedNetworkImage(
                cacheManager: AppImageCache.instance,
                imageUrl: banner.image,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                memCacheWidth: cacheWidth,
                imageBuilder: (context, provider) {
                  onLoaded(banner);
                  // The builder gets the full-size provider; decode at the
                  // same width as memCacheWidth (same cache key).
                  return Image(
                    image: ResizeImage(provider, width: cacheWidth),
                    fit: BoxFit.cover,
                  );
                },
                errorWidget: (context, url, error) {
                  onFailed(banner);
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
