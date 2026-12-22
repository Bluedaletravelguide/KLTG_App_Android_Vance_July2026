import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/features/events/event_format.dart';
import 'package:kltheguide/features/events/widgets/event_poster.dart';
import 'package:kltheguide/features/events/widgets/event_widgets.dart';
import 'package:kltheguide/generated/l10n.dart';
import 'package:kltheguide/data/models/weekly_event.dart';
import 'package:kltheguide/data/repositories/push_repository.dart';
import 'package:kltheguide/data/services/push_messaging_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakePush implements PushMessagingService {
  bool granted = true;
  bool grantOnRequest = true;
  int requests = 0;
  final List<String> calls = [];

  @override
  Future<void> init() async {}

  @override
  Future<bool> isPermissionGranted() async => granted;

  @override
  Future<bool> requestPermission() async {
    requests++;
    if (grantOnRequest) granted = true;
    return granted;
  }

  @override
  Future<void> subscribe(String topic) async => calls.add('sub:$topic');

  @override
  Future<void> unsubscribe(String topic) async => calls.add('unsub:$topic');

  @override
  Stream<PushMessage> get opened => const Stream.empty();

  @override
  Stream<PushMessage> get received => const Stream.empty();

  @override
  Future<PushMessage?> initialOpened() async => null;
}

void main() {
  group('WeeklyEvent', () {
    final row = {
      'id': 7,
      'title': 'Batik Workshop',
      'description': 'Learn batik.',
      'image': 'https://example.com/a.jpg',
      'venue': 'Central Market',
      'location_url': 'https://maps.app.goo.gl/x',
      'lat': '3.1456',
      'lng': '101.6953',
      'category': 'Workshop',
      'start_at': '2026-12-19 09:00:00',
      'end_at': '2026-12-19 12:00:00',
    };

    test('parses a row as city wall-clock time', () {
      final e = WeeklyEvent.tryParse(row)!;
      expect(e.id, '7');
      expect(e.startAt, DateTime(2026, 12, 19, 9));
      expect(e.endAt, DateTime(2026, 12, 19, 12));
      expect(e.lat, closeTo(3.1456, 1e-9));
      expect(e.mapsUri.toString(), 'https://maps.app.goo.gl/x');
      expect(e.isDateOnly, isFalse);
    });

    test('accepts a bare list or {events: [...]}, drops bad rows, sorts', () {
      final later = {...row, 'title': 'Later', 'start_at': '2026-12-20 10:00'};
      final bad = {...row, 'start_at': ''};
      final noTitle = {...row, 'title': ' '};
      for (final body in [
        [later, row, bad, noTitle],
        {
          'ok': true,
          'events': [later, row, bad, noTitle]
        },
      ]) {
        final list = WeeklyEvent.parseList(body);
        expect(list.map((e) => e.title), ['Batik Workshop', 'Later']);
      }
      expect(() => WeeklyEvent.parseList({'ok': false}), throwsFormatException);
    });

    test('ended: after its end, or after its start day without an end', () {
      final e = WeeklyEvent.tryParse(row)!;
      expect(e.hasEnded(DateTime(2026, 12, 19, 11, 59)), isFalse);
      expect(e.hasEnded(DateTime(2026, 12, 19, 12)), isTrue);

      final noEnd = WeeklyEvent.tryParse({...row, 'end_at': null})!;
      expect(noEnd.hasEnded(DateTime(2026, 12, 19, 23, 59)), isFalse);
      expect(noEnd.hasEnded(DateTime(2026, 12, 20)), isTrue);
    });

    test('maps link falls back to coordinates, then none', () {
      final coords = WeeklyEvent.tryParse({...row, 'location_url': ''})!;
      expect(coords.mapsUri!.queryParameters['query'], '3.1456,101.6953');
      final none = WeeklyEvent.tryParse(
          {...row, 'location_url': '', 'lat': '', 'lng': null})!;
      expect(none.mapsUri, isNull);
    });

    test('poster: thumb and full fall back to each other; credit', () {
      final both = WeeklyEvent.tryParse({
        ...row,
        'image_thumb': 'https://example.com/t.jpg',
        'poster_credit': 'Studio X',
      })!;
      expect(both.thumbUrl, 'https://example.com/t.jpg');
      expect(both.posterUrl, 'https://example.com/a.jpg');
      expect(both.posterCredit, 'Studio X');

      final fullOnly = WeeklyEvent.tryParse(row)!;
      expect(fullOnly.thumbUrl, 'https://example.com/a.jpg');
      final thumbOnly = WeeklyEvent.tryParse(
          {...row, 'image': '', 'image_thumb': 'https://example.com/t.jpg'})!;
      expect(thumbOnly.posterUrl, 'https://example.com/t.jpg');
      final none = WeeklyEvent.tryParse({...row, 'image': ''})!;
      expect(none.hasPoster, isFalse);
    });

    test('count', () {
      expect(WeeklyEvent.parseCount({'count': '4'}), 4);
      expect(WeeklyEvent.parseCount({'count': 0}), 0);
      expect(
          () => WeeklyEvent.parseCount({'ok': false}), throwsFormatException);
    });
  });

  group('PushRepository topic', () {
    late _FakePush service;
    late PushRepository repo;
    const topic = PushMessagingService.weeklyEventsTopic;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      service = _FakePush();
      repo = PushRepository(service: service);
    });

    test('guests are never subscribed', () async {
      await repo.setMember(false);
      expect(service.calls, ['unsub:$topic']);
    });

    test('member + toggle on + permission: subscribed; logout: unsubscribed',
        () async {
      await repo.setMember(true);
      await repo.setMember(true); // no repeat call
      await repo.setMember(false);
      expect(service.calls, ['sub:$topic', 'unsub:$topic']);
    });

    test('no permission: not subscribed', () async {
      service.granted = false;
      await repo.setMember(true);
      expect(service.calls, ['unsub:$topic']);
    });

    test('toggle off unsubscribes; on asks permission and subscribes',
        () async {
      await repo.setMember(true);
      await repo.setEnabled(false);
      service.granted = false;
      await repo.setEnabled(true);
      expect(service.requests, 1);
      expect(service.calls, ['sub:$topic', 'unsub:$topic', 'sub:$topic']);
    });

    test('event alerts question: once, only when not yet allowed', () async {
      service.granted = false;
      expect(await repo.shouldAskForEventAlerts(), isTrue);
      await repo.markAskedForEventAlerts();
      expect(await repo.shouldAskForEventAlerts(), isFalse);

      SharedPreferences.setMockInitialValues({});
      service.granted = true;
      expect(await repo.shouldAskForEventAlerts(), isFalse);
    });
  });

  group('UI', () {
    Widget app(Widget child, {double textScale = 1}) => MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: const [
            S.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: S.delegate.supportedLocales,
          home: MediaQuery.withClampedTextScaling(
            minScaleFactor: textScale,
            maxScaleFactor: textScale,
            child: Scaffold(body: child),
          ),
        );

    WeeklyEvent event(String start) => WeeklyEvent.tryParse({
          'title': 'A very long event title that needs two lines or more here',
          'venue': 'Central Market, Jalan Hang Kasturi',
          'start_at': start,
        })!;

    testWidgets('chip text: TONIGHT / TODAY / TOMORROW / weekday',
        (tester) async {
      late EventFormat format;
      await tester.pumpWidget(app(Builder(builder: (context) {
        format = EventFormat(context, DateTime(2026, 12, 18, 12));
        return const SizedBox();
      })));
      expect(format.chip(event('2026-12-18 19:00')), 'TONIGHT · 7 PM');
      expect(format.chip(event('2026-12-18 10:30')), 'TODAY · 10:30 AM');
      expect(format.chip(event('2026-12-19 09:00')), 'TOMORROW · 9 AM');
      expect(format.chip(event('2026-12-20 09:00')), 'SUN · 9 AM');
      expect(format.chip(event('2026-12-20 00:00')), 'SUN');
      expect(format.isToday(event('2026-12-18 19:00')), isTrue);
    });

    for (final scale in [1.0, 1.3]) {
      testWidgets('Home card without a poster lays out (text x$scale)',
          (tester) async {
        await tester.pumpWidget(app(
          textScale: scale,
          Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 296,
              child: EventCard(
                event: event('2026-12-18 19:00'),
                chipLabel: 'TONIGHT · 7 PM',
                today: true,
                onTap: () {},
              ),
            ),
          ),
        ));
        expect(tester.takeException(), isNull);
        expect(find.byType(PosterPlaceholder), findsOneWidget);
      });
    }

    testWidgets('grid card and detail hero without a poster', (tester) async {
      final e = event('2026-12-18 19:00');
      await tester.pumpWidget(app(ListView(children: [
        EventPosterHero(event: e, maxHeight: 400, top: 40),
        SizedBox(
          width: 170,
          height: 170 / EventPosterCard.aspectRatio,
          child: EventPosterCard(
            event: e,
            chip: const EventTimeChip(label: 'SAT · 9 AM', today: false),
            subtitle: '9:00 AM · Central Market',
            onTap: () {},
          ),
        ),
      ])));
      expect(tester.takeException(), isNull);
      expect(find.byType(PosterPlaceholder), findsNWidgets(2));
    });
  });
}
