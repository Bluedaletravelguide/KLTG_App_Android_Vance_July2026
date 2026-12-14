import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/models/home_banner.dart';
import 'package:kltheguide/services/url_service.dart';

/// The 16:9 banner carousel (design section 2): one slide at a time with
/// the next one peeking in from the right, snapping as you swipe.
///
/// Banners are the advertisers' own artwork, shown as-is (no text overlay:
/// the API sends no titles). An impression is reported once the current
/// slide's image has loaded; a tap is reported, then its link opens.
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

  @override
  State<HomeBannerStrip> createState() => _HomeBannerStripState();
}

class _HomeBannerStripState extends State<HomeBannerStrip> {
  final PageController _controller =
      PageController(viewportFraction: HomeBannerStrip.viewportFraction);
  int _current = 0;
  final Set<String> _loaded = {};
  final Set<String> _failed = {};

  List<HomeBanner> get _visible =>
      widget.banners.where((b) => !_failed.contains(b.image)).toList();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _maybeReportShown() {
    final visible = _visible;
    if (_current >= visible.length) return;
    final banner = visible[_current];
    if (_loaded.contains(banner.image)) widget.onShown(banner);
  }

  void _onLoaded(HomeBanner banner) {
    if (_loaded.add(banner.image)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _maybeReportShown();
      });
    }
  }

  void _onFailed(HomeBanner banner) {
    if (_failed.contains(banner.image)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_failed.add(banner.image)) return;
      setState(() => _current = 0);
    });
  }

  void _onTap(HomeBanner banner) {
    widget.onTapped(banner);
    final url = banner.url;
    if (url != null) UrlService.launchURL(url).catchError((_) {});
  }

  @override
  Widget build(BuildContext context) {
    final visible = _visible;
    if (visible.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        // Slide = (width - page margin) * fraction, minus the 12px gap.
        final slideWidth = (constraints.maxWidth - AppSpacing.page) *
                HomeBannerStrip.viewportFraction -
            AppSpacing.md;
        final height = slideWidth * 9 / 16;

        return SizedBox(
          height: height + 16, // room for the shadow
          child: Padding(
            padding: const EdgeInsets.only(left: AppSpacing.page),
            child: PageView.builder(
              controller: _controller,
              padEnds: false,
              itemCount: visible.length,
              onPageChanged: (i) {
                _current = i;
                _maybeReportShown();
              },
              itemBuilder: (context, i) => Padding(
                padding: const EdgeInsets.only(
                    right: AppSpacing.md, bottom: 16),
                child: _Slide(
                  banner: visible[i],
                  onLoaded: _onLoaded,
                  onFailed: _onFailed,
                  onTap: _onTap,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Slide extends StatelessWidget {
  const _Slide({
    required this.banner,
    required this.onLoaded,
    required this.onFailed,
    required this.onTap,
  });

  final HomeBanner banner;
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
                imageUrl: banner.image,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                imageBuilder: (context, provider) {
                  onLoaded(banner);
                  return Image(image: provider, fit: BoxFit.cover);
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
