import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/models/explore_item.dart';
import 'package:kltheguide/data/repositories/content_repository.dart';
import 'package:kltheguide/data/repositories/explore_repository.dart';
import 'package:kltheguide/data/services/api_client.dart';
import 'package:kltheguide/data/services/api_exception.dart';
import 'package:kltheguide/data/services/response_cache.dart';
import 'package:kltheguide/features/explore/explore_catalog.dart';
import 'package:kltheguide/features/explore/explore_page.dart';
import 'package:kltheguide/features/explore/explore_view_model.dart';
import 'package:kltheguide/features/explore/widgets/explore_grid.dart';
import 'package:kltheguide/generated/l10n.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

ExploreItem _place(String title, {String location = ''}) => ExploreItem(
    kind: ExploreItemKind.place, title: title, image: 'x.jpg', location: location);

/// Hands out one controllable stream per source; records what was asked.
class _FakeRepository implements ExploreRepository {
  final Map<String, StreamController<Result<ExploreFeed>>> streams = {};
  final List<String> requested = [];

  StreamController<Result<ExploreFeed>> _open(String id) {
    requested.add(id);
    return streams[id] = StreamController<Result<ExploreFeed>>();
  }

  @override
  Stream<Result<ExploreFeed>> watchListings(String action, {String? category}) =>
      _open(category == null ? action : '${action}_$category').stream;

  @override
  Stream<Result<ExploreFeed>> watchHighlights() => _open('highlights').stream;

  @override
  Stream<Result<ExploreFeed>> watchBlogPosts() => _open('blog').stream;

  /// Sends [items] as the source's last value, then closes it.
  Future<void> answer(String id, List<ExploreItem> items,
      {bool saved = false, bool settle = true}) async {
    streams[id]!
      ..add(Result.ok(ExploreFeed(items, isSaved: saved)))
      ..close();
    if (settle) await pumpEventQueue();
  }

  Future<void> fail(String id) async {
    streams[id]!
      ..add(const Result.error(ApiException(ApiErrorKind.network, 'offline')))
      ..close();
    await pumpEventQueue();
  }
}

void main() {
  group('shortLocationOf', () {
    test('takes the area before the postcode and city', () {
      expect(shortLocationOf('Jalan Alor, Bukit Bintang, 50200 Kuala Lumpur'),
          'Bukit Bintang');
      expect(
          shortLocationOf(
              'No 1, Jalan SS2/24, Taman SEA, 47400 Petaling Jaya, Selangor, Malaysia'),
          'Petaling Jaya');
      expect(shortLocationOf('Gombak, 68100 Batu Caves, Selangor'), 'Batu Caves');
    });

    test('skips states, falls back to the city', () {
      expect(shortLocationOf('Pulau Redang, Terengganu'), 'Pulau Redang');
      expect(shortLocationOf('50088 Kuala Lumpur, Malaysia'), 'Kuala Lumpur');
    });

    test('empty for nothing usable', () {
      expect(shortLocationOf(''), '');
      expect(shortLocationOf('https://maps.app.goo.gl/abc'), '');
      expect(shortLocationOf('Malaysia'), '');
    });
  });

  group('ExploreItem parsing', () {
    test('listings drop rows without title or image', () {
      final items = ExploreItem.parseListings([
        {'title': 'A', 'image': 'a.jpg', 'location': 'Chinatown, 50000 Kuala Lumpur'},
        {'title': '', 'image': 'b.jpg'},
        {'title': 'C', 'image': 'https://x/uploads/'},
        'junk',
      ]);
      expect(items.map((i) => i.title), ['A']);
      expect(items.single.shortLocation, 'Chinatown');
    });

    test('a non-list listing response is empty', () {
      expect(ExploreItem.parseListings({}), isEmpty);
      expect(ExploreItem.parseListings(null), isEmpty);
    });

    test('blog posts', () {
      final items = ExploreItem.parseBlogPosts({
        'items': [
          {
            'title': 'Post',
            'published': '2026-01-02T10:00:00+08:00',
            'images': [
              {'url': 'p.jpg'}
            ],
          },
        ],
      });
      expect(items.single.image, 'p.jpg');
      expect(items.single.published, isNotNull);
      expect(items.single.article?['title'], 'Post');
    });

    test('highlights keep page order', () {
      final items = ExploreItem.highlightsFrom({'traveltips': 't.jpg'});
      expect(items.map((i) => i.highlightIndex), [0, 1, 2]);
      expect(items.last.image, 't.jpg');
    });
  });

  group('catalog', () {
    test('chip ids are unique per tab, sources unique overall', () {
      final sourceIds = <String>{};
      for (final tab in ExploreTab.values) {
        final ids = tab.chips.map((c) => c.id).toList();
        expect(ids.toSet().length, ids.length, reason: tab.name);
        expect(ids, isNot(contains(ExploreChip.allId)));
        for (final source in tab.allSources) {
          expect(sourceIds.add(source.id), isTrue, reason: source.id);
        }
      }
    });

    test('All only for tabs with several chips', () {
      expect(ExploreTab.exploreKl.defaultChip.id, ExploreChip.allId);
      // WTD, HS, PWOR x4, WTE x3, NL x3, KL4K, SS x3, P.
      expect(ExploreTab.exploreKl.allChip.sources.length, 17);
      expect(ExploreTab.shop.hasChips, isFalse);
      expect(ExploreTab.shop.defaultChip.sources.single.action, 'appShop');
      expect(ExploreTab.shop.chipById(ExploreChip.allId), isNull);
      expect(ExploreTab.stay.chipById('bh')?.sources.single.action,
          'appStay_bh');
    });
  });

  group('ExploreRepository', () {
    late Object? Function() response;
    late ExploreRepository repository;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      final api = ApiClient(
        httpClient: MockClient((_) async {
          final body = response();
          if (body == null) throw http.ClientException('offline');
          return http.Response(jsonEncode(body), 200);
        }),
      );
      final cache = ResponseCache();
      repository = ExploreRepository(
        apiClient: api,
        cache: cache,
        content: ContentRepository(apiClient: api, cache: cache),
      );
    });

    List<(int, bool)> summary(List<Result<ExploreFeed>> results) => [
          for (final r in results)
            ((r as Ok<ExploreFeed>).value.items.length, r.value.isSaved),
        ];

    test('fresh, then saved + fresh, then saved only when offline', () async {
      response = () => [
            {'title': 'A', 'image': 'a.jpg'},
          ];
      expect(summary(await repository.watchListings('appSpa').toList()),
          [(1, false)]);
      await pumpEventQueue();

      response = () => [
            {'title': 'A', 'image': 'a.jpg'},
            {'title': 'B', 'image': 'b.jpg'},
          ];
      expect(summary(await repository.watchListings('appSpa').toList()),
          [(1, true), (2, false)]);
      await pumpEventQueue();

      response = () => null;
      expect(summary(await repository.watchListings('appSpa').toList()),
          [(2, true)]);
    });

    test('offline with nothing saved is an error', () async {
      response = () => null;
      final results =
          await repository.watchListings('appExploreKL_NL', category: 'nm').toList();
      expect(results.single, isA<Error<ExploreFeed>>());
    });
  });

  group('ExploreViewModel', () {
    late _FakeRepository repo;
    setUp(() => repo = _FakeRepository());

    test('loads only the selected chip, lazily', () {
      final vm = ExploreViewModel(
        repository: repo,
        initial: const ExploreTarget(ExploreTab.stay, chipId: 'bh'),
      );
      expect(vm.tab, ExploreTab.stay);
      expect(vm.chip.id, 'bh');
      expect(repo.requested, ['appStay_bh']);
      expect(vm.grid.status, ExploreGridStatus.loading);

      vm.selectChip(ExploreChip.allId);
      expect(repo.requested,
          ['appStay_bh', 'appStay_top', 'appStay_h', 'appStay_bks']);
      vm.dispose();
    });

    test('unknown chip falls back to the default chip', () {
      final vm = ExploreViewModel(
        repository: repo,
        initial: const ExploreTarget(ExploreTab.medical, chipId: 'nope'),
      );
      expect(vm.chip.id, ExploreChip.allId);
      vm.dispose();
    });

    test('a multi-source chip shows cards as they come, interleaved, '
        'without repeats', () async {
      final vm = ExploreViewModel(
        repository: repo,
        initial: const ExploreTarget(ExploreTab.exploreKl, chipId: 'nl'),
      );
      await repo.answer('appExploreKL_NL_nl', [_place('Zouk'), _place('Pisco')]);
      expect(vm.grid.status, ExploreGridStatus.ready);
      expect(vm.grid.isLoadingMore, isTrue);

      await repo.answer('appExploreKL_NL_bars', [_place('Pisco'), _place('Skybar')]);
      await repo.answer('appExploreKL_NL_nm', [_place('Jalan Alor')]);
      final grid = vm.grid;
      expect(grid.isLoadingMore, isFalse);
      expect(grid.entries.map((e) => e.item.title),
          ['Zouk', 'Pisco', 'Jalan Alor', 'Skybar']);
      expect(grid.entries[1].source.category, 'bars');
      expect(grid.entries[2].source.category, 'nm');
      vm.dispose();
    });

    test('empty, error and offline states', () async {
      final vm = ExploreViewModel(
        repository: repo,
        initial: const ExploreTarget(ExploreTab.shop),
      );
      await repo.answer('appShop', []);
      expect(vm.grid.status, ExploreGridStatus.empty);

      vm.selectTab(ExploreTab.spa);
      await repo.fail('appSpa');
      expect(vm.grid.status, ExploreGridStatus.error);

      final refreshed = vm.retry();
      await repo.answer('appSpa', [_place('Spa')], saved: true);
      await refreshed;
      expect(vm.grid.status, ExploreGridStatus.ready);
      expect(vm.grid.isOffline, isTrue);
      vm.dispose();
    });

    test('refresh keeps cards while reloading', () async {
      final vm = ExploreViewModel(
        repository: repo,
        initial: const ExploreTarget(ExploreTab.spa),
      );
      await repo.answer('appSpa', [_place('Old')]);
      unawaited(vm.refresh());
      expect(vm.grid.entries.single.item.title, 'Old');
      await repo.answer('appSpa', [_place('New')]);
      expect(vm.grid.entries.single.item.title, 'New');
      vm.dispose();
    });
  });

  group('ExplorePage', () {
    Future<_FakeRepository> pumpPage(WidgetTester tester,
        {Size size = const Size(360, 780), double textScale = 1}) async {
      final repo = _FakeRepository();
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        Provider<ExploreRepository>.value(
          value: repo,
          child: MaterialApp(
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
              child: const Scaffold(body: ExplorePage()),
            ),
          ),
        ),
      );
      return repo;
    }

    testWidgets('skeletons, then cards with "location · sub-category"',
        (tester) async {
      final repo = await pumpPage(tester);
      expect(find.text('Explore KL'), findsWidgets);
      expect(find.text('My Trip'), findsOneWidget);
      expect(find.byType(ExploreCardSkeleton), findsWidgets);

      await tester.ensureVisible(find.text('Places To Stay'));
      await tester.tap(find.text('Places To Stay'));
      await tester.pump();
      expect(find.text('All'), findsOneWidget);
      expect(find.text('Budget Hotels'), findsOneWidget);
      for (final id in ['appStay_top', 'appStay_h', 'appStay_bh', 'appStay_bks']) {
        await repo.answer(id, [
          _place('Hotel $id', location: 'Jalan Ampang, KLCC, 50450 Kuala Lumpur'),
        ], settle: false);
      }
      await tester.pump();
      await tester.pump();
      expect(find.byType(ExploreCard), findsNWidgets(4));
      expect(find.text('KLCC · Hotels'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('empty chip; no overflow at 320 wide with 1.5x text',
        (tester) async {
      final repo = await pumpPage(tester,
          size: const Size(320, 640), textScale: 1.5);
      await tester.ensureVisible(find.text('Shop Like Locals'));
      await tester.tap(find.text('Shop Like Locals'));
      await tester.pump();
      expect(find.text('All'), findsNothing, reason: 'single list: no chips');
      await repo.answer('appShop', [], settle: false);
      await tester.pump();
      await tester.pump();
      expect(find.text('Nothing here yet. Pull down to refresh.'), findsOneWidget);

      await tester.ensureVisible(find.text('Spa Time'));
      await tester.tap(find.text('Spa Time'));
      await tester.pump();
      await repo.answer('appSpa', [
        _place('A very long spa name that will not fit on one line',
            location: 'Bukit Bintang, 55100 Kuala Lumpur'),
        _place('Spa 2'),
      ], settle: false);
      await tester.pump();
      await tester.pump();
      expect(find.byType(ExploreCard), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    });
  });
}
