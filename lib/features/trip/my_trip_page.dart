import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/features/explore/explore_catalog.dart';
import 'package:kltheguide/features/shell/shell_view_model.dart';
import 'package:kltheguide/features/trip/trip_view_model.dart';
import 'package:kltheguide/features/trip/widgets/trip_widgets.dart';
import 'package:kltheguide/generated/l10n.dart';
import 'package:kltheguide/models/trip_day.dart';
import 'package:kltheguide/models/trip_item.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

/// My Trip (design: docs/design/my_trip/16_my_trip.html): the itinerary
/// day by day, with costs and reminders. State: the app-wide
/// [TripViewModel].
class MyTripPage extends StatelessWidget {
  const MyTripPage({super.key});

  static const routeName = '/my-trip';

  /// Opens My Trip over the bottom bar. The shell's view model, when
  /// [context] has one, goes along so "Explore places" can switch tabs.
  static Future<void> open(BuildContext context) =>
      Navigator.of(context, rootNavigator: true)
          .push(route(shell: maybeShell(context)));

  /// The page's route; [shell] (from [maybeShell]) lets "Explore places"
  /// switch tabs. Push it on the root navigator.
  static Route<void> route({ShellViewModel? shell}) => MaterialPageRoute(
        settings: const RouteSettings(name: routeName),
        builder: (_) => shell == null
            ? const MyTripPage()
            : ChangeNotifierProvider<ShellViewModel>.value(
                value: shell,
                child: const MyTripPage(),
              ),
      );

  static ShellViewModel? maybeShell(BuildContext context) {
    try {
      return context.read<ShellViewModel>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TripViewModel>();
    final c = context.tokenColors;
    final day = vm.currentDay;

    final Widget body;
    if (!vm.isLoaded) {
      body = const Center(child: CircularProgressIndicator());
    } else if (day == null) {
      body = TripEmptyState(onExplore: () => _explore(context));
    } else {
      body = Column(
        children: [
          TripDaySelector(
            days: vm.days,
            selected: vm.selectedDay,
            onSelect: vm.selectDay,
            onAddDay: vm.addDay,
          ),
          Expanded(
            child: day.items.isEmpty
                ? TripEmptyState(compact: true, onExplore: () => _explore(context))
                : _DayItems(day: day),
          ),
        ],
      );
    }

    return Scaffold(
      backgroundColor: c.surface,
      body: SafeArea(
        bottom: day == null,
        child: Column(
          children: [
            TripHeader(
              onBack: () => Navigator.of(context).maybePop(),
              menu: day == null ? null : _TripMenu(dayIndex: vm.selectedDay),
            ),
            Expanded(child: body),
          ],
        ),
      ),
      bottomNavigationBar: day == null
          ? null
          : TripTotalBar(
              dayLabel: day.label,
              dayTotal: vm.dayTotal(vm.selectedDay),
              tripTotal: vm.days.length > 1 ? vm.tripTotal : null,
            ),
    );
  }

  /// Back to the tabs, on Explore.
  static void _explore(BuildContext context) {
    final shell = maybeShell(context);
    Navigator.of(context, rootNavigator: true).popUntil((r) => r.isFirst);
    shell?.openExploreAt(ExploreTarget(ExploreTab.values.first));
  }
}

class _DayItems extends StatelessWidget {
  const _DayItems({required this.day});

  final TripDay day;

  @override
  Widget build(BuildContext context) {
    final vm = context.read<TripViewModel>();
    final c = context.tokenColors;
    return ReorderableListView.builder(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.page, AppSpacing.xs, AppSpacing.page, AppSpacing.section),
      buildDefaultDragHandles: false,
      itemCount: day.items.length,
      onReorder: vm.reorder,
      proxyDecorator: (child, _, __) => Material(
        type: MaterialType.transparency,
        elevation: 6,
        shadowColor: c.shadow.withValues(alpha: 0.3),
        child: child,
      ),
      itemBuilder: (context, i) {
        final item = day.items[i];
        return Padding(
          key: ValueKey(item.id),
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: Dismissible(
            key: ValueKey('dismiss-${item.id}'),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: AppSpacing.section),
              decoration: BoxDecoration(
                color: c.errorContainer,
                borderRadius: BorderRadius.circular(AppRadius.xl),
              ),
              child: Icon(Icons.delete_outline, color: c.onErrorContainer),
            ),
            onDismissed: (_) => _ItemActions.remove(context, item),
            child: TripItemCard(
              item: item,
              index: i,
              onTap: () => _ItemActions.open(context, item),
              onEditCost: () => _ItemActions.editCost(context, item),
            ),
          ),
        );
      },
    );
  }
}

enum _MenuAction { share, removeDay }

class _TripMenu extends StatelessWidget {
  const _TripMenu({required this.dayIndex});

  final int dayIndex;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final vm = context.read<TripViewModel>();
    final c = context.tokenColors;
    return Material(
      type: MaterialType.circle,
      color: tripCardColor(c),
      elevation: 1,
      shadowColor: c.shadow.withValues(alpha: 0.3),
      child: PopupMenuButton<_MenuAction>(
        tooltip: s.tripMore,
        icon: Icon(Icons.more_vert, color: c.onSurface),
        onSelected: (action) => switch (action) {
          _MenuAction.share => _share(context, vm.days),
          _MenuAction.removeDay => _confirmRemoveDay(context, vm, dayIndex),
        },
        itemBuilder: (_) => [
          PopupMenuItem(
            value: _MenuAction.share,
            child: ListTile(
              leading: const Icon(Icons.ios_share),
              title: Text(s.tripShare),
              contentPadding: EdgeInsets.zero,
            ),
          ),
          PopupMenuItem(
            value: _MenuAction.removeDay,
            child: ListTile(
              leading: Icon(Icons.delete_outline, color: c.error),
              title: Text(s.tripRemoveDay(vm.days[dayIndex].label),
                  style: TextStyle(color: c.error)),
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }

  static Future<void> _share(BuildContext context, List<TripDay> days) {
    final s = S.of(context);
    final buffer = StringBuffer(s.tripShareHeading);
    for (final day in days) {
      buffer
        ..writeln()
        ..writeln()
        ..write(day.label);
      for (final item in day.items) {
        final time = item.scheduledMinutes == null
            ? ''
            : '${formatMinutes(context, item.scheduledMinutes!)} — ';
        final category = item.category.isEmpty ? '' : ' (${item.category})';
        final cost = item.estimatedCost == null
            ? ''
            : ' · ${formatRm(item.estimatedCost!)}';
        buffer
          ..writeln()
          ..write('$time${item.title}$category$cost');
      }
    }
    return SharePlus.instance.share(
      ShareParams(text: buffer.toString(), subject: s.tripShareHeading),
    );
  }

  static Future<void> _confirmRemoveDay(
    BuildContext context,
    TripViewModel vm,
    int index,
  ) async {
    final s = S.of(context);
    final day = vm.days[index];
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.tripRemoveDay(day.label)),
        content: Text(s.tripRemoveDayBody(day.items.length)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(s.actionCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
                foregroundColor: context.tokenColors.error),
            child: Text(s.actionRemove),
          ),
        ],
      ),
    );
    if (confirmed == true) await vm.removeDay(index);
  }
}

enum _ItemAction { cost, reminder, clearReminder, move, remove }

/// The item sheet and what its rows do.
abstract final class _ItemActions {
  static Future<void> open(BuildContext context, TripItem item) async {
    final s = S.of(context);
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    final reminder = item.reminderAt;
    final action = await showModalBottomSheet<_ItemAction>(
      context: context,
      showDragHandle: true,
      backgroundColor: tripCardColor(c),
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.section, 0, AppSpacing.section, AppSpacing.sm),
                child: Text(item.title, style: text.titleMedium),
              ),
              ListTile(
                leading: const Icon(Icons.payments_outlined),
                title: Text(s.tripCostTitle),
                subtitle: Text(item.estimatedCost == null
                    ? s.tripAddCost
                    : formatRm(item.estimatedCost!)),
                onTap: () => Navigator.of(context).pop(_ItemAction.cost),
              ),
              ListTile(
                leading: const Icon(Icons.alarm_add_outlined),
                title: Text(reminder == null
                    ? s.tripSetReminder
                    : s.tripChangeReminder),
                subtitle: reminder == null
                    ? null
                    : Text(formatReminder(context, reminder)),
                onTap: () => Navigator.of(context).pop(_ItemAction.reminder),
              ),
              if (reminder != null)
                ListTile(
                  leading: const Icon(Icons.alarm_off_outlined),
                  title: Text(s.tripRemoveReminder),
                  onTap: () =>
                      Navigator.of(context).pop(_ItemAction.clearReminder),
                ),
              ListTile(
                leading: const Icon(Icons.drive_file_move_outlined),
                title: Text(s.tripMoveToDay),
                onTap: () => Navigator.of(context).pop(_ItemAction.move),
              ),
              ListTile(
                leading: Icon(Icons.delete_outline, color: c.error),
                title: Text(s.tripRemoveItem, style: TextStyle(color: c.error)),
                onTap: () => Navigator.of(context).pop(_ItemAction.remove),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
      ),
    );
    if (action == null || !context.mounted) return;
    switch (action) {
      case _ItemAction.cost:
        await editCost(context, item);
      case _ItemAction.reminder:
        await _pickReminder(context, item);
      case _ItemAction.clearReminder:
        await _setReminder(context, item, null);
      case _ItemAction.move:
        await _move(context, item);
      case _ItemAction.remove:
        await remove(context, item);
    }
  }

  static Future<void> editCost(BuildContext context, TripItem item) async {
    final vm = context.read<TripViewModel>();
    final result = await showDialog<({double? value})>(
      context: context,
      builder: (_) => _CostDialog(initial: item.estimatedCost),
    );
    if (result != null) await vm.setCost(item, result.value);
  }

  static Future<void> remove(BuildContext context, TripItem item) async {
    final s = S.of(context);
    final vm = context.read<TripViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    final removed = await vm.removeItem(item);
    if (removed == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(s.tripRemoved(item.title)),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: s.actionUndo,
          onPressed: () => vm.undoRemove(removed),
        ),
      ));
  }

  static Future<void> _pickReminder(BuildContext context, TripItem item) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final current = item.reminderAt;
    final start = current != null && current.isAfter(now)
        ? current
        : now.add(const Duration(hours: 1));
    final date = await showDatePicker(
      context: context,
      initialDate: start.isBefore(today) ? today : start,
      firstDate: today,
      lastDate: today.add(const Duration(days: 730)),
    );
    if (date == null || !context.mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(start),
    );
    if (time == null || !context.mounted) return;
    await _setReminder(context, item,
        DateTime(date.year, date.month, date.day, time.hour, time.minute));
  }

  static Future<void> _setReminder(
    BuildContext context,
    TripItem item,
    DateTime? at,
  ) async {
    final s = S.of(context);
    final vm = context.read<TripViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    final when = at == null ? '' : formatReminder(context, at);
    final outcome = await vm.setReminder(item, at);
    final SnackBarAction? action = outcome == ReminderOutcome.permissionDenied
        ? SnackBarAction(
            label: s.actionSettings,
            onPressed: vm.openNotificationSettings,
          )
        : null;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        behavior: SnackBarBehavior.floating,
        action: action,
        content: Text(switch (outcome) {
          ReminderOutcome.set => s.tripReminderSet(when),
          ReminderOutcome.cleared => s.tripReminderRemoved,
          ReminderOutcome.inPast => s.tripReminderPast,
          ReminderOutcome.permissionDenied => s.tripReminderDenied,
        }),
      ));
  }

  static Future<void> _move(BuildContext context, TripItem item) async {
    final s = S.of(context);
    final vm = context.read<TripViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    final from = vm.selectedDay;
    final c = context.tokenColors;
    // -1: a new day.
    final to = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      backgroundColor: tripCardColor(c),
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.section, 0, AppSpacing.section, AppSpacing.sm),
                child: Text(s.tripChooseDay,
                    style: AppTextStyles.textTheme.titleMedium),
              ),
              for (var i = 0; i < vm.days.length; i++)
                if (i != from) _dayTile(context, vm.days[i], i, item),
              ListTile(
                leading: const Icon(Icons.add),
                title: Text(s.placeNewDay),
                onTap: () => Navigator.of(context).pop(-1),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
      ),
    );
    if (to == null) return;
    final moved = to < 0
        ? await vm.moveItemToNewDay(item)
        : await vm.moveItem(item, to);
    final label = to < 0 ? vm.days.last.label : vm.days[to].label;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        behavior: SnackBarBehavior.floating,
        content:
            Text(moved ? s.tripMovedTo(label) : s.placeAlreadyInDay(label)),
      ));
  }

  static Widget _dayTile(
      BuildContext context, TripDay day, int index, TripItem item) {
    final s = S.of(context);
    final taken = day.items.any((i) => i.dedupeKey == item.dedupeKey);
    return ListTile(
      enabled: !taken,
      leading: const Icon(Icons.calendar_today_outlined),
      title: Text(day.label),
      subtitle: Text(taken ? s.placeAlreadyAdded : s.placeDayCount(day.items.length)),
      onTap: () => Navigator.of(context).pop(index),
    );
  }
}

/// Cost in MYR: numbers only, checked by [CostInput]. Pops `(value:)`,
/// with null for a cleared cost; null when cancelled.
class _CostDialog extends StatefulWidget {
  const _CostDialog({required this.initial});

  final double? initial;

  @override
  State<_CostDialog> createState() => _CostDialogState();
}

class _CostDialogState extends State<_CostDialog> {
  final _form = GlobalKey<FormState>();
  late final _controller = TextEditingController(
    text: widget.initial == null
        ? ''
        : formatRm(widget.initial!).substring(3).replaceAll(',', ''),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    Navigator.of(context).pop((value: CostInput.parse(_controller.text).value));
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return AlertDialog(
      title: Text(s.tripCostTitle),
      content: Form(
        key: _form,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            LengthLimitingTextInputFormatter(12),
          ],
          decoration: const InputDecoration(prefixText: 'RM ', hintText: '0.00'),
          validator: (value) => switch (CostInput.parse(value ?? '').error) {
            CostError.invalid => s.tripCostInvalid,
            CostError.tooLarge => s.tripCostTooLarge,
            null => null,
          },
          onFieldSubmitted: (_) => _save(),
        ),
      ),
      actions: [
        if (widget.initial != null)
          TextButton(
            onPressed: () => Navigator.of(context).pop((value: null)),
            child: Text(s.actionClear),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(s.actionCancel),
        ),
        FilledButton(onPressed: _save, child: Text(s.actionSave)),
      ],
    );
  }
}
