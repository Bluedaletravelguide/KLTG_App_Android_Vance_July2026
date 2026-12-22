import 'package:flutter/material.dart';
import 'package:kltheguide/widgets/app_banner_ad.dart';
import 'package:kltheguide/services/interstitial_ad_manager.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:kltheguide/core/cache/app_image_cache.dart';
import 'package:kltheguide/home_page_v2.dart';
import 'package:kltheguide/widgets/content_card.dart';
import 'package:kltheguide/models/content_item.dart';
import 'package:kltheguide/services/api_service.dart';
import 'package:kltheguide/widgets/api_future_view.dart';
import 'package:kltheguide/services/url_service.dart';

import 'generated/l10n.dart';
import 'package:kltheguide/widgets/content_end_marker.dart';
import 'package:kltheguide/widgets/responsive_grid.dart';
import 'widgets/content_safe_area.dart';

class CardListWidget extends StatelessWidget {
  final List<ContentItem> data;
  final HomePalette palette;

  const CardListWidget({super.key, required this.data, required this.palette});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: palette.background,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 8),
        // One extra slot for the "-END-" marker after the last entry.
        itemCount: data.length + 1,
        itemBuilder: (context, index) {
          if (index == data.length) return const ContentEndMarker();
          final item = data[index];
          final hasMap = item.mapsUrl.isNotEmpty;
          void openMap() => UrlService.launchURL(item.mapsUrl);

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ContentCard(
              index: index,
              title: item.title,
              imageUrl: item.imageUrl,
              imageHeight: 220,
              memCacheHeight: 660,
              borderRadius: 16,
              description: item.description,
              onTap: hasMap ? openMap : null,
              imageOverlays: [
                if (hasMap)
                  Positioned(
                    top: 12,
                    right: 12,
                    child: _ViewMapChip(palette: palette),
                  ),
              ],
              footer: hasMap
                  ? _ViewOnMapButton(palette: palette, onTap: openMap)
                  : null,
            ),
          );
        },
      ),
    );
  }
}

class _ViewMapChip extends StatelessWidget {
  final HomePalette palette;
  const _ViewMapChip({required this.palette});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: palette.accent,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.location_on, color: Colors.white, size: 16),
          SizedBox(width: 4),
          Text(
            'View Map',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _ViewOnMapButton extends StatelessWidget {
  final HomePalette palette;
  final VoidCallback onTap;
  const _ViewOnMapButton({required this.palette, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Material(
        color: palette.accent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.map_outlined, color: Colors.white, size: 20),
                SizedBox(width: 10),
                Text(
                  'View on Map',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    letterSpacing: 0.5,
                  ),
                ),
                SizedBox(width: 4),
                Icon(Icons.arrow_forward_rounded,
                    color: Colors.white, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class BeyondKL extends StatelessWidget {
  final List<Map<String, dynamic>> dataList = [
    {
      "name": S.current.islands,
      "image":
          "https://www.kltheguide.com.my/assets/img/beyondkl/ISLAND-01.jpg",
      "icon": Icons.beach_access,
    },
    {
      "name": S.current.hillStation,
      "image":
          "https://www.kltheguide.com.my/assets/img/beyondkl/HILL-STATION-01.jpg",
      "icon": Icons.landscape,
    },
    {
      "name": S.current.waterfall,
      "image":
          "https://www.kltheguide.com.my/assets/img/beyondkl/WATERFALL-01.jpg",
      "icon": Icons.water,
    },
    {
      "name": S.current.hiking,
      "image": "https://www.kltheguide.com.my/assets/img/beyondkl/HIKING.jpg",
      "icon": Icons.hiking,
    },
    {
      "name": S.current.extremeSports,
      "image":
          "https://www.kltheguide.com.my/assets/img/beyondkl/EXTREME-SPORT-2.webp",
      "icon": Icons.sports_motorsports,
    },
  ];

  BeyondKL({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = HomePalette.of(context);

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.background,
        elevation: 0,
        iconTheme: IconThemeData(color: palette.accent),
        title: Text(
          S.of(context).beyondKL,
          style: TextStyle(
            fontFamily: 'Raleway',
            fontWeight: FontWeight.w800,
            fontSize: 20,
            color: palette.textPrimary,
          ),
        ),
      ),
      body: ContentSafeArea(child: TopBannerAdLayout(
        child: Container(
        color: palette.background,
        // 2 / 3 / 4 columns by available width; re-lays out live on
        // fold/unfold and rotation.
        child: ResponsiveGrid(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
          spacing: 12,
          childAspectRatio: 0.85,
          itemCount: dataList.length,
          itemBuilder: (context, index, tileWidth) {
            final item = dataList[index];
            return _BeyondKLGridTile(
              name: item["name"],
              image: item["image"],
              icon: item["icon"],
              index: index,
              palette: palette,
              titleFontSize: ResponsiveGrid.scaledFontSize(tileWidth, 15),
            );
          },
        ),
      ),
      )),
    );
  }
}

class _BeyondKLGridTile extends StatelessWidget {
  final String name;
  final String image;
  final IconData icon;
  final int index;
  final HomePalette palette;
  final double titleFontSize;

  const _BeyondKLGridTile({
    required this.name,
    required this.image,
    required this.icon,
    required this.index,
    required this.palette,
    this.titleFontSize = 15,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: palette.card,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          pushNamedWithAd(context, '/beyondkl-$index',
              arguments: {'index': index});
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            CachedNetworkImage(
              cacheManager: AppImageCache.instance,
              imageUrl: image,
              fit: BoxFit.cover,
              memCacheWidth: 400,
              placeholder: (context, url) => Container(
                color: palette.card,
                child: Center(
                  child: CircularProgressIndicator(color: palette.accent),
                ),
              ),
              errorWidget: (context, url, error) => Container(
                color: palette.card,
                child: Icon(Icons.image_not_supported_outlined,
                    color: palette.textSecondary),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.75)
                  ],
                  stops: const [0.4, 1.0],
                ),
              ),
            ),
            Positioned(
              top: 10,
              left: 10,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: palette.accent, size: 18),
              ),
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Text(
                name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Raleway',
                  color: Colors.white,
                  fontSize: titleFontSize,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                  shadows: const [
                    Shadow(
                        offset: Offset(0, 1),
                        blurRadius: 3.0,
                        color: Colors.black45),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BeyondKLPage extends StatelessWidget {
  final String action;
  final String title;
  const _BeyondKLPage({required this.action, required this.title});

  @override
  Widget build(BuildContext context) {
    final palette = HomePalette.of(context);

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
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
      ),
      body: ContentSafeArea(child: TopBannerAdLayout(
        child: ApiFutureView<List<Map<String, dynamic>>>(
        load: () => fetchList(action),
        isEmpty: (data) => data.isEmpty,
        builder: (context, data) {
          final items = data
              .map((e) => ContentItem(
                    title: field(e, 'title'),
                    description: field(e, 'content'),
                    imageUrl: field(e, 'image'),
                    mapsUrl: field(e, 'locationurl').isNotEmpty
                        ? field(e, 'locationurl')
                        : field(e, 'location'),
                  ))
              .toList();
          return CardListWidget(data: items, palette: palette);
        },
      ),
      )),
    );
  }
}

class BeyondKL_I extends StatelessWidget {
  const BeyondKL_I({super.key});

  @override
  Widget build(BuildContext context) => _BeyondKLPage(
        action: 'appBeyondKL_i',
        title: S.of(context).islands,
      );
}

class BeyondKL_HS extends StatelessWidget {
  const BeyondKL_HS({super.key});

  @override
  Widget build(BuildContext context) => _BeyondKLPage(
        action: 'appBeyondKL_hs',
        title: S.of(context).hillStation,
      );
}

class BeyondKL_W extends StatelessWidget {
  const BeyondKL_W({super.key});

  @override
  Widget build(BuildContext context) => _BeyondKLPage(
        action: 'appBeyondKL_w',
        title: S.of(context).waterfall,
      );
}

class BeyondKL_H extends StatelessWidget {
  const BeyondKL_H({super.key});

  @override
  Widget build(BuildContext context) => _BeyondKLPage(
        action: 'appBeyondKL_h',
        title: S.of(context).hiking,
      );
}

class BeyondKL_ES extends StatelessWidget {
  const BeyondKL_ES({super.key});

  @override
  Widget build(BuildContext context) => _BeyondKLPage(
        action: 'appBeyondKL_es',
        title: S.of(context).extremeSports,
      );
}
