import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/data/models/place.dart';
import 'package:kltheguide/data/services/analytics_service.dart';
import 'package:kltheguide/features/place/place_detail_view_model.dart';
import 'package:kltheguide/features/place/widgets/add_to_trip_sheet.dart';
import 'package:kltheguide/features/place/widgets/place_sections.dart';
import 'package:kltheguide/generated/l10n.dart';
import 'package:kltheguide/services/url_service.dart';
import 'package:kltheguide/features/trip/my_trip_page.dart';
import 'package:provider/provider.dart';

/// A place's detail page (design: docs/design/place_detail/09_place_detail.html).
///
/// There is no detail endpoint: the list that opens the page passes the
/// whole [place]. Open it with [PlaceDetailPage.route].
class PlaceDetailPage extends StatelessWidget {
  const PlaceDetailPage({super.key, required this.place});

  final Place place;

  /// A route to the page, named for analytics.
  static MaterialPageRoute<void> route(Place place) => MaterialPageRoute(
        settings: const RouteSettings(name: '/place'),
        builder: (_) => PlaceDetailPage(place: place),
      );

  @override
  Widget build(BuildContext context) {
    AnalyticsService? analytics;
    try {
      analytics = context.read<AnalyticsService>();
    } on ProviderNotFoundException {
      analytics = null; // tests
    }
    return ChangeNotifierProvider(
      create: (context) => PlaceDetailViewModel(
        place: place,
        bookmarks: context.read(),
        trips: context.read(),
        analytics: analytics,
      )..init(),
      child: const _PlaceDetailView(),
    );
  }
}

class _PlaceDetailView extends StatelessWidget {
  const _PlaceDetailView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PlaceDetailViewModel>();
    final place = vm.place;
    final s = S.of(context);
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;

    final hours = place.hoursText;
    final descriptions = [
      for (final d in [place.content, place.content2])
        if (d.trim().isNotEmpty) d.trim(),
    ];
    final phones = place.phoneNumbers;
    final website = place.websiteUri;
    final mapsUri = place.mapsUri;

    // The info card's parts, each shown only when it has data.
    final infoParts = <Widget>[
      if (hours.isNotEmpty) PlaceHoursRow(hours: hours, status: vm.openStatus),
      if (descriptions.isNotEmpty)
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < descriptions.length; i++) ...[
              if (i > 0) const SizedBox(height: AppSpacing.md),
              Text(descriptions[i],
                  style:
                      text.bodyMedium?.copyWith(color: c.onSurfaceVariant)),
            ],
          ],
        ),
      if (phones.isNotEmpty || website != null)
        Column(
          children: [
            for (final number in phones)
              PlaceLinkRow(
                icon: Icons.call_outlined,
                label: s.phone,
                value: number,
                onTap: () => UrlService.callPhone(context, number),
              ),
            if (website != null)
              PlaceLinkRow(
                icon: Icons.language,
                label: s.website,
                value: place.website.trim(),
                onTap: () => _launch(context, website),
              ),
          ],
        ),
    ];

    final hasLocation = place.address.isNotEmpty || mapsUri != null;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light, // over the photo
      child: Scaffold(
        backgroundColor: c.surface,
        body: ListView(
          padding: EdgeInsets.zero,
          children: [
            PlaceHero(
              images: place.images,
              imageIndex: vm.imageIndex,
              onImageChanged: vm.showImage,
              chipLabel: place.chipLabel,
              title: place.title,
              isSaved: vm.isSaved,
              onBack: () => Navigator.of(context).maybePop(),
              onToggleSave: () => _toggleSave(context, vm),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.xl,
                  AppSpacing.page, AppSpacing.section),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (infoParts.isNotEmpty)
                    PlaceCard(children: [
                      for (var i = 0; i < infoParts.length; i++) ...[
                        if (i > 0) const PlaceDivider(),
                        infoParts[i],
                      ],
                    ]),
                  if (infoParts.isNotEmpty && hasLocation)
                    const SizedBox(height: AppSpacing.xl),
                  if (hasLocation)
                    PlaceLocationCard(
                      address: place.address,
                      onOpenMaps: mapsUri == null
                          ? null
                          : () => _launch(context, mapsUri),
                      mapPreview: _mapPreview(place),
                    ),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: PlaceActionBar(
          onAddToTrip: () => _addToTrip(context, vm),
        ),
      ),
    );
  }

  /// Hook for a map preview in the location card. Places have no
  /// coordinates yet, so there is none.
  Widget? _mapPreview(Place place) => null;

  Future<void> _launch(BuildContext context, Uri uri) async {
    try {
      await UrlService.launchURL(uri.toString());
    } catch (e) {
      debugPrint('PlaceDetailPage: could not open $uri: $e');
    }
  }

  Future<void> _toggleSave(
      BuildContext context, PlaceDetailViewModel vm) async {
    final s = S.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final saved = await vm.toggleSaved();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(saved ? s.placeSavedToast : s.placeRemovedToast),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ));
  }

  Future<void> _addToTrip(
      BuildContext context, PlaceDetailViewModel vm) async {
    final s = S.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context, rootNavigator: true);
    final shell = MyTripPage.maybeShell(context);
    final choice = await showAddToTripSheet(
      context,
      days: vm.tripDays.value,
      hasPlace: vm.dayHasPlace,
    );
    if (choice == null) return;
    final result = await vm.addToTrip(choice);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(result.added
            ? s.placeAddedToDay(result.dayLabel)
            : s.placeAlreadyInDay(result.dayLabel)),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: s.placeViewTrip,
          onPressed: () => navigator.push(MyTripPage.route(shell: shell)),
        ),
      ));
  }
}
