import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:kltheguide/core/config/brand_config.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/generated/l10n.dart';
import 'package:kltheguide/models/trip_day.dart';
import 'package:kltheguide/models/trip_item.dart';

// My Trip sections (design: docs/design/my_trip/16_my_trip.html).

Color tripCardColor(ColorScheme c) => c.brightness == Brightness.dark
    ? c.surfaceContainerLow
    : c.surfaceContainerLowest;

/// Navy in light mode; the lighter primary on dark surfaces (design:
/// text-brand-navy dark:text-dark-primary).
Color tripAccent(ColorScheme c) =>
    c.brightness == Brightness.dark ? c.primary : BrandConfig.navy;

/// "RM 12" / "RM 12.50" (items); with [cents], always two decimals ("RM
/// 85.00", totals).
String formatRm(double value, {bool cents = false}) {
  final whole = value == value.roundToDouble();
  final pattern = cents || !whole ? '#,##0.00' : '#,##0';
  return 'RM ${NumberFormat(pattern, 'en').format(value)}';
}

String _locale(BuildContext context) =>
    Localizations.maybeLocaleOf(context)?.toString() ?? 'en';

DateFormat _safe(DateFormat Function(String locale) make, BuildContext context) {
  try {
    return make(_locale(context));
  } catch (_) {
    return make('en');
  }
}

/// "Sat, Dec 14 9:00 AM", in the app's language.
String formatReminder(BuildContext context, DateTime at) =>
    _safe((l) => DateFormat.MMMEd(l).add_jm(), context).format(at);

/// A time of day stored as minutes since midnight: "9:00 AM".
String formatMinutes(BuildContext context, int minutes) =>
    _safe(DateFormat.jm, context)
        .format(DateTime(2000, 1, 1, minutes ~/ 60, minutes % 60));

/// Top bar: back, "My KL Trip", and a menu when there is a trip.
class TripHeader extends StatelessWidget {
  const TripHeader({super.key, required this.onBack, this.menu});

  final VoidCallback onBack;
  final Widget? menu;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(
          bottom: BorderSide(color: c.outlineVariant.withValues(alpha: 0.4)),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.page, vertical: AppSpacing.md),
        child: Row(
          children: [
            TripRoundButton(
              icon: Icons.arrow_back,
              tooltip: S.of(context).placeBack,
              onPressed: onBack,
            ),
            Expanded(
              child: Text(
                S.of(context).tripTitle,
                textAlign: TextAlign.center,
                style: AppTextStyles.textTheme.titleLarge,
              ),
            ),
            menu ?? const SizedBox.square(dimension: AppSpacing.minTouch),
          ],
        ),
      ),
    );
  }
}

/// The 44px round header button (design: shadowed, card colour).
class TripRoundButton extends StatelessWidget {
  const TripRoundButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    return Material(
      type: MaterialType.circle,
      color: tripCardColor(c),
      elevation: 1,
      shadowColor: c.shadow.withValues(alpha: 0.3),
      child: IconButton(
        icon: Icon(icon, color: c.onSurface),
        tooltip: tooltip,
        onPressed: onPressed,
        constraints: const BoxConstraints.tightFor(
            width: AppSpacing.minTouch, height: AppSpacing.minTouch),
      ),
    );
  }
}

/// Day pills ("Day 1", "Day 2", …) and "Add day".
class TripDaySelector extends StatelessWidget {
  const TripDaySelector({
    super.key,
    required this.days,
    required this.selected,
    required this.onSelect,
    required this.onAddDay,
  });

  final List<TripDay> days;
  final int selected;
  final ValueChanged<int> onSelect;
  final VoidCallback onAddDay;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final s = S.of(context);
    return SizedBox(
      height: AppSpacing.minTouch + AppSpacing.lg * 2,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.all(AppSpacing.lg),
        itemCount: days.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, i) {
          if (i == days.length) {
            return _Pill(
              label: s.tripAddDay,
              icon: Icons.add,
              selected: false,
              onTap: onAddDay,
            );
          }
          return _Pill(
            label: days[i].label,
            selected: i == selected,
            onTap: () => onSelect(i),
          );
        },
      ),
    ).withBackground(c.surface);
  }
}

extension on Widget {
  Widget withBackground(Color color) => ColoredBox(color: color, child: this);
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final dark = c.brightness == Brightness.dark;
    final bg = selected ? (dark ? c.primary : BrandConfig.navy) : tripCardColor(c);
    final fg = selected ? (dark ? c.onPrimary : BrandConfig.onNavy) : c.onSurface;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: bg,
        shape: StadiumBorder(
          side: selected
              ? BorderSide.none
              : BorderSide(color: c.outlineVariant),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSpacing.minTouch),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 18, color: fg),
                    const SizedBox(width: AppSpacing.xs),
                  ],
                  Text(label,
                      style: AppTextStyles.textTheme.labelMedium
                          ?.copyWith(color: fg)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One place in a day: drag handle, time (if set), name, "category ·
/// reminder", and the cost (or "Add cost").
class TripItemCard extends StatelessWidget {
  const TripItemCard({
    super.key,
    required this.item,
    required this.index,
    required this.onTap,
    required this.onEditCost,
  });

  final TripItem item;

  /// Position in the day, for the drag handle.
  final int index;
  final VoidCallback onTap;
  final VoidCallback onEditCost;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    final accent = tripAccent(c);
    final reminder = item.reminderAt;
    final subtitle = [
      if (item.category.isNotEmpty) item.category,
      if (reminder != null) s.tripReminderOn(formatReminder(context, reminder)),
    ].join(' · ');
    final cost = item.estimatedCost;

    return Container(
      decoration: BoxDecoration(
        color: tripCardColor(c),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: AppShadows.card,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.xs, AppSpacing.md, AppSpacing.md, AppSpacing.md),
            child: Row(
              children: [
                ReorderableDragStartListener(
                  index: index,
                  child: Tooltip(
                    message: s.tripReorder,
                    child: SizedBox.square(
                      dimension: AppSpacing.minTouch,
                      child: Icon(Icons.drag_indicator,
                          color: c.onSurfaceVariant),
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (item.scheduledMinutes != null)
                        Text(
                          formatMinutes(context, item.scheduledMinutes!),
                          style: AppTextStyles.monoMedium.copyWith(
                              fontSize: 12, color: c.secondary),
                        ),
                      Text(
                        item.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleMedium,
                      ),
                      if (subtitle.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            if (reminder != null) ...[
                              Icon(Icons.alarm, size: 14, color: c.onSurfaceVariant),
                              const SizedBox(width: AppSpacing.xs),
                            ],
                            Flexible(
                              child: Text(
                                subtitle,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: text.bodyMedium
                                    ?.copyWith(color: c.onSurfaceVariant),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                if (cost != null)
                  InkWell(
                    onTap: onEditCost,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    child: ConstrainedBox(
                      constraints:
                          const BoxConstraints(minHeight: AppSpacing.minTouch),
                      child: Center(
                        widthFactor: 1,
                        child: Text(
                          formatRm(cost),
                          style: AppTextStyles.monoMedium.copyWith(
                            color: accent,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ),
                  )
                else
                  TextButton(
                    onPressed: onEditCost,
                    style: TextButton.styleFrom(
                      foregroundColor: accent,
                      minimumSize: const Size(0, AppSpacing.minTouch),
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm),
                    ),
                    child: Text(s.tripAddCost),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Sticky footer: the day's estimated total, and the trip's when there is
/// more than one day.
class TripTotalBar extends StatelessWidget {
  const TripTotalBar({
    super.key,
    required this.dayLabel,
    required this.dayTotal,
    this.tripTotal,
  });

  final String dayLabel;
  final double dayTotal;

  /// Null: not shown (one day only).
  final double? tripTotal;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    const tabular = [FontFeature.tabularFigures()];
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tripCardColor(c),
        border: Border(
          top: BorderSide(color: c.outlineVariant.withValues(alpha: 0.4)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.page, vertical: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      s.tripDayTotal(dayLabel),
                      style: text.labelMedium
                          ?.copyWith(color: c.onSurfaceVariant),
                    ),
                    Text(
                      formatRm(dayTotal, cents: true),
                      style: text.headlineMedium?.copyWith(
                        color: tripAccent(c),
                        fontFeatures: tabular,
                      ),
                    ),
                  ],
                ),
              ),
              if (tripTotal != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: Text(
                    s.tripTotal(formatRm(tripTotal!, cents: true)),
                    style: text.labelMedium?.copyWith(
                      color: c.onSurfaceVariant,
                      fontFeatures: tabular,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// No trip yet, or an empty day ([compact]): a message and "Explore places".
class TripEmptyState extends StatelessWidget {
  const TripEmptyState({
    super.key,
    required this.onExplore,
    this.compact = false,
  });

  final VoidCallback onExplore;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.section),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(compact ? Icons.event_note_outlined : Icons.luggage_outlined,
                size: compact ? 40 : 56, color: tripAccent(c)),
            const SizedBox(height: AppSpacing.lg),
            if (!compact) ...[
              Text(s.tripEmptyTitle,
                  textAlign: TextAlign.center, style: text.titleLarge),
              const SizedBox(height: AppSpacing.sm),
            ],
            Text(
              compact ? s.tripDayEmpty : s.tripEmptyBody,
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: c.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton.icon(
              onPressed: onExplore,
              icon: const Icon(Icons.explore_outlined),
              label: Text(s.tripExplorePlaces),
              style: FilledButton.styleFrom(
                backgroundColor: tripAccent(c),
                foregroundColor: c.brightness == Brightness.dark
                    ? c.onPrimary
                    : BrandConfig.onNavy,
                minimumSize: const Size(0, AppSpacing.minTouch),
                shape: const StadiumBorder(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
