import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:kltheguide/app_routes.dart';
import 'package:kltheguide/data/services/analytics_service.dart';
import 'package:kltheguide/features/shell/shell_tab.dart';
import 'package:kltheguide/services/ad_coordinator.dart';
import 'package:kltheguide/widgets/purchase_book_popup.dart';
import 'package:provider/provider.dart';

/// The page stack of one tab, as seen by the shell: whether it's at its
/// root (no page above it) and the name of its top page.
class TabStackState {
  const TabStackState({required this.atRoot, required this.topRouteName});

  final bool atRoot;
  final String? topRouteName;
}

/// Records one tab navigator's page stack for the shell. Updates after the
/// frame, since navigators report changes while they build.
class TabStackTracker extends NavigatorObserver {
  TabStackTracker(ShellTab tab)
      : state = ValueNotifier(
          TabStackState(atRoot: true, topRouteName: tab.routeName),
        );

  final ValueNotifier<TabStackState> state;
  final List<Route<dynamic>> _pages = [];

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PageRoute) _pages.add(route);
    _publish();
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _pages.remove(route);
    _publish();
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _pages.remove(route);
    _publish();
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    final i = oldRoute == null ? -1 : _pages.indexOf(oldRoute);
    if (i >= 0 && newRoute is PageRoute) {
      _pages[i] = newRoute;
    } else {
      _pages.remove(oldRoute);
      if (newRoute is PageRoute) _pages.add(newRoute);
    }
    _publish();
  }

  void _publish() {
    final next = TabStackState(
      atRoot: _pages.length <= 1,
      topRouteName: _pages.isEmpty ? null : _pages.last.settings.name,
    );
    SchedulerBinding.instance.addPostFrameCallback((_) => state.value = next);
    SchedulerBinding.instance.ensureVisualUpdate();
  }

  void dispose() => state.dispose();
}

/// One tab's own [Navigator]: pages opened inside the tab stay under the
/// bottom bar, and the tab keeps its stack while another tab is showing.
///
/// Root navigator observers can't see nested routes, so each tab gets its
/// own analytics observer (screen views), ad route observer (no app open
/// ad over dialogs / the purchase flow), physical-copy popup observer and
/// the shell's [tracker].
class TabNavigator extends StatefulWidget {
  const TabNavigator({
    super.key,
    required this.tab,
    required this.navigatorKey,
    required this.tracker,
    required this.rootBuilder,
  });

  final ShellTab tab;
  final GlobalKey<NavigatorState> navigatorKey;
  final TabStackTracker tracker;
  final WidgetBuilder rootBuilder;

  @override
  State<TabNavigator> createState() => _TabNavigatorState();
}

class _TabNavigatorState extends State<TabNavigator> {
  late final AdRouteObserver _adObserver =
      AdCoordinator.instance.createNestedRouteObserver();
  late final List<NavigatorObserver> _observers = [
    widget.tracker,
    _adObserver,
    PurchaseBookPopupObserver(
      frequency: PurchasePopupFrequency.oncePerPageVisit,
    ),
    context.read<AnalyticsService>().createObserver(),
  ];
  final HeroController _heroController =
      MaterialApp.createMaterialHeroController();

  @override
  void dispose() {
    AdCoordinator.instance.releaseNestedRouteObserver(_adObserver);
    _heroController.dispose();
    super.dispose();
  }

  Route<dynamic>? _onGenerateRoute(RouteSettings settings) {
    if (settings.name == Navigator.defaultRouteName) {
      return MaterialPageRoute(
        settings: RouteSettings(name: widget.tab.routeName),
        builder: widget.rootBuilder,
      );
    }
    // The app's named routes (appRoutes) open inside the tab too.
    final builder = appRoutes[settings.name];
    if (builder == null) return null;
    return MaterialPageRoute(settings: settings, builder: builder);
  }

  @override
  Widget build(BuildContext context) {
    return HeroControllerScope(
      controller: _heroController,
      child: Navigator(
        key: widget.navigatorKey,
        observers: _observers,
        onGenerateRoute: _onGenerateRoute,
      ),
    );
  }
}
