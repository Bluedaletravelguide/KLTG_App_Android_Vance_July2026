import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:kltheguide/services/api_service.dart';
import 'package:kltheguide/services/consent_manager.dart';

/// Shared ad state for every ad format (interstitial, app open, banner):
/// consent → SDK init → remote switch, the last full-screen ad time, and
/// what's on screen (dialogs, onboarding, purchase flow).
///
/// The interstitial and app open managers both go through here so they
/// never overlap or show back to back.
class AdCoordinator {
  AdCoordinator._();
  static final AdCoordinator instance = AdCoordinator._();

  /// Minimum gap between any two full-screen ads (interstitial or app open).
  static const Duration minGapBetweenFullScreenAds = Duration(minutes: 2);

  /// No interstitial within this time of app launch.
  static const Duration launchGracePeriod = Duration(seconds: 60);

  /// True once consent allows ads, the SDK is initialized and the
  /// `admobrandomswitch` remote switch is "1". Banners and the full-screen
  /// managers listen to this to start (or stop) loading.
  final ValueNotifier<bool> adsEnabled = ValueNotifier(false);

  /// True while an interstitial or app open ad covers the app. Screens with
  /// timers (e.g. the Home banner carousel) pause while it's true.
  final ValueNotifier<bool> isShowingFullScreenAd = ValueNotifier(false);

  /// Registered in `MaterialApp.navigatorObservers`.
  final AdRouteObserver routeObserver = AdRouteObserver();

  final List<AdRouteObserver> _nestedObservers = [];

  /// An extra observer for a nested [Navigator] (each bottom-nav tab has
  /// one), so dialogs and the purchase flow opened inside a tab also count
  /// in [isSensitiveScreen]. Call [releaseNestedRouteObserver] when the
  /// navigator is disposed.
  AdRouteObserver createNestedRouteObserver() {
    final observer = AdRouteObserver();
    _nestedObservers.add(observer);
    return observer;
  }

  void releaseNestedRouteObserver(AdRouteObserver observer) =>
      _nestedObservers.remove(observer);

  final Completer<void> _consentGathered = Completer<void>();

  /// Completes once the launch UMP flow (form included, if shown) is over,
  /// without waiting for the ads SDK or the remote switch. Analytics reads
  /// the consent choice at this point.
  Future<void> get consentGathered => _consentGathered.future;

  DateTime _launchTime = DateTime.now();
  DateTime? _lastFullScreenAdAt;
  bool _initStarted = false;
  bool _sdkReady = false;
  bool _canRequestAds = false;
  bool _remoteEnabled = false;
  bool _inOnboarding = false;
  bool _suppressNextAppOpen = false;

  DateTime get launchTime => _launchTime;

  /// Call first thing in `main()` so the launch grace period starts then.
  void markAppLaunch() => _launchTime = DateTime.now();

  /// Consent check, then `MobileAds.instance.initialize()`, then the remote
  /// switch. Nothing loads an ad before this has enabled [adsEnabled].
  /// Call once after `runApp` (the consent form needs the app's UI).
  Future<void> initialize() async {
    if (_initStarted) return;
    _initStarted = true;

    await ConsentManager.gatherConsent();
    if (!_consentGathered.isCompleted) _consentGathered.complete();
    _canRequestAds = await ConsentManager.canRequestAds();
    if (_canRequestAds) await _initSdk();

    try {
      final settings = await fetchAdsSettings();
      _remoteEnabled = settings['admobrandomswitch']?.toString().trim() == '1';
    } catch (_) {
      _remoteEnabled = false; // default off
    }
    _refresh();
  }

  /// Re-reads consent after the user changes it in Settings → Privacy
  /// settings.
  Future<void> onConsentChanged() async {
    _canRequestAds = await ConsentManager.canRequestAds();
    if (_canRequestAds && !_sdkReady) await _initSdk();
    _refresh();
  }

  Future<void> _initSdk() async {
    try {
      await MobileAds.instance.initialize();
      _sdkReady = true;
    } catch (_) {
      _sdkReady = false;
    }
  }

  void _refresh() =>
      adsEnabled.value = _sdkReady && _canRequestAds && _remoteEnabled;

  // ------------------------------------------------------ Full-screen ads

  /// Recorded by both managers the moment a full-screen ad appears.
  void onFullScreenAdShown() {
    _lastFullScreenAdAt = DateTime.now();
    isShowingFullScreenAd.value = true;
  }

  void onFullScreenAdClosed() => isShowingFullScreenAd.value = false;

  /// True if another full-screen ad may appear now as far as the shared
  /// rules go: none on screen and none in the last 2 minutes.
  bool get fullScreenGapOk {
    if (isShowingFullScreenAd.value) return false;
    final last = _lastFullScreenAdAt;
    return last == null ||
        DateTime.now().difference(last) >= minGapBetweenFullScreenAds;
  }

  // ------------------------------------------------------- Screen state

  /// Set by the onboarding page while it's on screen.
  set inOnboarding(bool value) => _inOnboarding = value;

  /// True when an app open ad must not cover what's on screen: onboarding,
  /// any dialog / bottom sheet (incl. the update dialog), or the purchase
  /// flow (shop → basket → checkout).
  bool get isSensitiveScreen =>
      _inOnboarding ||
      [routeObserver, ..._nestedObservers]
          .any((o) => o.hasPopupOpen || o.inPurchaseFlow);

  /// A banner was tapped: the user leaves for the advertiser and comes
  /// back; don't greet them with an app open ad for that return.
  void markAdClicked() => _suppressNextAppOpen = true;

  /// Reads and clears the flag set by [markAdClicked].
  bool takeAppOpenSuppression() {
    final value = _suppressNextAppOpen;
    _suppressNextAppOpen = false;
    return value;
  }
}

/// Tracks the navigator stack for [AdCoordinator]: open dialogs / sheets
/// and whether the purchase flow is on screen.
class AdRouteObserver extends NavigatorObserver {
  /// Route name of the purchase flow's first page (BookShop); everything
  /// pushed above it (basket, checkout) is part of the flow.
  static const String purchaseRoute = '/merchandise';

  final List<Route<dynamic>> _stack = [];

  bool get hasPopupOpen => _stack.any((r) => r is PopupRoute);

  bool get inPurchaseFlow =>
      _stack.any((r) => r.settings.name == purchaseRoute);

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _stack.add(route);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _stack.remove(route);

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _stack.remove(route);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    final i = oldRoute == null ? -1 : _stack.indexOf(oldRoute);
    if (i >= 0 && newRoute != null) {
      _stack[i] = newRoute;
    } else {
      if (oldRoute != null) _stack.remove(oldRoute);
      if (newRoute != null) _stack.add(newRoute);
    }
  }
}
