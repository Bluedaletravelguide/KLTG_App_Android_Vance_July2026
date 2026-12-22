import 'package:flutter/material.dart';
import 'package:kltheguide/core/config/brand_config.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/data/models/weekly_event.dart';
import 'package:kltheguide/features/events/event_format.dart';
import 'package:kltheguide/features/events/weekly_events_view_model.dart';
import 'package:kltheguide/features/events/widgets/event_poster.dart';
import 'package:kltheguide/features/home/widgets/home_common.dart';
import 'package:kltheguide/generated/l10n.dart';

/// "Free entry" badge (success colours).
class FreeEntryBadge extends StatelessWidget {
  const FreeEntryBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final success = context.tokenExtraColors.success;
    return HomeChip(
      label: S.of(context).eventsFreeEntry,
      background: success.withValues(alpha: 0.14),
      foreground: c.brightness == Brightness.dark
          ? success
          : Color.lerp(success, Colors.black, 0.35)!,
    );
  }
}

/// The time chip ("TONIGHT · 7 PM"): orange for today, navy for other
/// days (dark mode: primary container, as navy disappears on dark cards).
class EventTimeChip extends StatelessWidget {
  const EventTimeChip({super.key, required this.label, required this.today});

  final String label;
  final bool today;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final dark = c.brightness == Brightness.dark;
    final (background, foreground) = today
        ? (BrandConfig.orange, BrandConfig.onOrange)
        : dark
            ? (c.primaryContainer, c.onPrimaryContainer)
            : (BrandConfig.navy, BrandConfig.onNavy);
    return HomeChip(
      label: label,
      background: background,
      foreground: foreground,
      radius: AppRadius.md,
    );
  }
}

/// Pin icon and venue, one line.
class _VenueLine extends StatelessWidget {
  const _VenueLine({required this.venue});

  final String venue;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    return Row(
      children: [
        Icon(Icons.location_on_outlined, size: 14, color: c.onSurfaceVariant),
        const SizedBox(width: 2),
        Expanded(
          child: Text(venue,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.bodySmall?.copyWith(color: c.onSurfaceVariant)),
        ),
      ],
    );
  }
}

/// Short green "Free" label.
class _FreeLabel extends StatelessWidget {
  const _FreeLabel();

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final success = context.tokenExtraColors.success;
    return Text(
      S.of(context).eventsFree,
      style: AppTextStyles.textTheme.labelMedium?.copyWith(
        color: c.brightness == Brightness.dark
            ? success
            : Color.lerp(success, Colors.black, 0.35),
      ),
    );
  }
}

/// Home's compact event card: the poster thumbnail (72×90, cropped) on
/// the left; time chip and "Free", title (2 lines) and venue on the right.
class EventCard extends StatelessWidget {
  const EventCard({
    super.key,
    required this.event,
    required this.chipLabel,
    required this.today,
    required this.onTap,
  });

  final WeeklyEvent event;
  final String chipLabel;
  final bool today;
  final VoidCallback onTap;

  /// Inner padding.
  static const double padding = 10;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    return HomeCard(
      onTap: onTap,
      semanticLabel: '$chipLabel, ${event.title}, ${event.venue}',
      padding: const EdgeInsets.all(padding),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(child: EventPosterThumb(event: event)),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: ExcludeSemantics(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: EventTimeChip(label: chipLabel, today: today),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      const _FreeLabel(),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(event.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleSmall
                          ?.copyWith(color: c.onSurface, height: 1.25)),
                  if (event.venue.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    _VenueLine(venue: event.venue),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Member Home: "This week in KL", a row of [EventCard]s swiped by hand,
/// snapping card by card with the next one peeking in. No auto-slide.
/// The row is as tall as its tallest card, so larger fonts never clip.
/// Hidden when nothing could be loaded; "New free events every Thursday"
/// when there are none.
class HomeWeeklyEventsSection extends StatelessWidget {
  const HomeWeeklyEventsSection({
    super.key,
    required this.vm,
    required this.onOpen,
    required this.onSeeAll,
  });

  final WeeklyEventsViewModel vm;
  final ValueChanged<WeeklyEvent> onOpen;
  final VoidCallback onSeeAll;

  /// Wider than the design's w-64 to fit the poster thumbnail; 12px gap.
  static const double _cardWidth = 296;

  /// Shadow room under the cards.
  static const double _shadow = AppSpacing.md;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    if (vm.status == EventsStatus.failed) return const SizedBox.shrink();
    final events = vm.homeEvents;

    final Widget body;
    if (vm.status == EventsStatus.loading) {
      body = SizedBox(
        height: EventPosterThumb.height + 2 * EventCard.padding,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
          itemCount: 2,
          separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
          itemBuilder: (_, __) => const HomeSkeleton(
              width: _cardWidth,
              height: EventPosterThumb.height + 2 * EventCard.padding),
        ),
      );
    } else if (events.isEmpty) {
      body = Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
        child: Text(s.eventsEmpty,
            style: text.bodyMedium?.copyWith(color: c.onSurfaceVariant)),
      );
    } else {
      final format = EventFormat(context, vm.now);
      // At most homeLimit cards, so all are built: the row takes the
      // tallest card's height (any font size) and every card matches it.
      body = SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const _SnapPhysics(itemExtent: _cardWidth + AppSpacing.md),
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.page, 0, AppSpacing.page, _shadow),
        clipBehavior: Clip.none,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < events.length; i++) ...[
                if (i > 0) const SizedBox(width: AppSpacing.md),
                SizedBox(
                  width: _cardWidth,
                  child: EventCard(
                    event: events[i],
                    chipLabel: format.chip(events[i]),
                    today: format.isToday(events[i]),
                    onTap: () => onOpen(events[i]),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeSectionHeader(
          title: s.eventsThisWeekTitle(BrandConfig.cityShortName),
          onSeeAll: onSeeAll,
        ),
        const SizedBox(height: AppSpacing.sm),
        body,
      ],
    );
  }
}

/// Scroll physics that settle on a card edge: a fling moves to the next
/// (or previous) card, a slow release to the nearest one. Manual only.
class _SnapPhysics extends ScrollPhysics {
  const _SnapPhysics({required this.itemExtent, super.parent});

  final double itemExtent;

  @override
  _SnapPhysics applyTo(ScrollPhysics? ancestor) =>
      _SnapPhysics(itemExtent: itemExtent, parent: buildParent(ancestor));

  double _target(ScrollMetrics position, double velocity, Tolerance tol) {
    var page = position.pixels / itemExtent;
    if (velocity < -tol.velocity) {
      page = page.floorToDouble();
    } else if (velocity > tol.velocity) {
      page = page.ceilToDouble();
    } else {
      page = page.roundToDouble();
    }
    return (page * itemExtent)
        .clamp(position.minScrollExtent, position.maxScrollExtent);
  }

  @override
  Simulation? createBallisticSimulation(
      ScrollMetrics position, double velocity) {
    if ((velocity <= 0 && position.pixels <= position.minScrollExtent) ||
        (velocity >= 0 && position.pixels >= position.maxScrollExtent)) {
      return super.createBallisticSimulation(position, velocity);
    }
    final tol = toleranceFor(position);
    final target = _target(position, velocity, tol);
    if ((target - position.pixels).abs() < tol.distance) return null;
    return ScrollSpringSimulation(spring, position.pixels, target, velocity,
        tolerance: tol);
  }

  @override
  bool get allowImplicitScrolling => false;
}

/// Guest Home: one locked card in place of the events row. Shows how many
/// free events there are this week; with no count (or zero) a general
/// line instead, never "0 free events".
class GuestEventsLockedCard extends StatelessWidget {
  const GuestEventsLockedCard({
    super.key,
    required this.count,
    required this.onSignIn,
  });

  final int? count;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.tokenColors;
    final dark = c.brightness == Brightness.dark;
    final text = AppTextStyles.textTheme;
    final radius = BorderRadius.circular(AppRadius.xl);
    final n = count;
    final hasCount = n != null && n > 0;
    final title = hasCount
        ? s.eventsGuestCount(n)
        : s.eventsGuestNoCount(BrandConfig.cityShortName);
    final body = hasCount ? s.eventsGuestCountBody : s.eventsGuestNoCountBody;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
      child: Semantics(
        button: true,
        label: '$title $body ${s.guestSignInToUnlock}',
        excludeSemantics: true,
        // Locked style as the guest preview tiles: card with a faint
        // outline and a lock icon.
        child: DecoratedBox(
          decoration:
              BoxDecoration(borderRadius: radius, boxShadow: AppShadows.card),
          child: Material(
            color: homeCardColor(c),
            shape: RoundedRectangleBorder(
              borderRadius: radius,
              side: BorderSide(color: c.outlineVariant.withValues(alpha: 0.4)),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onSignIn,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.event_available, size: 24, color: c.primary),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                              s.eventsThisWeekTitle(BrandConfig.cityShortName),
                              style: text.labelMedium
                                  ?.copyWith(color: c.secondary)),
                        ),
                        Icon(Icons.lock_outline,
                            size: 18, color: c.onSurfaceVariant),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(title,
                        style: text.titleMedium?.copyWith(color: c.onSurface)),
                    const SizedBox(height: AppSpacing.xs),
                    Text(body,
                        style: text.bodyMedium?.copyWith(
                            color: dark ? c.outline : c.onSurfaceVariant)),
                    const SizedBox(height: AppSpacing.md),
                    FilledButton.icon(
                      onPressed: onSignIn,
                      icon: const Icon(Icons.lock_open, size: 18),
                      label: Text(s.guestSignInToUnlock),
                      style: FilledButton.styleFrom(
                        backgroundColor: BrandConfig.navy,
                        foregroundColor: BrandConfig.onNavy,
                        shape: const StadiumBorder(),
                        minimumSize: const Size(0, AppSpacing.minTouch),
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg),
                        textStyle: text.labelMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
