import 'package:flutter/material.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/data/repositories/push_repository.dart';
import 'package:kltheguide/features/auth/auth_flow.dart';
import 'package:kltheguide/features/events/event_detail_page.dart';
import 'package:kltheguide/features/events/event_format.dart';
import 'package:kltheguide/features/events/weekly_events_view_model.dart';
import 'package:kltheguide/features/events/widgets/event_poster.dart';
import 'package:kltheguide/features/events/widgets/event_widgets.dart';
import 'package:kltheguide/generated/l10n.dart';
import 'package:provider/provider.dart';

/// The "Get alerts when new free events are posted?" question, asked once,
/// the first time a member opens the events list.
class EventAlertsPromptViewModel {
  EventAlertsPromptViewModel(this._push);

  final PushRepository _push;

  Future<bool> shouldAsk() => _push.shouldAskForEventAlerts();

  /// Records the answer; on yes, shows the system prompt and subscribes.
  Future<void> answer({required bool allow}) async {
    await _push.markAskedForEventAlerts();
    if (allow) await _push.requestPermission();
  }
}

/// All of this week's free events, grouped by day (Today, Tomorrow, Sat 20
/// Dec...), each day a 2-column grid of uncropped poster cards. Ended events are never listed. Not a tab: opened from Home's
/// "See all" and from a weekly events notification.
class EventsListPage extends StatefulWidget {
  const EventsListPage({super.key});

  static const routeName = '/events';

  static MaterialPageRoute<void> route() => MaterialPageRoute(
        settings: const RouteSettings(name: routeName),
        builder: (_) => const EventsListPage(),
      );

  @override
  State<EventsListPage> createState() => _EventsListPageState();
}

class _EventsListPageState extends State<EventsListPage> {
  late final EventAlertsPromptViewModel _prompt =
      EventAlertsPromptViewModel(context.read<PushRepository>());

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeAskForAlerts());
  }

  Future<void> _maybeAskForAlerts() async {
    if (!mounted || !context.read<WeeklyEventsViewModel>().isMember) return;
    if (!await _prompt.shouldAsk() || !mounted) return;
    final s = S.of(context);
    final allow = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.notifications_active_outlined),
        title: Text(s.eventsAlertsTitle),
        content: Text(s.eventsAlertsBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(s.eventsAlertsNotNow),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(s.eventsAlertsAllow),
          ),
        ],
      ),
    );
    // Dismissed without an answer: ask again next time.
    if (allow == null) return;
    await _prompt.answer(allow: allow);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<WeeklyEventsViewModel>();
    final s = S.of(context);
    final c = context.tokenColors;

    return Scaffold(
      backgroundColor: c.surface,
      appBar: AppBar(
        title: Text(s.eventsAllTitle),
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
      ),
      body: SafeArea(
        top: false,
        child: !vm.isMember
            ? _MembersOnly(onSignIn: () => showSignIn(context))
            : RefreshIndicator(
                onRefresh: vm.refresh,
                child: _body(context, vm),
              ),
      ),
    );
  }

  Widget _body(BuildContext context, WeeklyEventsViewModel vm) {
    final s = S.of(context);
    switch (vm.status) {
      case EventsStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case EventsStatus.failed:
        return _Message(
          icon: Icons.cloud_off_outlined,
          text: s.eventsLoadFailed,
          action: OutlinedButton(
            onPressed: vm.refresh,
            child: Text(s.eventsRetry),
          ),
        );
      case EventsStatus.ready:
        break;
    }
    final days = vm.byDay;
    if (days.isEmpty) {
      return _Message(icon: Icons.event_outlined, text: s.eventsEmpty);
    }

    final format = EventFormat(context, vm.now);
    final text = AppTextStyles.textTheme;
    final c = context.tokenColors;
    const pad = EdgeInsets.symmetric(horizontal: AppSpacing.page);
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        for (final day in days) ...[
          SliverPadding(
            padding: pad.copyWith(top: AppSpacing.lg, bottom: AppSpacing.md),
            sliver: SliverToBoxAdapter(
              child: Semantics(
                header: true,
                child: Text(format.dayHeading(day.day),
                    style: text.titleLarge?.copyWith(color: c.onSurface)),
              ),
            ),
          ),
          SliverPadding(
            padding: pad,
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: AppSpacing.md,
                crossAxisSpacing: AppSpacing.md,
                childAspectRatio: EventPosterCard.aspectRatio,
              ),
              itemCount: day.events.length,
              itemBuilder: (context, i) {
                final event = day.events[i];
                return EventPosterCard(
                  event: event,
                  chip: EventTimeChip(
                    label: format.chip(event),
                    today: format.isToday(event),
                  ),
                  subtitle: [
                    format.timeRange(event),
                    if (event.venue.isNotEmpty) event.venue,
                  ].join(' · '),
                  onTap: () =>
                      Navigator.of(context).push(EventDetailPage.route(event)),
                );
              },
            ),
          ),
        ],
        const SliverPadding(
            padding: EdgeInsets.only(bottom: AppSpacing.section)),
      ],
    );
  }
}

/// A centred icon and text, still pull-to-refresh-able.
class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text, this.action});

  final IconData icon;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final style =
        AppTextStyles.textTheme.bodyLarge?.copyWith(color: c.onSurfaceVariant);
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.section),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 48, color: c.onSurfaceVariant),
                const SizedBox(height: AppSpacing.md),
                Text(text, textAlign: TextAlign.center, style: style),
                if (action != null) ...[
                  const SizedBox(height: AppSpacing.lg),
                  action!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Shown to a guest (for example after signing out on this page).
class _MembersOnly extends StatelessWidget {
  const _MembersOnly({required this.onSignIn});

  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return _Message(
      icon: Icons.lock_outline,
      text: '${s.eventsMembersOnly}\n${s.eventsGuestCountBody}',
      action: FilledButton(
        onPressed: onSignIn,
        child: Text(s.guestSignInToUnlock),
      ),
    );
  }
}
