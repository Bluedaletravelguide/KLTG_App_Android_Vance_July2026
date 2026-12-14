import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/models/ebook_item.dart';
import 'package:kltheguide/data/models/kl_event.dart';
import 'package:kltheguide/data/models/weather.dart';
import 'package:kltheguide/data/repositories/content_repository.dart';
import 'package:kltheguide/data/repositories/ebook_repository.dart';
import 'package:kltheguide/data/repositories/event_repository.dart';
import 'package:kltheguide/data/repositories/home_repository.dart';
import 'package:kltheguide/data/services/analytics_service.dart';
import 'package:kltheguide/features/explore/explore_category.dart';
import 'package:kltheguide/features/home/home_greeting.dart';
import 'package:kltheguide/models/home_banner.dart';

/// Loading state of one Home section.
enum SectionStatus {
  loading,

  /// Has data (possibly cached).
  ready,

  /// Nothing to show: the request failed and nothing was cached.
  failed,
}

/// One "Insider picks" card. The API only sends `contentkey` and `image`,
/// so the title comes from the key (see [titleKey]) and there is no
/// description.
class InsiderPick {
  const InsiderPick({required this.contentKey, required this.image});

  final String contentKey;
  final String image;

  /// The Explore category the key stands for; null for unknown keys (shown
  /// with a title derived from the key, not tappable).
  ExploreCategory? get category => switch (contentKey) {
        'explorekl' => ExploreCategory.exploreKl,
        'beyondkl' => ExploreCategory.beyondKl,
        'shop' => ExploreCategory.shop,
        'spa' => ExploreCategory.spa,
        'stay' => ExploreCategory.stay,
        'medical' => ExploreCategory.medical,
        _ => null,
      };

  /// A readable title for keys with no category: `place_to_stay` and
  /// `placeToStay` become "Place To Stay".
  String get titleKey => contentKey
      .replaceAllMapped(RegExp(r'([a-z])([A-Z])'), (m) => '${m[1]} ${m[2]}')
      .split(RegExp(r'[_\-\s]+'))
      .where((w) => w.isNotEmpty)
      .map((w) => w[0].toUpperCase() + w.substring(1))
      .join(' ');
}

/// Home's state. Each section loads on its own, cache-first, so one slow or
/// failed request never blocks the rest.
class HomeViewModel extends ChangeNotifier {
  HomeViewModel({
    required HomeRepository home,
    required EventRepository events,
    required EbookRepository ebooks,
    required ContentRepository content,
    AnalyticsService? analytics,
    DateTime Function()? clock,
  })  : _home = home,
        _events = events,
        _ebooks = ebooks,
        _content = content,
        _analytics = analytics,
        _clock = clock ?? DateTime.now;

  final HomeRepository _home;
  final EventRepository _events;
  final EbookRepository _ebooks;
  final ContentRepository _content;
  final AnalyticsService? _analytics;
  final DateTime Function() _clock;

  final List<StreamSubscription<Object?>> _subs = [];
  bool _disposed = false;

  // ------------------------------------------------------------- State

  DayPeriod get dayPeriod => DayPeriod.of(_clock());

  List<HomeBanner> banners = const [];
  WeatherInfo? weather;

  SectionStatus eventsStatus = SectionStatus.loading;
  List<KlEvent> _allEvents = const [];

  /// Events from today to 6 days ahead.
  List<KlEvent> get eventsThisWeek =>
      EventRepository.thisWeek(_allEvents, _clock());

  SectionStatus ebookStatus = SectionStatus.loading;
  EbookItem? latestEbook;

  /// Highlight card images by key (`glance`, `getaround`, `traveltips`).
  Map<String, String> highlightImages = const {};

  SectionStatus picksStatus = SectionStatus.loading;
  List<InsiderPick> insiderPicks = const [];

  // ------------------------------------------------------------ Loading

  /// Starts (or restarts, for pull-to-refresh) every section. Completes
  /// when each section has had its first value or error.
  Future<void> load() {
    for (final sub in _subs) {
      sub.cancel();
    }
    _subs.clear();

    final firsts = <Future<void>>[];
    void watch<T>(Stream<Result<T>> stream, void Function(Result<T>) onData) {
      final first = Completer<void>();
      firsts.add(first.future);
      _subs.add(stream.listen(
        (result) {
          onData(result);
          if (!first.isCompleted) first.complete();
          _notify();
        },
        onDone: () {
          if (!first.isCompleted) first.complete();
        },
      ));
    }

    watch(_home.watchBanners(), (r) {
      if (r case Ok(:final value)) banners = value;
    });
    watch(_home.watchCurrentWeather(), (r) {
      if (r case Ok(:final value)) weather = value;
    });
    watch(_events.watchEvents(), (r) {
      switch (r) {
        case Ok(:final value):
          _allEvents = value;
          eventsStatus = SectionStatus.ready;
        case Error():
          if (eventsStatus != SectionStatus.ready) {
            eventsStatus = SectionStatus.failed;
          }
      }
    });
    watch(_ebooks.watchLatestKlTheGuide(), (r) {
      switch (r) {
        case Ok(:final value):
          latestEbook = value;
          ebookStatus = SectionStatus.ready;
        case Error():
          if (ebookStatus != SectionStatus.ready) {
            ebookStatus = SectionStatus.failed;
          }
      }
    });
    // Highlights and recommendations fall back to built-in images, so
    // they never end in an error.
    watch(_home.watchHighlights(), (r) {
      if (r case Ok(:final value)) highlightImages = value;
    });
    watch(_home.watchRecommendations(), (r) {
      switch (r) {
        case Ok(:final value):
          insiderPicks = [
            for (final e in value.entries)
              InsiderPick(contentKey: e.key, image: e.value),
          ];
          picksStatus = SectionStatus.ready;
        case Error():
          if (picksStatus != SectionStatus.ready) {
            picksStatus = SectionStatus.failed;
          }
      }
    });

    return Future.wait(firsts);
  }

  // ------------------------------------------------------------ Banners

  /// Banners already counted this app session (the carousel can be rebuilt).
  static final Set<String> _impressionsSent = {};

  /// Counts a banner impression once per session: server statistic plus
  /// analytics.
  void bannerShown(HomeBanner banner) {
    if (!_impressionsSent.add('${banner.name}|${banner.filename}')) return;
    _content.recordBannerStat(banner, clicked: false);
    _analytics?.logBannerImpression(banner.name);
  }

  /// Counts a banner tap: server statistic plus analytics.
  void bannerTapped(HomeBanner banner) {
    _content.recordBannerStat(banner, clicked: true);
    _analytics?.logBannerClick(banner.name);
  }

  @visibleForTesting
  static void resetImpressionsForTesting() => _impressionsSent.clear();

  // -------------------------------------------------------------- Other

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    for (final sub in _subs) {
      sub.cancel();
    }
    super.dispose();
  }
}
