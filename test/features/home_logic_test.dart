import 'package:flutter_test/flutter_test.dart';
import 'package:kltheguide/data/models/ebook_item.dart';
import 'package:kltheguide/data/models/kl_event.dart';
import 'package:kltheguide/data/repositories/event_repository.dart';
import 'package:kltheguide/features/explore/explore_catalog.dart';
import 'package:kltheguide/features/explore/explore_category.dart';
import 'package:kltheguide/features/home/home_greeting.dart';
import 'package:kltheguide/features/home/home_view_model.dart';
import 'package:kltheguide/features/shell/shell_tab.dart';
import 'package:kltheguide/features/shell/shell_view_model.dart';

Map<String, dynamic> _row(String title, int d, int m, int y) => {
      'event_title': title,
      'event_content': 'c',
      'event_location': 'KLCC',
      'event_image': 'https://x/img/',
      'event_day': '$d',
      'event_month': '$m',
      'event_year': '$y',
    };

void main() {
  group('KlEvent', () {
    test('parses, drops invalid dates and empty titles, sorts', () {
      final events = KlEvent.parseList([
        _row('B', 12, 12, 2026),
        _row('A', 10, 12, 2026),
        _row('Bad', 31, 2, 2026),
        _row('', 11, 12, 2026),
        {'event_title': 'No date'},
      ]);
      expect(events.map((e) => e.title), ['A', 'B']);
      expect(events.first.image, isEmpty); // folder-only URL
    });

    test('thisWeek is today to 6 days ahead', () {
      final events = KlEvent.parseList([
        _row('yesterday', 9, 12, 2026),
        _row('today', 10, 12, 2026),
        _row('day 6', 16, 12, 2026),
        _row('day 7', 17, 12, 2026),
      ]);
      final week =
          EventRepository.thisWeek(events, DateTime(2026, 12, 10, 22, 30));
      expect(week.map((e) => e.title), ['today', 'day 6']);
    });

    test('rejects a non-list response', () {
      expect(() => KlEvent.parseList({'a': 1}), throwsFormatException);
    });
  });

  test('EbookItem marks print-only books unreadable', () {
    final items = EbookItem.parseList([
      {'title': 'KL 2026', 'content': 'https://x/a.pdf', 'image': 'i'},
      {'title': 'Print', 'content': '', 'image': 'i'},
    ]);
    expect(items.map((e) => e.canRead), [true, false]);
  });

  test('DayPeriod boundaries', () {
    DayPeriod at(int h) => DayPeriod.of(DateTime(2026, 1, 1, h));
    expect(at(4), DayPeriod.night);
    expect(at(5), DayPeriod.morning);
    expect(at(11), DayPeriod.morning);
    expect(at(12), DayPeriod.afternoon);
    expect(at(17), DayPeriod.evening);
    expect(at(21), DayPeriod.night);
  });

  group('InsiderPick', () {
    test('known keys map to categories', () {
      expect(const InsiderPick(contentKey: 'spa', image: '').category,
          ExploreCategory.spa);
      expect(const InsiderPick(contentKey: 'food', image: '').category, isNull);
    });

    test('titleKey reads unknown keys', () {
      expect(const InsiderPick(contentKey: 'place_to_stay', image: '').titleKey,
          'Place To Stay');
      expect(const InsiderPick(contentKey: 'hiddenGems', image: '').titleKey,
          'Hidden Gems');
    });
  });

  test('ShellViewModel.openExplore switches tab and records the target', () {
    final vm = ShellViewModel();
    expect(vm.exploreRequest, 0);
    vm.openExplore(ExploreCategory.spa);
    expect(vm.currentTab, ShellTab.explore);
    expect(vm.exploreTarget, const ExploreTarget(ExploreTab.spa));
    expect(vm.exploreRequest, 1);

    var notified = 0;
    vm.addListener(() => notified++);
    vm.openExplore(ExploreCategory.stay, chipId: 'bh');
    expect(vm.exploreTarget, const ExploreTarget(ExploreTab.stay, chipId: 'bh'));
    expect(vm.exploreRequest, 2);
    expect(notified, 1, reason: 'already on Explore: notifies anyway');
  });
}
