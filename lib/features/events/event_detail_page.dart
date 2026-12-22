import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kltheguide/core/config/brand_config.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/data/models/weekly_event.dart';
import 'package:kltheguide/features/events/event_detail_view_model.dart';
import 'package:kltheguide/features/events/event_format.dart';
import 'package:kltheguide/features/events/widgets/event_poster.dart';
import 'package:kltheguide/features/events/widgets/event_widgets.dart';
import 'package:kltheguide/features/place/widgets/add_to_trip_sheet.dart';
import 'package:kltheguide/features/place/widgets/place_sections.dart';
import 'package:kltheguide/features/trip/my_trip_page.dart';
import 'package:kltheguide/generated/l10n.dart';
import 'package:kltheguide/services/url_service.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

/// A free event's details, in the style of Place Detail: the full poster
/// (tap: full-screen zoom), date and time, venue, "Free entry", description, Open in Maps, Add to My Trip
/// and Share. No events design exists yet (docs/design/events/).
///
/// The list passes the whole [event] (there is no detail endpoint).
class EventDetailPage extends StatelessWidget {
  const EventDetailPage({super.key, required this.event});

  final WeeklyEvent event;

  static MaterialPageRoute<void> route(WeeklyEvent event) => MaterialPageRoute(
        settings: const RouteSettings(name: '/event'),
        builder: (_) => EventDetailPage(event: event),
      );

  @override
  Widget build(BuildContext context) {
    final format = EventFormat(context, BrandConfig.cityNow());
    return ChangeNotifierProvider(
      create: (context) => EventDetailViewModel(
        event: event,
        trips: context.read(),
        whenText:
            '${format.dayHeading(event.day)} · ${format.timeRange(event)}',
      )..init(),
      child: const _EventDetailView(),
    );
  }
}

class _EventDetailView extends StatelessWidget {
  const _EventDetailView();

  /// The poster takes at most this share of the screen height.
  static const double _posterMaxShare = 0.7;

  /// Height of the back / share button row above the poster.
  static const double _buttonRow = AppSpacing.minTouch + 2 * AppSpacing.sm;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<EventDetailViewModel>();
    final event = vm.event;
    final s = S.of(context);
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    final format = EventFormat(context, BrandConfig.cityNow());
    final mapsUri = event.mapsUri;
    final topInset = MediaQuery.paddingOf(context).top;
    final screenHeight = MediaQuery.sizeOf(context).height;

    // The whole poster at its own shape on a blurred copy of itself; the
    // buttons sit above it (not over its text), on the same backdrop.
    final hero = Stack(
      children: [
        EventPosterHero(
          event: event,
          maxHeight: screenHeight * _posterMaxShare,
          top: topInset + _buttonRow,
        ),
        Positioned(
          top: topInset + AppSpacing.sm,
          left: AppSpacing.page,
          right: AppSpacing.page,
          child: Row(
            children: [
              _RoundIconButton(
                icon: Icons.arrow_back,
                tooltip: s.placeBack,
                onTap: () => Navigator.of(context).maybePop(),
              ),
              const Spacer(),
              _RoundIconButton(
                icon: Icons.share_outlined,
                tooltip: s.eventsShare,
                onTap: () => _share(context, event, format),
              ),
            ],
          ),
        ),
      ],
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light, // over the photo
      child: Scaffold(
        backgroundColor: c.surface,
        body: ListView(
          padding: EdgeInsets.zero,
          children: [
            hero,
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.xl,
                  AppSpacing.page, AppSpacing.section),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: [
                      EventTimeChip(
                        label: format.chip(event),
                        today: format.isToday(event),
                      ),
                      const FreeEntryBadge(),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Semantics(
                    header: true,
                    child: Text(event.title,
                        style:
                            text.headlineMedium?.copyWith(color: c.onSurface)),
                  ),
                  if (event.posterCredit.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(s.eventsPosterCredit(event.posterCredit),
                        style: text.bodySmall
                            ?.copyWith(color: c.onSurfaceVariant)),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  PlaceCard(children: [
                    _InfoRow(
                      icon: Icons.calendar_today_outlined,
                      title: format.longDate(event.day),
                      subtitle: format.timeRange(event),
                    ),
                    if (event.description.isNotEmpty) ...[
                      const PlaceDivider(),
                      Semantics(
                        header: true,
                        child: Text(s.eventsAbout,
                            style:
                                text.titleMedium?.copyWith(color: c.onSurface)),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      SelectableText(event.description,
                          style: text.bodyMedium
                              ?.copyWith(color: c.onSurfaceVariant)),
                    ],
                  ]),
                  if (event.venue.isNotEmpty || mapsUri != null) ...[
                    const SizedBox(height: AppSpacing.xl),
                    PlaceLocationCard(
                      address: event.venue,
                      onOpenMaps:
                          mapsUri == null ? null : () => _launch(mapsUri),
                    ),
                  ],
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

  Future<void> _launch(Uri uri) async {
    try {
      await UrlService.launchURL(uri.toString());
    } catch (e) {
      debugPrint('EventDetailPage: could not open $uri: $e');
    }
  }

  Future<void> _share(
      BuildContext context, WeeklyEvent event, EventFormat format) {
    final s = S.of(context);
    final lines = [
      event.title,
      '${format.longDate(event.day)} · ${format.timeRange(event)}',
      if (event.venue.isNotEmpty) event.venue,
      s.eventsFreeEntry,
      if (event.mapsUri != null) event.mapsUri.toString(),
      '',
      '${BrandConfig.appName} · ${BrandConfig.website}',
    ];
    return SharePlus.instance.share(
      ShareParams(text: lines.join('\n'), subject: event.title),
    );
  }

  Future<void> _addToTrip(BuildContext context, EventDetailViewModel vm) async {
    final s = S.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context, rootNavigator: true);
    final shell = MyTripPage.maybeShell(context);
    final choice = await showAddToTripSheet(
      context,
      days: vm.tripDays.value,
      hasPlace: vm.dayHasEvent,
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

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: c.primary),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: text.titleSmall?.copyWith(color: c.onSurface)),
              const SizedBox(height: 2),
              Text(subtitle,
                  style: text.bodyMedium?.copyWith(color: c.onSurfaceVariant)),
            ],
          ),
        ),
      ],
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    return Material(
      color: c.surfaceContainerLowest.withValues(alpha: 0.9),
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: tooltip,
        icon: Icon(icon, color: c.onSurface),
        onPressed: onTap,
        constraints: const BoxConstraints.tightFor(
            width: AppSpacing.minTouch, height: AppSpacing.minTouch),
      ),
    );
  }
}
