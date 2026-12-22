import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kltheguide/data/models/opening_hours.dart';
import 'package:kltheguide/data/models/place.dart';
import 'package:kltheguide/data/repositories/bookmark_repository.dart';
import 'package:kltheguide/data/repositories/trip_repository.dart';
import 'package:kltheguide/features/place/place_detail_page.dart';
import 'package:kltheguide/features/place/place_detail_view_model.dart';
import 'package:kltheguide/generated/l10n.dart';
import 'package:kltheguide/services/trip_planner_service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _full = Place(
  title: 'Kwai Chai Hong',
  images: ['a.jpg', 'b.jpg', 'c.jpg'],
  content: 'A restored 1920s alleyway.',
  content2: 'Murals and lanterns.',
  location: 'Lorong Panggung, City Centre, 50000 Kuala Lumpur',
  hours: '9:00 AM – 12:00 AM daily',
  phone: '03-1234 5678 / 012-345 6789',
  website: 'kwaichaihong.com',
  category: 'Explore KL',
  subCategory: 'Historical Sites',
);

void main() {
  group('OpeningHours.parse', () {
    test('simple daily ranges', () {
      for (final text in [
        '9:00 AM – 12:00 AM daily',
        '9am - 6pm',
        'Daily: 10.00am to 6.00pm',
        '10:00 a.m. – 10:00 p.m. (daily)',
        'Open daily 8:30AM-5:30PM',
      ]) {
        expect(OpeningHours.parse(text), isNotNull, reason: text);
      }
      final h = OpeningHours.parse('9:00 AM – 12:00 AM daily')!;
      expect((h.opensAt, h.closesAt), (9 * 60, 0));
    });

    test('all day', () {
      expect(OpeningHours.parse('Open 24 hours')?.allDay, isTrue);
      expect(OpeningHours.parse('24/7')?.allDay, isTrue);
    });

    test('anything less clear is not read', () {
      for (final text in [
        '',
        'Mon-Fri 9am-5pm',
        '9am-5pm / Sat 10am-2pm',
        '9:00 - 17:00',
        '9am - 6pm, closed on Mondays',
        'Varies',
        '13:00 PM - 5 PM',
      ]) {
        expect(OpeningHours.parse(text), isNull, reason: text);
      }
    });

    test('open at, including past midnight', () {
      final late = OpeningHours.parse('6pm - 2am')!;
      DateTime at(int h, int m) => DateTime.utc(2026, 1, 1, h, m);
      expect(late.isOpenAt(at(23, 0)), isTrue);
      expect(late.isOpenAt(at(1, 59)), isTrue);
      expect(late.isOpenAt(at(2, 0)), isFalse);
      expect(late.isOpenAt(at(12, 0)), isFalse);
      final day = OpeningHours.parse('9am - 5pm daily')!;
      expect(day.isOpenAt(at(9, 0)), isTrue);
      expect(day.isOpenAt(at(17, 0)), isFalse);
    });

    test('Kuala Lumpur time is UTC+8', () {
      expect(OpeningHours.klNow(DateTime.utc(2026, 1, 1, 20)).hour, 4);
    });
  });

  group('Place', () {
    test('derived fields', () {
      expect(_full.chipLabel, 'Historical Sites · City Centre');
      expect(_full.phoneNumbers, ['03-1234 5678', '012-345 6789']);
      expect(_full.websiteUri.toString(), 'https://kwaichaihong.com');
      expect(const Place(title: 'x', hours: '10am-6pm / Sun 10am-2pm').hoursText,
          '10am-6pm\nSun 10am-2pm');
      expect(const Place(title: 'x', hours: 'Open 24/7').hoursText, 'Open 24/7');
    });

    test('maps link: locationurl, a link as location, else a search', () {
      expect(const Place(title: 'x', locationUrl: 'https://maps.app/x')
              .mapsUri
              .toString(),
          'https://maps.app/x');
      const linkOnly = Place(title: 'x', location: 'https://goo.gl/maps/y');
      expect(linkOnly.address, '');
      expect(linkOnly.mapsUri.toString(), 'https://goo.gl/maps/y');
      final search = _full.mapsUri!;
      expect(search.host, 'www.google.com');
      expect(search.queryParameters['query'], startsWith('Kwai Chai Hong, Lorong'));
      expect(const Place(title: 'x').mapsUri, isNull);
    });

    test('round-trips through a bookmark entry', () {
      final entry = jsonDecode(jsonEncode(BookmarkRepository.encodePlace(_full)));
      expect(BookmarkRepository.isPlaceEntry(entry), isTrue);
      final back = Place.fromJson((entry as Map).cast<String, dynamic>());
      expect(back.images, _full.images);
      expect(back.id, _full.id);
      expect(back.chipLabel, _full.chipLabel);
    });
  });

  group('repositories', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({
        'bookmarks': [jsonEncode({'id': '123', 'title': 'A blog post'})],
      });
      TripPlannerService.resetForTesting();
    });

    test('saving a place keeps blog bookmarks', () async {
      final repo = BookmarkRepository();
      expect(await repo.isSaved(_full), isFalse);
      await repo.setSaved(_full, saved: true);
      await repo.setSaved(_full, saved: true); // no duplicate
      expect(await repo.isSaved(_full), isTrue);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getStringList('bookmarks'), hasLength(2));

      await repo.setSaved(_full, saved: false);
      expect(await repo.isSaved(_full), isFalse);
      expect(prefs.getStringList('bookmarks')!.single, contains('A blog post'));
    });

    test('trip: new day, then no duplicate in the same day', () async {
      final trips = TripRepository();
      final first = await trips.addPlace(_full);
      expect((first.dayLabel, first.added), ('Day 1', true));
      final again = await trips.addPlace(_full, dayIndex: 0);
      expect(again.added, isFalse);
      final other = await trips.addPlace(_full);
      expect((other.dayLabel, other.added), ('Day 2', true));
      expect(TripRepository.dayHasPlace(trips.days.value[0], _full), isTrue);
      expect(trips.days.value[0].items.single.category, 'Explore KL');
    });
  });

  group('PlaceDetailViewModel', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
      TripPlannerService.resetForTesting();
    });

    PlaceDetailViewModel vm(Place place, {required DateTime utc}) =>
        PlaceDetailViewModel(
          place: place,
          bookmarks: BookmarkRepository(),
          trips: TripRepository(),
          clock: () => utc,
        );

    test('status only for readable hours, in KL time', () {
      // 02:00 UTC = 10:00 in KL.
      final morning = DateTime.utc(2026, 1, 1, 2);
      expect(vm(_full, utc: morning).openStatus, OpenStatus.open);
      expect(vm(const Place(title: 'x', hours: '6pm - 2am'), utc: morning).openStatus,
          OpenStatus.closed);
      expect(vm(const Place(title: 'x', hours: 'Mon-Fri 9-5'), utc: morning).openStatus,
          isNull);
    });

    test('toggle saved', () async {
      final model = vm(_full, utc: DateTime.utc(2026));
      await model.init();
      expect(model.isSaved, isFalse);
      expect(await model.toggleSaved(), isTrue);
      expect(await BookmarkRepository().isSaved(_full), isTrue);
      expect(await model.toggleSaved(), isFalse);
    });
  });

  group('PlaceDetailPage', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
      TripPlannerService.resetForTesting();
    });

    Future<void> pump(WidgetTester tester, Place place,
        {Brightness brightness = Brightness.light}) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MultiProvider(
        providers: [
          Provider(create: (_) => BookmarkRepository()),
          Provider(create: (_) => TripRepository()),
        ],
        child: MaterialApp(
          theme: ThemeData(brightness: brightness),
          localizationsDelegates: const [
            S.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: S.delegate.supportedLocales,
          home: PlaceDetailPage(place: place),
        ),
      ));
      await tester.pump();
    }

    testWidgets('title only: no empty cards, no counter', (tester) async {
      await pump(tester, const Place(title: 'Just a name'));
      expect(find.text('Just a name'), findsOneWidget);
      expect(find.text('Location'), findsNothing);
      expect(find.text('Open in Maps'), findsNothing);
      expect(find.textContaining(' / '), findsNothing);
      expect(find.text('Add to My Trip'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('full place, dark mode: counter, contact rows, location',
        (tester) async {
      await pump(tester, _full, brightness: Brightness.dark);
      expect(find.text('1 / 3'), findsOneWidget);
      expect(find.text('Historical Sites · City Centre'), findsOneWidget);
      expect(find.text('9:00 AM – 12:00 AM daily'), findsOneWidget);
      expect(find.text('Murals and lanterns.'), findsOneWidget);
      // The page's vertical list, not the photo PageView.
      await tester.scrollUntilVisible(find.text('Open in Maps'), 200,
          scrollable: find
              .descendant(
                  of: find.byType(ListView), matching: find.byType(Scrollable))
              .first);
      expect(find.text('03-1234 5678'), findsOneWidget);
      expect(find.text('012-345 6789'), findsOneWidget);
      expect(find.text('kwaichaihong.com'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Add to My Trip: pick a day, then "already in" on repeat',
        (tester) async {
      await pump(tester, _full);
      await tester.tap(find.text('Add to My Trip'));
      await tester.pumpAndSettle();
      expect(find.text('Add to which day?'), findsOneWidget);
      await tester.tap(find.text('New day'));
      await tester.pumpAndSettle();
      expect(find.text('Added to Day 1'), findsOneWidget);

      await tester.tap(find.text('Add to My Trip'));
      await tester.pumpAndSettle();
      expect(find.text('Already added'), findsOneWidget);
      await tester.tap(find.text('Day 1'));
      await tester.pumpAndSettle();
      expect(find.text('Already in Day 1'), findsOneWidget);
      expect(TripPlannerService.days.value.single.items, hasLength(1));
    });
  });
}
