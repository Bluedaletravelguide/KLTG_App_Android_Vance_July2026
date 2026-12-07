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

class _WTE_Tab extends StatelessWidget {
  final String action;
  final HomePalette palette;
  const _WTE_Tab({required this.action, required this.palette});
  @override
  Widget build(BuildContext context) {
    return ApiFutureView<List<Map<String, dynamic>>>(
      load: () => fetchList(action),
      isEmpty: (data) => data.isEmpty,
      builder: (context, data) {
        final items = data
            .map((e) => ItemData5(field(e, 'title'), field(e, 'image'),
                field(e, 'location'), field(e, 'hours'), field(e, 'phone')))
            .toList();
        return MyList5(items: items, palette: palette);
      },
    );
  }
}

class ExploreKL_WTE2 extends StatefulWidget {
  const ExploreKL_WTE2({super.key});

  @override
  _ExploreKL_WTE2State createState() => _ExploreKL_WTE2State();
}

class _ExploreKL_WTE2State extends State<ExploreKL_WTE2> {
  @override
  Widget build(BuildContext context) {
    final palette = HomePalette.of(context);

    return DefaultTabController(
      length: 3,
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
                indicatorColor: palette.accent,
                indicatorWeight: 3,
                tabs: [
                  Tab(text: S.of(context).streetFood),
                  Tab(text: S.of(context).cafes),
                  Tab(text: S.of(context).restaurants),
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
            S.of(context).whatToEat,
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
              _WTE_Tab(action: 'appExploreKL_WTE_SF', palette: palette),
              _WTE_Tab(action: 'appExploreKL_WTE_C', palette: palette),
              _WTE_Tab(action: 'appExploreKL_WTE_R', palette: palette),
            ],
          ),
        ),
      )),
      ),
    );
  }
}

class MyList5 extends StatelessWidget {
  final List<ItemData5> items;
  final HomePalette palette;

  const MyList5({super.key, required this.items, required this.palette});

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
            ],
          ),
        );
      },
    );
  }
}

class ItemData5 {
  final String text;
  final String imageUrl;
  final String location;
  final String hours;
  final String contact;

  ItemData5(this.text, this.imageUrl, this.location, this.hours, this.contact);
}
