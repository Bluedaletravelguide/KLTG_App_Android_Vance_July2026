import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kltheguide/data/repositories/trip_repository.dart';
import 'package:kltheguide/data/services/reminder_scheduler.dart';
import 'package:kltheguide/data/services/trip_reminder_sync.dart';
import 'package:kltheguide/features/trip/my_trip_page.dart';
import 'package:kltheguide/features/trip/trip_view_model.dart';
import 'package:kltheguide/generated/l10n.dart';
import 'package:kltheguide/models/trip_item.dart';
import 'package:kltheguide/services/trip_planner_service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Records what would be scheduled.
class _FakeScheduler implements ReminderScheduler {
  bool allow = true;
  int permissionRequests = 0;
  final scheduled = <String, TripReminder>{};
  final log = <String>[];

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return allow;
  }

  @override
  Future<void> openSettings() async {}

  @override
  Future<void> schedule(TripReminder r) async {
    scheduled[r.itemId] = r;
    log.add('schedule ${r.title} ${r.dayLabel}');
  }

  @override
  Future<void> cancel(String itemId) async {
    scheduled.remove(itemId);
    log.add('cancel $itemId');
  }

  @override
  Future<void> replaceAll(Iterable<TripReminder> reminders) async {
    scheduled
      ..clear()
      ..addEntries(reminders.map((r) => MapEntry(r.itemId, r)));
    log.add('replaceAll ${reminders.length}');
  }
}

// What a trip saved by the previous app version looks like: no ids, no
// reminders.
final _legacyDay1 = jsonEncode({
  'label': 'Day 1',
  'items': [
    {
      'title': 'Batu Caves',
      'imageUrl': 'https://example.com/b.jpg',
      'description': 'Temple caves',
      'address': 'Gombak',
      'mapsUrl': '',
      'hours': '7am - 9pm',
      'contact': '',
      'website': '',
      'category': 'Explore KL',
      'scheduledMinutes': 540,
      'estimatedCost': 12.0,
    },
    {
      'title': 'Jalan Alor',
      'imageUrl': '',
      'category': 'Explore KL',
      'scheduledMinutes': null,
      'estimatedCost': null,
    },
  ],
});
final _legacyDay2 = jsonEncode({'label': 'Day 2', 'items': []});

final _now = DateTime(2026, 12, 14, 10);
DateTime _clock() => _now;

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({
      'trip_days': [_legacyDay1, _legacyDay2],
    });
    TripPlannerService.resetForTesting();
  });

  group('saved trips from the previous version', () {
    test('load unchanged, get ids that stay the same', () async {
      await TripPlannerService.ensureLoaded();
      final days = TripPlannerService.days.value;
      expect(days.map((d) => d.label), ['Day 1', 'Day 2']);
      final caves = days[0].items[0];
      expect(caves.title, 'Batu Caves');
      expect(caves.scheduledMinutes, 540);
      expect(caves.estimatedCost, 12.0);
      expect(caves.hours, '7am - 9pm');
      expect(caves.reminderAt, isNull);
      expect(caves.id, isNotEmpty);
      expect(days[0].items[1].id, isNot(caves.id));

      // Saved straight away: a reload gives the same ids.
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getStringList('trip_days')!;
      expect(stored[0], contains('"id":"${caves.id}"'));
      TripPlannerService.resetForTesting();
      await TripPlannerService.ensureLoaded();
      expect(TripPlannerService.days.value[0].items[0].id, caves.id);
    });

    test('reminder round-trips; other keys unchanged', () {
      final at = DateTime(2026, 12, 20, 9, 30);
      final item = const TripItem(
        id: 'x',
        title: 'T',
        imageUrl: '',
        category: 'Shop',
        estimatedCost: 5,
      ).copyWith(reminderAt: at);
      final json = item.toJson();
      expect(json.keys, containsAll(['title', 'imageUrl', 'scheduledMinutes', 'estimatedCost']));
      final back = TripItem.fromJson(jsonDecode(jsonEncode(json)));
      expect(back.reminderAt, at);
      expect(back.estimatedCost, 5);
      expect(back.copyWith(reminderAt: null).reminderAt, isNull);
      expect(back.copyWith(estimatedCost: null).reminderAt, at);
    });
  });

  group('CostInput', () {
    test('accepts amounts', () {
      for (final (text, value) in [
        ('', null),
        ('25', 25.0),
        ('25.5', 25.5),
        ('25.50', 25.5),
        ('1,250.00', 1250.0),
        ('25,50', 25.5),
        ('RM 12', 12.0),
        ('0', 0.0),
      ]) {
        final input = CostInput.parse(text);
        expect(input.isValid, isTrue, reason: text);
        expect(input.value, value, reason: text);
      }
    });

    test('refuses the rest', () {
      for (final text in ['-5', 'abc', '12.345', '1.2.3', '.', '12,3456']) {
        expect(CostInput.parse(text).error, CostError.invalid, reason: text);
      }
      expect(CostInput.parse('2000000').error, CostError.tooLarge);
    });
  });

  group('TripRepository', () {
    late TripRepository repo;
    setUp(() async {
      repo = TripRepository();
      await repo.load();
    });
    List<String> titles(int day) =>
        repo.days.value[day].items.map((i) => i.title).toList();

    test('reorder, move (no duplicates), remove and undo', () async {
      await repo.reorderItem(0, 1, 0);
      expect(titles(0), ['Jalan Alor', 'Batu Caves']);

      final caves = repo.days.value[0].items[1];
      expect(await repo.moveItem(caves.id, 1), isTrue);
      expect(titles(0), ['Jalan Alor']);
      expect(titles(1), ['Batu Caves']);
      expect(repo.days.value[1].items.single.estimatedCost, 12.0);

      // Same place already in day 2: refused.
      await TripPlannerService.addItem(0, caves.copyWith(id: ''));
      final copy = repo.days.value[0].items.last;
      expect(await repo.moveItem(copy.id, 1), isFalse);

      final removed = await repo.removeItem(repo.days.value[0].items.first.id);
      expect(titles(0), ['Batu Caves']);
      await repo.restoreItem(removed!);
      expect(titles(0), ['Jalan Alor', 'Batu Caves']);
    });

    test('cost, reminder, and removing a day renumbers', () async {
      final alor = repo.days.value[0].items[1];
      await repo.setCost(alor.id, 45);
      final at = DateTime(2026, 12, 20, 19, 30);
      await repo.setReminder(alor.id, at);
      expect(repo.days.value[0].items[1].estimatedCost, 45);
      expect(repo.days.value[0].items[1].reminderAt, at);
      expect(repo.days.value[0].totalCost, 57);

      await repo.removeDay(0);
      expect(repo.days.value.single.label, 'Day 1');
      expect(repo.days.value.single.items, isEmpty);
    });
  });

  group('reminders', () {
    test('a stable notification id per item', () {
      expect(TripReminder.notificationIdFor('abc'),
          TripReminder.notificationIdFor('abc'));
      expect(TripReminder.notificationIdFor('abc'),
          isNot(TripReminder.notificationIdFor('abd')));
      expect(TripReminder.notificationIdFor('abc'), greaterThanOrEqualTo(0));
    });

    test('sync: launch reschedules upcoming; changes follow', () async {
      // Saved reminders: one upcoming, one past.
      final repo = TripRepository();
      await repo.load();
      final caves = repo.days.value[0].items[0];
      final alor = repo.days.value[0].items[1];
      await repo.setReminder(caves.id, DateTime(2026, 12, 15, 9));
      await repo.setReminder(alor.id, DateTime(2026, 12, 1, 9));

      final scheduler = _FakeScheduler();
      final sync = TripReminderSync(repo, scheduler, clock: _clock);
      await sync.start();
      expect(scheduler.scheduled.keys, [caves.id]);

      await repo.moveItem(caves.id, 1);
      await sync.idle;
      expect(scheduler.scheduled[caves.id]!.dayLabel, 'Day 2');

      await repo.setReminder(caves.id, null);
      await sync.idle;
      expect(scheduler.scheduled, isEmpty);

      await repo.setReminder(caves.id, DateTime(2026, 12, 16, 8));
      await sync.idle;
      expect(scheduler.scheduled, contains(caves.id));
      final removed = await repo.removeItem(caves.id);
      await sync.idle;
      expect(scheduler.scheduled, isEmpty);
      await repo.restoreItem(removed!);
      await sync.idle;
      expect(scheduler.scheduled, contains(caves.id));
      sync.dispose();
    });

    test('permission asked only when setting one; denied saves nothing',
        () async {
      final scheduler = _FakeScheduler()..allow = false;
      final vm = TripViewModel(
        repository: TripRepository(),
        reminders: scheduler,
        clock: _clock,
      );
      await vm.init();
      expect(scheduler.permissionRequests, 0);
      final item = vm.days[0].items[0];

      expect(await vm.setReminder(item, DateTime(2026, 12, 1)),
          ReminderOutcome.inPast);
      expect(await vm.setReminder(item, DateTime(2026, 12, 15)),
          ReminderOutcome.permissionDenied);
      expect(vm.days[0].items[0].reminderAt, isNull);

      scheduler.allow = true;
      expect(await vm.setReminder(item, DateTime(2026, 12, 15)),
          ReminderOutcome.set);
      expect(vm.days[0].items[0].reminderAt, DateTime(2026, 12, 15));
      expect(scheduler.permissionRequests, 2);
      vm.dispose();
    });
  });

  group('MyTripPage', () {
    Future<TripViewModel> pump(WidgetTester tester,
        {Brightness brightness = Brightness.light}) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final vm = TripViewModel(
        repository: TripRepository(),
        reminders: _FakeScheduler(),
        clock: _clock,
      );
      await tester.pumpWidget(ChangeNotifierProvider.value(
        value: vm,
        child: MaterialApp(
          theme: ThemeData(brightness: brightness),
          localizationsDelegates: const [
            S.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: S.delegate.supportedLocales,
          home: const MyTripPage(),
        ),
      ));
      vm.init();
      await tester.pumpAndSettle();
      return vm;
    }

    testWidgets('empty trip: message and Explore button', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await pump(tester);
      expect(find.text('Your trip is empty'), findsOneWidget);
      expect(find.text('Explore places'), findsOneWidget);
      expect(find.textContaining('Estimated'), findsNothing);
    });

    testWidgets('days, items, totals; empty day; dark mode', (tester) async {
      await pump(tester, brightness: Brightness.dark);
      expect(find.text('Day 1'), findsOneWidget);
      expect(find.text('Day 2'), findsOneWidget);
      expect(find.text('Batu Caves'), findsOneWidget);
      expect(find.text('9:00 AM'), findsOneWidget);
      expect(find.text('RM 12'), findsOneWidget);
      expect(find.text('Add cost'), findsOneWidget);
      expect(find.text('Estimated Day 1 total'), findsOneWidget);
      expect(find.text('RM 12.00'), findsOneWidget);
      expect(find.text('Trip total RM 12.00'), findsOneWidget);

      await tester.tap(find.text('Day 2'));
      await tester.pumpAndSettle();
      expect(find.text('Nothing planned for this day yet.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('cost: validated, then totals update', (tester) async {
      await pump(tester);
      await tester.tap(find.text('Add cost'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), '12.345');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Enter an amount like 25 or 25.50'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), '28');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('RM 28'), findsOneWidget);
      expect(find.text('RM 40.00'), findsOneWidget);
    });

    testWidgets('swipe to remove, then undo', (tester) async {
      await pump(tester);
      await tester.drag(find.text('Jalan Alor'), const Offset(-500, 0));
      await tester.pumpAndSettle();
      expect(find.text('Jalan Alor'), findsNothing);
      expect(find.text('Removed Jalan Alor'), findsOneWidget);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(find.text('Jalan Alor'), findsOneWidget);
    });
  });
}
