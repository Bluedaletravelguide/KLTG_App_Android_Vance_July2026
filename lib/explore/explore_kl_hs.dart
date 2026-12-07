// ignore_for_file: camel_case_types

import 'package:flutter/material.dart';
import 'package:kltheguide/widgets/app_banner_ad.dart';
import 'package:kltheguide/home_page_v2.dart';
import 'package:kltheguide/widgets/content_card.dart';
import 'package:kltheguide/widgets/app_bar_more.dart';
import 'package:kltheguide/widgets/content_end_marker.dart';
import 'package:kltheguide/widgets/location_detail_row.dart';
import 'package:kltheguide/services/api_service.dart';
import 'package:kltheguide/widgets/api_future_view.dart';
import '../generated/l10n.dart';
import '../widgets/content_safe_area.dart';

class MyList extends StatelessWidget {
  final List<ItemData> items;
  final HomePalette palette;

  const MyList({super.key, required this.items, required this.palette});

  // Scales the photo with screen width (16:9-ish), clamped for tiny phones
  // and tablets.
  static double _imageHeight(BuildContext context) =>
      (MediaQuery.sizeOf(context).width * 0.5).clamp(160.0, 320.0);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: palette.background,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        // One extra slot for the "-END-" marker after the last entry.
        itemCount: items.length + 1,
        itemBuilder: (context, index) {
          if (index == items.length) return const ContentEndMarker();
          final item = items[index];
          final hasLocation =
              item.location.isNotEmpty || item.locationUrl.isNotEmpty;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: ContentCard(
              index: index,
              title: item.text,
              imageUrl: item.imageUrl,
              imageHeight: _imageHeight(context),
              borderRadius: 16,
              contentPadding: const EdgeInsets.all(14),
              description: item.content,
              footer: hasLocation
                  ? LocationDetailRow(
                      address: item.location,
                      mapsUrl: item.locationUrl,
                    )
                  : null,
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

  /// Human-readable address / area (API `location`).
  final String location;

  /// Direct maps link (API `locationurl`), if the row has one.
  final String locationUrl;
  final String hours;

  ItemData(this.text, this.imageUrl, this.content, this.location, this.hours,
      {this.locationUrl = ''});
}

class ExploreKL_HS2 extends StatefulWidget {
  const ExploreKL_HS2({super.key});
  @override
  State<ExploreKL_HS2> createState() => _ExploreKL_HS2();
}

class _ExploreKL_HS2 extends State<ExploreKL_HS2> {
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
          S.of(context).historicalSites,
          style: TextStyle(
            fontFamily: 'Raleway',
            fontWeight: FontWeight.w800,
            fontSize: 20,
            color: palette.textPrimary,
          ),
        ),
        actions: [AppBarMore(iconColor: palette.accent)],
      ),
      body: ContentSafeArea(child: TopBannerAdLayout(
        child: ApiFutureView<List<Map<String, dynamic>>>(
        load: () => fetchList('appExploreKL_HS'),
        isEmpty: (data) => data.isEmpty,
        builder: (context, data) {
          final items = data
              .map((e) => ItemData(
                    field(e, 'title'),
                    field(e, 'image'),
                    field(e, 'content'),
                    field(e, 'location'),
                    field(e, 'hours'),
                    locationUrl: field(e, 'locationurl'),
                  ))
              .toList();
          return MyList(items: items, palette: palette);
        },
      ),
      )),
    );
  }
}
