// ignore_for_file: camel_case_types

import 'package:flutter/material.dart';
import 'package:kltheguide/widgets/app_banner_ad.dart';
import 'package:kltheguide/home_page_v2.dart';
import 'package:kltheguide/widgets/content_card.dart';
import 'package:kltheguide/widgets/app_bar_more.dart';
import 'package:kltheguide/services/url_service.dart';
import 'package:kltheguide/services/api_service.dart';
import 'package:kltheguide/widgets/api_future_view.dart';
import '../generated/l10n.dart';
import 'package:kltheguide/widgets/content_end_marker.dart';
import '../widgets/content_safe_area.dart';

class ExploreKL_KL4K2 extends StatefulWidget {
  const ExploreKL_KL4K2({super.key});
  @override
  _ExploreKL_KL4K2State createState() => _ExploreKL_KL4K2State();
}

class _ExploreKL_KL4K2State extends State<ExploreKL_KL4K2> {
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
          S.of(context).kl4kids,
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
        load: () => fetchList('appExploreKL_KL4K'),
        isEmpty: (data) => data.isEmpty,
        builder: (context, data) {
          final items = data
              .map((e) => ItemData6(field(e, 'title'), field(e, 'image'),
                  field(e, 'location'), field(e, 'hours'), field(e, 'phone')))
              .toList();
          return MyList6(items: items, palette: palette);
        },
      ),
      )),
    );
  }
}

class ItemData6 {
  final String text;
  final String imageUrl;
  final String location;
  final String hours;
  final String contact;

  ItemData6(this.text, this.imageUrl, this.location, this.hours, this.contact);
}

class MyList6 extends StatelessWidget {
  final List<ItemData6> items;
  final HomePalette palette;

  const MyList6({super.key, required this.items, required this.palette});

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
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: ContentCard(
              index: index,
              title: item.text,
              imageUrl: item.imageUrl,
              borderRadius: 16,
              details: [
                ContentDetail(
                  icon: Icons.location_on,
                  label: S.of(context).location,
                  value: item.location,
                ),
                ContentDetail(
                  icon: Icons.access_time,
                  label: S.of(context).operatingHours,
                  value: item.hours,
                ),
                ContentDetail(
                  icon: Icons.phone,
                  label: S.of(context).contact,
                  value: item.contact,
                  onTap: () => UrlService.callPhone(context, item.contact),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
