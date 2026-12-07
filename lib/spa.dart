import 'package:flutter/material.dart';
import 'package:kltheguide/widgets/app_banner_ad.dart';
import 'package:kltheguide/home_page_v2.dart';
import 'package:kltheguide/widgets/app_bar_more.dart';
import 'package:kltheguide/models/listing_item.dart';
import 'package:kltheguide/services/api_service.dart';
import 'package:kltheguide/widgets/api_future_view.dart';
import 'package:kltheguide/widgets/listing_card.dart';
import 'generated/l10n.dart';
import 'package:kltheguide/widgets/content_end_marker.dart';
import 'widgets/content_safe_area.dart';

class Spa extends StatefulWidget {
  const Spa({super.key});

  @override
  _SpaState createState() => _SpaState();
}

class _SpaState extends State<Spa> {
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
          S.of(context).spaTime,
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
        load: () => fetchList('appSpa'),
        isEmpty: (data) => data.isEmpty,
        builder: (context, data) {
          final items = data
              .map((e) => ListingItem(
                    title: field(e, 'title'),
                    imageUrl: field(e, 'image'),
                    address: field(e, 'location'),
                    hours: field(e, 'hours'),
                    mapsUrl: field(e, 'locationurl'),
                    contact: field(e, 'phone'),
                    website: field(e, 'website'),
                  ))
              .toList();
          return ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            // One extra slot for the "-END-" marker after the last entry.
            itemCount: items.length + 1,
            itemBuilder: (context, index) => index == items.length
                ? const ContentEndMarker()
                : Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: ListingCard.fromItem(items[index],
                        index: index, category: 'Spa'),
                  ),
          );
        },
      ),
      )),
    );
  }
}
