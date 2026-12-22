import 'package:flutter/material.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/features/place/place_detail_view_model.dart';
import 'package:kltheguide/generated/l10n.dart';
import 'package:kltheguide/models/trip_day.dart';

/// Asks which trip day to add the place to: Day 1, Day 2, ... or a new
/// day. Days that already have the place are marked. Null when dismissed.
Future<TripDayChoice?> showAddToTripSheet(
  BuildContext context, {
  required List<TripDay> days,
  required bool Function(TripDay day) hasPlace,
}) {
  final c = context.tokenColors;
  return showModalBottomSheet<TripDayChoice>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: c.brightness == Brightness.dark
        ? c.surfaceContainerLow
        : c.surfaceContainerLowest,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
    ),
    builder: (context) => _AddToTripSheet(days: days, hasPlace: hasPlace),
  );
}

class _AddToTripSheet extends StatelessWidget {
  const _AddToTripSheet({required this.days, required this.hasPlace});

  final List<TripDay> days;
  final bool Function(TripDay day) hasPlace;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;

    Widget option({
      required IconData icon,
      required String title,
      String? subtitle,
      Widget? trailing,
      required TripDayChoice choice,
    }) =>
        ListTile(
          minVerticalPadding: AppSpacing.sm,
          contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md)),
          leading: CircleAvatar(
            backgroundColor: c.primaryContainer,
            foregroundColor: c.onPrimaryContainer,
            child: Icon(icon, size: 20),
          ),
          title: Text(title,
              style: text.titleMedium?.copyWith(color: c.onSurface)),
          subtitle: subtitle == null
              ? null
              : Text(subtitle,
                  style:
                      text.bodySmall?.copyWith(color: c.onSurfaceVariant)),
          trailing: trailing,
          onTap: () => Navigator.of(context).pop(choice),
        );

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.8),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: c.outlineVariant,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                child: Semantics(
                  header: true,
                  child: Text(s.placeChooseDay,
                      style: text.titleLarge?.copyWith(color: c.onSurface)),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (var i = 0; i < days.length; i++)
                      option(
                        icon: Icons.calendar_today_outlined,
                        title: days[i].label,
                        subtitle: hasPlace(days[i])
                            ? s.placeAlreadyAdded
                            : s.placeDayCount(days[i].items.length),
                        trailing: hasPlace(days[i])
                            ? Icon(Icons.check_circle,
                                color: context.tokenExtraColors.success)
                            : null,
                        choice: TripDayChoice.day(i),
                      ),
                    option(
                      icon: Icons.add,
                      title: s.placeNewDay,
                      choice: const TripDayChoice.newDay(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
