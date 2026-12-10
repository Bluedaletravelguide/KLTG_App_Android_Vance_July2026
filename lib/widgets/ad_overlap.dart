import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// Keeps floating app UI (e.g. the Travel Buddy button, FABs) from ever
/// covering an AdMob banner — AdMob policy: app UI must not overlap ads.
///
/// - [AppBannerAd] registers itself here while it shows an ad.
/// - [AdAvoidingFloating] wraps a floating button and hides it (animated,
///   not tappable) whenever its resting position overlaps a visible banner
///   on the same page, and shows it again once there's no overlap.
/// - [AdOverlapScope] (installed once in `MaterialApp.builder`) re-checks on
///   every scroll / layout change anywhere in the app.
class AdOverlapRegistry extends ChangeNotifier {
  AdOverlapRegistry._();
  static final AdOverlapRegistry instance = AdOverlapRegistry._();

  final Map<GlobalKey, ModalRoute<dynamic>?> _banners = {};
  bool _scheduled = false;

  bool get hasBanners => _banners.isNotEmpty;

  /// [key] is on the box that shows the ad; [route] is the page it's on.
  void register(GlobalKey key, ModalRoute<dynamic>? route) {
    _banners[key] = route;
    markDirty();
  }

  void unregister(GlobalKey key) {
    if (_banners.remove(key) != null) markDirty();
  }

  /// Something may have moved: re-check overlaps after the next frame.
  void markDirty() {
    if (_scheduled) return;
    _scheduled = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      notifyListeners();
    });
    SchedulerBinding.instance.ensureVisualUpdate();
  }

  /// On-screen rects of the banners on [route], clipped to their scroll
  /// viewport (a banner scrolled out of view yields nothing).
  Iterable<Rect> visibleBannerRects(ModalRoute<dynamic>? route) =>
      visibleBannerRectsWhere((r) => r == route);

  /// Like [visibleBannerRects], for the banners whose page passes [test].
  Iterable<Rect> visibleBannerRectsWhere(
    bool Function(ModalRoute<dynamic>? route) test,
  ) sync* {
    for (final entry in _banners.entries) {
      if (!test(entry.value)) continue;
      final rect = _visibleRect(entry.key);
      if (rect != null) yield rect;
    }
  }

  static Rect? _visibleRect(GlobalKey key) {
    final context = key.currentContext;
    final box = context?.findRenderObject();
    if (context == null || box is! RenderBox || !box.attached || !box.hasSize) {
      return null;
    }
    var rect = box.localToGlobal(Offset.zero) & box.size;
    // Clip to every enclosing scroll viewport.
    context.visitAncestorElements((element) {
      if (element is StatefulElement && element.state is ScrollableState) {
        final viewport = element.findRenderObject();
        if (viewport is RenderBox && viewport.attached && viewport.hasSize) {
          rect = rect
              .intersect(viewport.localToGlobal(Offset.zero) & viewport.size);
        }
      }
      return true;
    });
    if (rect.width <= 0 || rect.height <= 0) return null;
    return rect;
  }
}

/// Re-checks banner overlaps whenever anything scrolls or resizes. Install
/// once around the whole app (`MaterialApp.builder`).
class AdOverlapScope extends StatelessWidget {
  final Widget child;

  const AdOverlapScope({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return NotificationListener<Notification>(
      onNotification: (notification) {
        if (notification is ScrollNotification ||
            notification is ScrollMetricsNotification ||
            notification is SizeChangedLayoutNotification) {
          final registry = AdOverlapRegistry.instance;
          if (registry.hasBanners) registry.markDirty();
        }
        return false; // let it keep bubbling
      },
      child: child,
    );
  }
}

/// Hides [child] (a floating button) while it would overlap a visible
/// AdMob banner on the same page; shows it again when it wouldn't.
///
/// The overlap test uses the button's resting layout position (not the
/// animated one), plus [margin] of clearance, so it never flickers.
class AdAvoidingFloating extends StatefulWidget {
  final Widget child;

  /// Extra clearance required between the button and a banner.
  final double margin;

  /// Which banners to avoid, by the page they're on. By default only the
  /// banners on this widget's own page. The app shell's floating button
  /// sits outside the tabs' navigators, so it passes the active tab's page.
  final bool Function(ModalRoute<dynamic>? bannerRoute)? bannerFilter;

  const AdAvoidingFloating({
    super.key,
    required this.child,
    this.margin = 8,
    this.bannerFilter,
  });

  @override
  State<AdAvoidingFloating> createState() => _AdAvoidingFloatingState();
}

class _AdAvoidingFloatingState extends State<AdAvoidingFloating> {
  /// Fallback re-check for layout shifts that send no notification (e.g.
  /// content loading in above the banner). Runs only while banners exist;
  /// it doesn't schedule frames, it just measures.
  static const Duration _pollInterval = Duration(milliseconds: 400);

  final GlobalKey _key = GlobalKey();
  final AdOverlapRegistry _registry = AdOverlapRegistry.instance;
  ModalRoute<dynamic>? _route;
  Timer? _poll;
  bool _hidden = false;

  @override
  void initState() {
    super.initState();
    _registry.addListener(_check);
    _poll = Timer.periodic(_pollInterval, (_) {
      if (_registry.hasBanners || _hidden) _check();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
    // Size / orientation changes move everything.
    MediaQuery.sizeOf(context);
    _registry.markDirty();
  }

  @override
  void dispose() {
    _poll?.cancel();
    _registry.removeListener(_check);
    super.dispose();
  }

  void _check() {
    if (!mounted) return;
    final box = _key.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return;
    final mine =
        (box.localToGlobal(Offset.zero) & box.size).inflate(widget.margin);
    final filter = widget.bannerFilter;
    final banners = filter == null
        ? _registry.visibleBannerRects(_route)
        : _registry.visibleBannerRectsWhere(filter);
    final overlaps = banners.any((r) => r.overlaps(mine));
    if (overlaps != _hidden) setState(() => _hidden = overlaps);
  }

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(
      key: _key,
      child: AnimatedSlide(
        offset: _hidden ? const Offset(0, 0.5) : Offset.zero,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        child: AnimatedOpacity(
          opacity: _hidden ? 0 : 1,
          duration: const Duration(milliseconds: 200),
          child: IgnorePointer(
            ignoring: _hidden,
            child: ExcludeSemantics(excluding: _hidden, child: widget.child),
          ),
        ),
      ),
    );
  }
}
