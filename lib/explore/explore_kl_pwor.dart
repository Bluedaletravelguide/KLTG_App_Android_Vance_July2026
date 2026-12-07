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

class _PWOR_Tab extends StatelessWidget {
  final String category;
  final HomePalette palette;
  const _PWOR_Tab({required this.category, required this.palette});
  @override
  Widget build(BuildContext context) {
    return ApiFutureView<List<Map<String, dynamic>>>(
      load: () => fetchList('appExploreKL_PWOR', category: category),
      isEmpty: (data) => data.isEmpty,
      builder: (context, data) {
        final items = data
            .map((e) => ItemData2(
                field(e, 'title'),
                field(e, 'image'),
                field(e, 'location'),
                field(e, 'hours'),
                field(e, 'website'),
                field(e, 'phone')))
            .toList();
        return MyList2(items: items, palette: palette);
      },
    );
  }
}

class ExploreKL_PWOR2 extends StatefulWidget {
  const ExploreKL_PWOR2({super.key});

  @override
  _ExploreKL_PWOR2State createState() => _ExploreKL_PWOR2State();
}

class _ExploreKL_PWOR2State extends State<ExploreKL_PWOR2> {
  @override
  Widget build(BuildContext context) {
    final palette = HomePalette.of(context);

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: palette.background,
        appBar: AppBar(
          backgroundColor: palette.background,
          elevation: 0,
          iconTheme: IconThemeData(color: palette.accent),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(48),
            child: Container(
              color: palette.card,
              child: TabBar(
                isScrollable: true,
                indicatorColor: palette.accent,
                indicatorWeight: 3,
                tabs: [
                  Tab(text: S.of(context).muslim),
                  Tab(text: S.of(context).buddhistTao),
                  Tab(text: S.of(context).hindu),
                  Tab(text: S.of(context).others),
                ],
                labelColor: palette.textPrimary,
                unselectedLabelColor: palette.textSecondary,
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontWeight: FontWeight.normal,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          title: Text(
            S.of(context).placesOfWorship,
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
        child: Container(
          color: palette.background,
          child: TabBarView(
            children: [
              _PWOR_Tab(category: 'muslim', palette: palette),
              _PWOR_Tab(category: 'tao', palette: palette),
              _PWOR_Tab(category: 'hindu', palette: palette),
              _PWOR_Tab(category: 'other', palette: palette),
            ],
          ),
        ),
      )),
      ),
    );
  }
}

class MyList2 extends StatelessWidget {
  final List<ItemData2> items;
  final HomePalette palette;

  const MyList2({super.key, required this.items, required this.palette});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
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
            borderRadius: 28,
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
              ContentDetail(
                icon: Icons.language,
                label: S.of(context).website,
                value: item.website,
                onTap: () => UrlService.launchURL(item.website),
              ),
            ],
          ),
        );
      },
    );
  }
}

class ItemData2 {
  final String text;
  final String imageUrl;
  final String location;
  final String hours;
  final String website;
  final String contact;

  ItemData2(this.text, this.imageUrl, this.location, this.hours, this.website,
      this.contact);
}
