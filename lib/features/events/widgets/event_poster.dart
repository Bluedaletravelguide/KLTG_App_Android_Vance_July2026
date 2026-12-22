import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:kltheguide/core/cache/app_image_cache.dart';
import 'package:flutter/material.dart';
import 'package:kltheguide/core/config/brand_config.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/data/models/weekly_event.dart';
import 'package:kltheguide/generated/l10n.dart';

// Event posters come in any aspect ratio and are full of text, so they are
// only ever cropped in the tiny Home thumbnail. Everywhere else the whole
// poster is shown (BoxFit.contain) over a blurred, darkened copy of itself
// that fills the space, so there are no empty bars.
//
// Memory: images are decoded at the size they are shown (memCacheWidth),
// and the blurred copies use the small poster decoded tiny.

/// Pixels to decode for [logicalWidth] on this screen.
int posterCacheWidth(BuildContext context, double logicalWidth) => math.max(
    1, (logicalWidth * MediaQuery.devicePixelRatioOf(context)).round());

/// Decode width of the blurred copies: blurred anyway, so tiny.
const int _backdropCacheWidth = 96;

/// Stands in for a missing or broken poster: brand navy with an icon.
class PosterPlaceholder extends StatelessWidget {
  const PosterPlaceholder({super.key, this.iconSize = 32});

  final double iconSize;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [BrandConfig.navy, Color(0xFF2E3480)],
          ),
        ),
        child: Center(
          child: Icon(Icons.event, size: iconSize, color: BrandConfig.onNavy),
        ),
      );
}

/// Home's 72×90 (4:5) thumbnail: the small poster, center-cropped (the
/// only place a poster is cropped).
class EventPosterThumb extends StatelessWidget {
  const EventPosterThumb({super.key, required this.event});

  final WeeklyEvent event;

  static const double width = 72;
  static const double height = 90;

  @override
  Widget build(BuildContext context) {
    final url = event.thumbUrl;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: SizedBox(
        width: width,
        height: height,
        child: url.isEmpty
            ? const PosterPlaceholder(iconSize: 24)
            : CachedNetworkImage(
                cacheManager: AppImageCache.instance,
                imageUrl: url,
                fit: BoxFit.cover,
                memCacheWidth: posterCacheWidth(context, width),
                placeholder: (_, __) =>
                    ColoredBox(color: context.tokenColors.surfaceContainerHigh),
                errorWidget: (_, __, ___) =>
                    const PosterPlaceholder(iconSize: 24),
              ),
      ),
    );
  }
}

/// The poster's blurred, darkened copy, filling its box.
class PosterBackdrop extends StatelessWidget {
  const PosterBackdrop({super.key, required this.event});

  final WeeklyEvent event;

  @override
  Widget build(BuildContext context) {
    final url = event.thumbUrl;
    if (url.isEmpty) return const PosterPlaceholder();
    return ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: [
          ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: CachedNetworkImage(
              cacheManager: AppImageCache.instance,
              imageUrl: url,
              fit: BoxFit.cover,
              memCacheWidth: _backdropCacheWidth,
              placeholder: (_, __) => const ColoredBox(color: BrandConfig.navy),
              errorWidget: (_, __, ___) =>
                  const ColoredBox(color: BrandConfig.navy),
            ),
          ),
          const ColoredBox(color: Color(0x73000000)), // darken ~45%
        ],
      ),
    );
  }
}

/// The whole poster (contain) over its [PosterBackdrop], filling the box
/// it is given. [decodeWidth] is the poster's shown width, in logical
/// pixels.
class EventPosterFill extends StatelessWidget {
  const EventPosterFill({
    super.key,
    required this.event,
    required this.decodeWidth,
  });

  final WeeklyEvent event;
  final double decodeWidth;

  @override
  Widget build(BuildContext context) {
    if (!event.hasPoster) return const PosterPlaceholder();
    return Stack(
      fit: StackFit.expand,
      children: [
        PosterBackdrop(event: event),
        CachedNetworkImage(
          cacheManager: AppImageCache.instance,
          imageUrl: event.posterUrl,
          fit: BoxFit.contain,
          memCacheWidth: posterCacheWidth(context, decodeWidth),
          fadeInDuration: const Duration(milliseconds: 200),
          placeholder: (_, __) => const SizedBox.shrink(),
          errorWidget: (_, __, ___) => const SizedBox.shrink(),
        ),
      ],
    );
  }
}

/// A 4:5 poster card for the All events grid: the whole poster over its
/// blurred copy, the time chip on top, title and time · venue in a dark
/// gradient at the bottom.
class EventPosterCard extends StatelessWidget {
  const EventPosterCard({
    super.key,
    required this.event,
    required this.chip,
    required this.subtitle,
    required this.onTap,
  });

  final WeeklyEvent event;

  /// The time chip ([EventTimeChip]).
  final Widget chip;

  /// "7:00 PM – 9:00 PM · Central Market".
  final String subtitle;
  final VoidCallback onTap;

  static const double aspectRatio = 4 / 5;

  @override
  Widget build(BuildContext context) {
    final text = AppTextStyles.textTheme;
    final radius = BorderRadius.circular(AppRadius.xl);
    return Semantics(
      button: true,
      label: '${event.title}, $subtitle',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration:
            BoxDecoration(borderRadius: radius, boxShadow: AppShadows.card),
        child: ClipRRect(
          borderRadius: radius,
          child: LayoutBuilder(
            builder: (context, constraints) => Stack(
              fit: StackFit.expand,
              children: [
                EventPosterFill(
                    event: event, decodeWidth: constraints.maxWidth),
                // Dark gradient under the text.
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0.45, 1],
                      colors: [Color(0x00000000), Color(0xE6000000)],
                    ),
                  ),
                ),
                Positioned(
                  top: AppSpacing.sm,
                  left: AppSpacing.sm,
                  right: AppSpacing.sm,
                  child: Align(alignment: Alignment.topLeft, child: chip),
                ),
                Positioned(
                  left: AppSpacing.md,
                  right: AppSpacing.md,
                  bottom: AppSpacing.md,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(event.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: text.titleSmall
                              ?.copyWith(color: Colors.white, height: 1.25)),
                      const SizedBox(height: 2),
                      Text(subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: text.labelSmall
                              ?.copyWith(color: const Color(0xE6FFFFFF))),
                    ],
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
      ),
    );
  }
}

/// Event detail's poster: full width at its own aspect ratio, at most
/// [maxHeight] tall (a taller poster is shown whole, narrower, on its
/// blurred copy). [top] is space above it on the same backdrop (status bar
/// and buttons). Tap opens [PosterViewerPage].
class EventPosterHero extends StatefulWidget {
  const EventPosterHero({
    super.key,
    required this.event,
    required this.maxHeight,
    this.top = 0,
  });

  final WeeklyEvent event;
  final double maxHeight;
  final double top;

  @override
  State<EventPosterHero> createState() => _EventPosterHeroState();
}

class _EventPosterHeroState extends State<EventPosterHero> {
  ImageStream? _stream;
  late final ImageStreamListener _listener =
      ImageStreamListener(_onImage, onError: _onError);
  ImageProvider? _provider;

  /// Width / height once the poster has loaded.
  double? _aspect;
  bool _failed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolve();
  }

  @override
  void didUpdateWidget(EventPosterHero old) {
    super.didUpdateWidget(old);
    if (old.event.posterUrl != widget.event.posterUrl) _resolve();
  }

  void _resolve() {
    if (!widget.event.hasPoster) return;
    final width = MediaQuery.sizeOf(context).width;
    final provider = ResizeImage(
      CachedNetworkImageProvider(widget.event.posterUrl,
          cacheManager: AppImageCache.instance),
      width: posterCacheWidth(context, width),
      policy: ResizeImagePolicy.fit,
    );
    if (provider == _provider) return;
    _provider = provider;
    final stream = provider.resolve(createLocalImageConfiguration(context));
    if (stream.key == _stream?.key) return;
    _stream?.removeListener(_listener);
    _stream = stream..addListener(_listener);
  }

  void _onImage(ImageInfo info, bool _) {
    final aspect = info.image.width / info.image.height;
    info.dispose();
    if (mounted && aspect != _aspect) setState(() => _aspect = aspect);
  }

  void _onError(Object error, StackTrace? stack) {
    if (mounted) setState(() => _failed = true);
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final event = widget.event;
    final provider = _provider;
    if (!event.hasPoster || _failed || provider == null) {
      return SizedBox(
        height: widget.top + 220,
        child: const PosterPlaceholder(iconSize: 48),
      );
    }

    final screenWidth = MediaQuery.sizeOf(context).width;
    final aspect = _aspect;
    // Until the poster has loaded its shape is unknown: hold a 4:5 box.
    final Size box;
    if (aspect == null) {
      box = Size(screenWidth, math.min(screenWidth * 5 / 4, widget.maxHeight));
    } else {
      final height = math.min(screenWidth / aspect, widget.maxHeight);
      box = Size(height * aspect, height);
    }

    return Stack(
      children: [
        Positioned.fill(child: PosterBackdrop(event: event)),
        Padding(
          padding: EdgeInsets.only(top: widget.top),
          child: Center(
            child: Semantics(
              image: true,
              button: true,
              label: s.eventsPosterOf(event.title),
              hint: s.eventsOpenPoster,
              excludeSemantics: true,
              child: GestureDetector(
                onTap: aspect == null
                    ? null
                    : () => PosterViewerPage.open(context, event),
                child: SizedBox.fromSize(
                  size: box,
                  child: aspect == null
                      ? null
                      : Image(image: provider, fit: BoxFit.contain),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The poster full screen on black: pinch to zoom, double tap to zoom in
/// or back out, close button top left.
class PosterViewerPage extends StatefulWidget {
  const PosterViewerPage({super.key, required this.event});

  final WeeklyEvent event;

  /// Opens over everything (bottom bar included).
  static Future<void> open(BuildContext context, WeeklyEvent event) =>
      Navigator.of(context, rootNavigator: true).push(PageRouteBuilder(
        settings: const RouteSettings(name: '/event/poster'),
        opaque: false,
        barrierColor: Colors.black,
        pageBuilder: (_, __, ___) => PosterViewerPage(event: event),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
      ));

  @override
  State<PosterViewerPage> createState() => _PosterViewerPageState();
}

class _PosterViewerPageState extends State<PosterViewerPage> {
  final TransformationController _transform = TransformationController();
  TapDownDetails? _doubleTapAt;

  static const double _maxScale = 5;
  static const double _doubleTapScale = 2.5;

  /// Zoom decode: up to 2.5× the screen width (sharp when zoomed), capped
  /// so a huge upload can't exhaust memory.
  static const int _maxDecodeWidth = 2400;

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  void _onDoubleTap() {
    if (_transform.value.getMaxScaleOnAxis() > 1.01) {
      _transform.value = Matrix4.identity();
      return;
    }
    final at = _doubleTapAt?.localPosition ?? Offset.zero;
    _transform.value = Matrix4.identity()
      ..translateByDouble(
          -at.dx * (_doubleTapScale - 1), -at.dy * (_doubleTapScale - 1), 0, 1)
      ..scaleByDouble(_doubleTapScale, _doubleTapScale, 1, 1);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final event = widget.event;
    final decode = math.min(_maxDecodeWidth,
        posterCacheWidth(context, MediaQuery.sizeOf(context).width * 2.5));

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onDoubleTapDown: (d) => _doubleTapAt = d,
              onDoubleTap: _onDoubleTap,
              child: InteractiveViewer(
                transformationController: _transform,
                maxScale: _maxScale,
                child: Center(
                  child: Semantics(
                    image: true,
                    label: s.eventsPosterOf(event.title),
                    child: Image(
                      image: ResizeImage(
                        CachedNetworkImageProvider(event.posterUrl,
                            cacheManager: AppImageCache.instance),
                        width: decode,
                        policy: ResizeImagePolicy.fit,
                      ),
                      fit: BoxFit.contain,
                      loadingBuilder: (context, child, progress) =>
                          progress == null
                              ? child
                              : const Center(
                                  child: CircularProgressIndicator(
                                      color: Colors.white)),
                      errorBuilder: (_, __, ___) => const Icon(
                          Icons.broken_image_outlined,
                          color: Colors.white54,
                          size: 48),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: MediaQuery.paddingOf(context).top + AppSpacing.sm,
            left: AppSpacing.sm,
            child: IconButton(
              tooltip: s.eventsClosePoster,
              icon: const Icon(Icons.close, color: Colors.white),
              style: IconButton.styleFrom(
                backgroundColor: Colors.black.withValues(alpha: 0.4),
                minimumSize:
                    const Size(AppSpacing.minTouch, AppSpacing.minTouch),
              ),
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
        ],
      ),
    );
  }
}
