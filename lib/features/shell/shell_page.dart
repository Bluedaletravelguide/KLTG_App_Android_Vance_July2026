import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kltheguide/constants/app_config.dart';
import 'package:kltheguide/data/services/analytics_service.dart';
import 'package:kltheguide/ebook_page.dart';
import 'package:kltheguide/explorekl.dart';
import 'package:kltheguide/features/home/home_page.dart';
import 'package:kltheguide/features/passport/passport_page.dart';
import 'package:kltheguide/features/shell/launch_checks.dart';
import 'package:kltheguide/features/shell/shell_tab.dart';
import 'package:kltheguide/features/shell/shell_view_model.dart';
import 'package:kltheguide/features/shell/widgets/shell_bottom_bar.dart';
import 'package:kltheguide/features/shell/widgets/shell_top_bar.dart';
import 'package:kltheguide/features/shell/widgets/tab_navigator.dart';
import 'package:kltheguide/features/shell/widgets/travel_buddy_fab.dart';
import 'package:kltheguide/features/shell/widgets/travel_buddy_sheet.dart';
import 'package:kltheguide/maps_page.dart';
import 'package:kltheguide/services/interstitial_ad_manager.dart';
import 'package:kltheguide/widgets/ad_overlap.dart';
import 'package:kltheguide/widgets/purchase_book_popup.dart';
import 'package:provider/provider.dart';

/// The app's main screen after onboarding: five tabs (Home, Explore, Maps,
/// E-Book, Passport) under one bottom bar.
///
/// * Each tab has its own [Navigator] (see [TabNavigator]): pages opened in
///   a tab keep the bottom bar, and each tab keeps its stack and state.
///   Tabs are built the first time they're shown, then kept in an
///   [IndexedStack] so switching never reloads them.
/// * Tapping the active tab again pops it to its root (on Home's root, it
///   scrolls Home to the top).
/// * Back: pops the current tab; at a tab's root goes to Home; on Home's
///   root leaves the app.
/// * The Travel Buddy button floats over every tab root, except Maps where
///   it would cover the zoom controls.
///
/// Tab state lives in [ShellViewModel], provided here so any page can
/// switch tabs with `context.read<ShellViewModel>().switchTo(...)`.
class ShellPage extends StatelessWidget {
  const ShellPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) =>
          ShellViewModel(analytics: context.read<AnalyticsService>()),
      child: const _ShellView(),
    );
  }
}

class _ShellView extends StatefulWidget {
  const _ShellView();

  @override
  State<_ShellView> createState() => _ShellViewState();
}

class _ShellViewState extends State<_ShellView> {
  final Map<ShellTab, GlobalKey<NavigatorState>> _navigatorKeys = {
    for (final tab in ShellTab.values) tab: GlobalKey<NavigatorState>(),
  };
  final Map<ShellTab, TabStackTracker> _trackers = {
    for (final tab in ShellTab.values) tab: TabStackTracker(tab),
  };

  /// Home's scroll position, so re-tapping Home (or its logo) scrolls it up.
  final ScrollController _homeScroll = ScrollController();

  /// Bumped on every tab switch, so a pending physical-copy popup for a tab
  /// the user has already left is dropped.
  int _tabVisit = 0;

  ShellViewModel get _vm => context.read<ShellViewModel>();

  /// Kept to remove the listener in [dispose] (context is gone by then).
  late final ShellViewModel _shellVm;

  @override
  void initState() {
    super.initState();
    _shellVm = _vm..addListener(_openPendingExploreCategory);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) LaunchChecks.run(context, stillVisible: () => mounted);
    });
  }

  @override
  void dispose() {
    _shellVm.removeListener(_openPendingExploreCategory);
    _homeScroll.dispose();
    for (final tracker in _trackers.values) {
      tracker.dispose();
    }
    super.dispose();
  }

  NavigatorState? _navigatorOf(ShellTab tab) =>
      _navigatorKeys[tab]!.currentState;

  // ---------------------------------------------------------------- Tabs

  void _onTabSelected(ShellTab tab) {
    if (tab == _vm.currentTab) {
      _onTabReselected(tab);
      return;
    }
    // Natural break: an interstitial first if one is due (skipped instantly
    // if not), then switch, as the old main screen did.
    InterstitialAdManager.instance.showThen(context, () {
      if (!mounted) return;
      _vm.switchTo(tab, screenName: _trackers[tab]!.state.value.topRouteName);
      AdOverlapRegistry.instance.markDirty();
      _maybeShowBookPopup(tab);
    });
  }

  void _onTabReselected(ShellTab tab) {
    final navigator = _navigatorOf(tab);
    if (navigator != null && navigator.canPop()) {
      navigator.popUntil((route) => route.isFirst);
    } else if (tab == ShellTab.home) {
      _scrollHomeToTop();
    }
  }

  /// Shows the category asked for by [ShellViewModel.openExplore] in the
  /// Explore tab: its page on top of Explore's root, or the root itself for
  /// Explore KL. Waits a frame, as the Explore navigator is built on the
  /// tab's first visit.
  void _openPendingExploreCategory() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final navigator = _navigatorOf(ShellTab.explore);
      if (navigator == null) return;
      final category = _vm.takePendingExploreCategory();
      if (category == null) return;
      navigator.popUntil((route) => route.isFirst);
      final route = category.pageRoute;
      if (route != null) navigator.pushNamed(route);
      AdOverlapRegistry.instance.markDirty();
    });
  }

  void _maybeShowBookPopup(ShellTab tab) {
    if (!AppConfig.enableBookPopup) return;
    final visit = ++_tabVisit;
    PurchaseBookDialog.showForVisit(
      context,
      stillVisible: () =>
          mounted && visit == _tabVisit && _vm.currentTab == tab,
    );
  }

  void _scrollHomeToTop() {
    if (!_homeScroll.hasClients) return;
    _homeScroll.animateTo(
      0,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
    );
  }

  // ---------------------------------------------------------------- Back

  Future<void> _onBack() async {
    final navigator = _navigatorOf(_vm.currentTab);
    switch (_vm.backAction(tabCanPop: navigator?.canPop() ?? false)) {
      case ShellBackAction.popTab:
        await navigator!.maybePop();
      case ShellBackAction.goHome:
        _vm.switchTo(
          ShellTab.home,
          screenName: _trackers[ShellTab.home]!.state.value.topRouteName,
        );
        AdOverlapRegistry.instance.markDirty();
      case ShellBackAction.exitApp:
        await SystemNavigator.pop();
    }
  }

  // ----------------------------------------------------------- Tab roots

  Widget _buildRoot(BuildContext context, ShellTab tab) {
    switch (tab) {
      case ShellTab.home:
        // The new Home has its own header (bell + avatar): no top bar.
        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: HomePage(scrollController: _homeScroll),
          ),
        );
      case ShellTab.explore:
        return const ExploreKL(); // has its own AppBar (design: no avatar)
      case ShellTab.maps:
        return Scaffold(
          appBar: ShellTopBar.sized(context),
          body: const MapsPage(),
        );
      case ShellTab.ebook:
        return Scaffold(
          appBar: ShellTopBar.sized(context),
          body: Ebook(),
        );
      case ShellTab.passport:
        return Scaffold(
          appBar: ShellTopBar.sized(context),
          body: const PassportPage(),
        );
    }
  }

  void _openTravelBuddy() => TravelBuddySheet.show(context);

  // --------------------------------------------------------------- Build

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ShellViewModel>();
    final current = vm.currentTab;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack();
      },
      child: Scaffold(
        body: IndexedStack(
          index: vm.currentIndex,
          children: [
            for (final tab in ShellTab.values)
              // Hidden tabs keep their state but don't animate.
              TickerMode(
                enabled: tab == current,
                child: vm.isOpened(tab)
                    ? TabNavigator(
                        tab: tab,
                        navigatorKey: _navigatorKeys[tab]!,
                        tracker: _trackers[tab]!,
                        rootBuilder: (context) => _buildRoot(context, tab),
                      )
                    : const SizedBox.shrink(),
              ),
          ],
        ),
        bottomNavigationBar: ShellBottomBar(
          currentTab: current,
          onSelected: _onTabSelected,
        ),
        floatingActionButton: _buildTravelBuddyButton(current),
      ),
    );
  }

  /// Shown on the current tab's root page only (detail pages have their own
  /// bottom buttons and FABs), never on Maps (zoom controls are bottom
  /// right), and not while the keyboard is up. Hidden while it would cover
  /// an ad banner on the current tab's page.
  Widget _buildTravelBuddyButton(ShellTab current) {
    return ValueListenableBuilder<TabStackState>(
      valueListenable: _trackers[current]!.state,
      builder: (context, stack, _) {
        final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
        final visible =
            current != ShellTab.maps && stack.atRoot && !keyboardOpen;
        if (!visible) return const SizedBox.shrink();
        return AdAvoidingFloating(
          bannerFilter: (route) =>
              route != null &&
              route.isCurrent &&
              route.navigator == _navigatorOf(current),
          child: TravelBuddyFab(onPressed: _openTravelBuddy),
        );
      },
    );
  }
}
