import 'package:cached_network_image/cached_network_image.dart';
import 'package:kltheguide/core/cache/app_image_cache.dart';
import 'package:kltheguide/widgets/app_banner_ad.dart';
import 'package:flutter/material.dart';
import 'package:kltheguide/home_page_v2.dart';
import 'package:kltheguide/widgets/content_card.dart';
import 'package:kltheguide/widgets/app_bar_more.dart';
import 'package:kltheguide/services/url_service.dart';
import 'generated/l10n.dart';
import 'services/api_service.dart';
import 'package:kltheguide/widgets/content_end_marker.dart';
import 'widgets/content_safe_area.dart';

AppBar _subPageAppBar({
  required BuildContext context,
  required String title,
  required HomePalette palette,
}) {
  return AppBar(
    backgroundColor: palette.background,
    elevation: 0,
    iconTheme: IconThemeData(color: palette.accent),
    title: Text(
      title,
      style: TextStyle(
        fontFamily: 'Raleway',
        fontWeight: FontWeight.w800,
        fontSize: 20,
        color: palette.textPrimary,
      ),
    ),
    actions: [AppBarMore(iconColor: palette.accent)],
  );
}

// ============ GLANCE PAGE ============
class GlancePage extends StatelessWidget {
  const GlancePage({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = HomePalette.of(context);

    return Scaffold(
      backgroundColor: palette.background,
      appBar: _subPageAppBar(
        context: context,
        title: S.of(context).klAtAGlance,
        palette: palette,
      ),
      body: ContentSafeArea(child: TopBannerAdLayout(
        child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Hero Image with Overlay
            Stack(
              children: [
                CachedNetworkImage(
                  cacheManager: AppImageCache.instance,
                  // The old hardcoded URL 404s — the file no longer exists
                  // on the live server. Replaced with the same hero image
                  // new.kltheguide.com.my uses for this page's own card.
                  imageUrl:
                      'https://new.kltheguide.com.my/assets/img/highlights/kl@aglance.jpg',
                  fit: BoxFit.cover,
                  height: (MediaQuery.sizeOf(context).width * 0.6)
                      .clamp(180.0, 360.0),
                  width: double.infinity,
                  memCacheHeight: 750,
                  placeholder: (context, url) => Container(
                    height: (MediaQuery.sizeOf(context).width * 0.6)
                        .clamp(180.0, 360.0),
                    color: palette.card,
                    child: Center(
                      child: CircularProgressIndicator(
                        valueColor:
                            AlwaysStoppedAnimation<Color>(palette.accent),
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.5),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 20,
                  left: 20,
                  right: 20,
                  child: Text(
                    S.of(context).klAtAGlance,
                    style: const TextStyle(
                      fontFamily: 'Raleway',
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 1,
                      shadows: [
                        Shadow(
                          color: Colors.black54,
                          offset: Offset(0, 2),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // Content Section
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: palette.card,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.06),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          S.of(context).klDescription1,
                          textAlign: TextAlign.justify,
                          style: TextStyle(
                            fontSize: 16,
                            height: 1.6,
                            color: palette.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          S.of(context).klDescription2,
                          textAlign: TextAlign.justify,
                          style: TextStyle(
                            fontSize: 16,
                            height: 1.6,
                            color: palette.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const ContentEndMarker(),
                ],
              ),
            ),
          ],
        ),
      ),
      )),
    );
  }
}

// ============ GET AROUND PAGE ============
// appHighlightsTransport's backing DB table doesn't exist on the live
// server (never migrated), so these images are hardcoded from
// kltheguide.com.my's own Getting Around KL page rather than fetched.
const Map<String, dynamic> _transportImages = {
  'lrt': 'https://new.kltheguide.com.my/asset-backups/opt/LRT_Logo.jpg',
  'mrt': 'https://new.kltheguide.com.my/asset-backups/opt/MRT_Logo.jpg',
  'ktm': 'https://new.kltheguide.com.my/asset-backups/opt/KTM_Logo.jpg',
  'monorail':
      'https://new.kltheguide.com.my/asset-backups/opt/Monorai_Logo.jpg',
  'bus': 'https://new.kltheguide.com.my/asset-backups/opt/RapidKL_Logo.jpg',
};

class GetAround extends StatelessWidget {
  const GetAround({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = HomePalette.of(context);

    return Scaffold(
      backgroundColor: palette.background,
      appBar: _subPageAppBar(
        context: context,
        title: S.of(context).gettingAroundKL,
        palette: palette,
      ),
      body: ContentSafeArea(child: TopBannerAdLayout(
        child: MyList(context: context, images: _transportImages, palette: palette),
      )),
    );
  }
}

class MyList extends StatelessWidget {
  final BuildContext context;
  final Map<String, dynamic> images;
  final HomePalette palette;

  const MyList({
    super.key,
    required this.context,
    required this.images,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    final List<ItemData> items = [
      ItemData(
        S.of(this.context).lrtTitle,
        field(images, 'lrt'),
        S.of(this.context).lrtDescription,
      ),
      ItemData(
        S.of(this.context).mrtTitle,
        field(images, 'mrt'),
        S.of(this.context).mrtDescription,
      ),
      ItemData(
        S.of(this.context).ktmKomuterTitle,
        field(images, 'ktm'),
        S.of(this.context).ktmKomuterDescription,
      ),
      ItemData(
        S.of(this.context).klMonorailTitle,
        field(images, 'monorail'),
        S.of(this.context).klMonorailDescription,
      ),
      ItemData(
        S.of(this.context).rapidKLBusTitle,
        field(images, 'bus'),
        S.of(this.context).rapidKLBusDescription,
      ),
    ];

    return Container(
      color: palette.background,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        // One extra slot for the "-END-" marker after the last entry.
        itemCount: items.length + 1,
        itemBuilder: (context, index) {
          if (index == items.length) return const ContentEndMarker();
          return Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: ContentCard(
              index: index,
              title: items[index].text,
              imageUrl: items[index].imageUrl,
              borderRadius: 20,
              titleFontSize: 22,
              descriptionFontSize: 16,
              description: items[index].content,
            ),
          );
        },
      ),
    );
  }
}

class ItemData {
  final String text;
  final String imageUrl;
  final String content;

  ItemData(this.text, this.imageUrl, this.content);
}

// ============ TRAVEL TIPS PAGE ============
// appHighlightsTravelTips's backing DB table doesn't exist on the live
// server (never migrated). kltheguide.com.my's own Travel Tips page has
// since been reorganized into a different set of categories with no
// per-category images, so there's no per-topic source to pull from anymore
// — these 4 categories (matching this page's existing, already-translated
// weather/timezone/currency/visa content) link out to its current
// travel-tips.php page instead of a topic-specific one, and use an icon
// banner instead of a photo (see MyList2) rather than reusing one shared
// image across all 4 cards.
const String _travelTipsLink = 'https://new.kltheguide.com.my/travel-tips.php';
const Map<String, dynamic> _travelTips = {
  'weather': {'link': _travelTipsLink},
  'timezone': {'link': _travelTipsLink},
  'currency': {'link': _travelTipsLink},
  'visa': {'link': _travelTipsLink},
};

class TravelTips extends StatelessWidget {
  const TravelTips({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = HomePalette.of(context);

    return Scaffold(
      backgroundColor: palette.background,
      appBar: _subPageAppBar(
        context: context,
        title: S.of(context).travelTips,
        palette: palette,
      ),
      body: ContentSafeArea(child: TopBannerAdLayout(
        child: MyList2(tips: _travelTips, palette: palette),
      )),
    );
  }
}

class MyList2 extends StatelessWidget {
  final Map<String, dynamic> tips;
  final HomePalette palette;

  const MyList2({super.key, required this.tips, required this.palette});

  @override
  Widget build(BuildContext context) {
    final List<ItemData2> items = [
      ItemData2(
        nestedField(tips, 'weather', 'link'),
        Icons.wb_sunny_rounded,
        Colors.orange,
      ),
      ItemData2(
        nestedField(tips, 'timezone', 'link'),
        Icons.access_time_rounded,
        Colors.blue,
      ),
      ItemData2(
        nestedField(tips, 'currency', 'link'),
        Icons.payments_rounded,
        Colors.green,
      ),
      ItemData2(
        nestedField(tips, 'visa', 'link'),
        Icons.card_travel_rounded,
        Colors.purple,
      ),
    ];

    return Container(
      color: palette.background,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        // One extra slot for the "-END-" marker after the last entry.
        itemCount: items.length + 1,
        itemBuilder: (context, index) {
          if (index == items.length) return const ContentEndMarker();
          final item = items[index];
          void open() => UrlService.launchURL(item.goto);
          return Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: ContentCard(
              index: index,
              title: _getLocalizedTitle(index, context),
              description: _getLocalizedContent(index, context),
              borderRadius: 20,
              titleFontSize: 22,
              descriptionFontSize: 16,
              onTap: open,
              onReadMore: open,
              // Icon banner — these 4 categories don't have real per-topic
              // photos (see the comment above _travelTips), so a big colored
              // icon stands in for a photo instead of a misleadingly-shared one.
              media: Container(
                height: 96,
                width: double.infinity,
                color: item.color.withValues(alpha: 0.12),
                child: Center(
                  child: Icon(item.icon, color: item.color, size: 56),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  String _getLocalizedTitle(int index, BuildContext context) {
    switch (index) {
      case 0:
        return S.of(context).weatherTitle;
      case 1:
        return S.of(context).timeZoneTitle;
      case 2:
        return S.of(context).currencyTitle;
      case 3:
        return S.of(context).visaAndPassportTitle;
      default:
        return '';
    }
  }

  String _getLocalizedContent(int index, BuildContext context) {
    switch (index) {
      case 0:
        return S.of(context).weatherDescription;
      case 1:
        return S.of(context).timeZoneDescription;
      case 2:
        return S.of(context).currencyDescription;
      case 3:
        return S.of(context).visaAndPassportDescription;
      default:
        return '';
    }
  }
}

class ItemData2 {
  final String goto;
  final IconData icon;
  final Color color;

  ItemData2(this.goto, this.icon, this.color);
}
