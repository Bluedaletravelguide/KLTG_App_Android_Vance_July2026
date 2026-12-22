import 'package:flutter/foundation.dart';
import 'package:kltheguide/data/services/analytics_service.dart';
import 'package:kltheguide/features/explore/explore_catalog.dart';
import 'package:kltheguide/features/explore/explore_category.dart';
import 'package:kltheguide/features/shell/shell_tab.dart';

/// What the Android back button should do in the shell.
enum ShellBackAction {
  /// Pop the current tab's own navigator.
  popTab,

  /// At a tab's root, but not on Home: go to Home.
  goHome,

  /// At Home's root: leave the app.
  exitApp,
}

/// The app shell's state: which bottom-nav tab is showing, and which tabs
/// have been opened (a tab is only built the first time it's shown, then
/// kept alive).
///
/// Anything can switch tabs with
/// `context.read<ShellViewModel>().switchTo(ShellTab.maps)`.
class ShellViewModel extends ChangeNotifier {
  ShellViewModel({AnalyticsService? analytics}) : _analytics = analytics;

  final AnalyticsService? _analytics;

  ShellTab _currentTab = ShellTab.home;
  final Set<ShellTab> _openedTabs = {ShellTab.home};

  ShellTab get currentTab => _currentTab;
  int get currentIndex => _currentTab.index;

  /// Whether [tab] has been shown at least once (and so is built).
  bool isOpened(ShellTab tab) => _openedTabs.contains(tab);

  /// Shows [tab]. Does nothing if it's already showing: re-tapping the
  /// active tab is the shell page's job (it pops the tab to its root).
  ///
  /// Logs a screen view for [screenName] (the page on top of the tab's
  /// stack; the tab's root by default), but only when coming back to an
  /// already opened tab: on the first visit the tab's navigator observer
  /// logs its root page itself.
  void switchTo(ShellTab tab, {String? screenName}) {
    if (tab == _currentTab) return;
    final firstVisit = _openedTabs.add(tab);
    _currentTab = tab;
    notifyListeners();
    if (!firstVisit) _analytics?.logScreenView(screenName ?? tab.routeName);
  }

  ExploreTarget? _exploreTarget;
  int _exploreRequest = 0;

  /// Where the last [openExplore] asked Explore to go; null before any.
  ExploreTarget? get exploreTarget => _exploreTarget;

  /// Counts [openExplore] calls, so the shell and the Explore page each act
  /// once per request (pop the tab to its root; show the tab and chip).
  int get exploreRequest => _exploreRequest;

  /// Opens the Explore tab on [category]'s tab (e.g. from Home's "Browse
  /// by category"), on the chip [chipId] if given.
  void openExplore(ExploreCategory category, {String? chipId}) =>
      openExploreAt(ExploreTarget(category.tab, chipId: chipId));

  /// Opens the Explore tab on [target]'s tab and chip.
  void openExploreAt(ExploreTarget target) {
    _exploreTarget = target;
    _exploreRequest++;
    if (_currentTab == ShellTab.explore) {
      notifyListeners();
    } else {
      switchTo(ShellTab.explore, screenName: target.tab.routeName);
    }
  }

  /// The back button's effect, given whether the current tab's navigator
  /// has a page above its root.
  ShellBackAction backAction({required bool tabCanPop}) {
    if (tabCanPop) return ShellBackAction.popTab;
    if (_currentTab != ShellTab.home) return ShellBackAction.goHome;
    return ShellBackAction.exitApp;
  }
}
