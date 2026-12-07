import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:kltheguide/services/ad_config.dart';
import 'package:kltheguide/services/ad_coordinator.dart';

/// Full-screen AdMob interstitial, shown only at natural breaks (bottom-tab
/// switches and opening a page from a list) via [showThen] / [pushWithAd].
///
/// Keeps at most one preloaded ad. It is shown only when it's already fully
/// loaded and every rule below passes; otherwise navigation continues
/// immediately — the user never waits for an ad.
///
/// Rules (all must hold):
/// - [AdCoordinator.adsEnabled]: consent, SDK ready, remote switch
///   `admobrandomswitch` == "1"
/// - at least [minNavigationsBetweenAds] navigations since the last
///   interstitial (this one included), so two ads never come back to back
/// - no full-screen ad (interstitial or app open) on screen or in the last
///   2 minutes ([AdCoordinator.fullScreenGapOk])
/// - at most [maxAdsPerSession] interstitials per app session
/// - not within 60s of app launch ([AdCoordinator.launchGracePeriod])
/// - app in the foreground, the calling page is the top route (no dialog,
///   e.g. the update dialog, and no other page above it), and no text field
///   is focused (user not typing)
///
/// Where it is never triggered (by design, no call sites there): app launch,
/// back / exit, onboarding, the purchase flow, Travel Buddy chat.
class InterstitialAdManager {
  InterstitialAdManager._();
  static final InterstitialAdManager instance = InterstitialAdManager._();

  static const int minNavigationsBetweenAds = 2;
  static const int maxAdsPerSession = 8;

  /// Google: a loaded interstitial expires after an hour.
  static const Duration _adMaxAge = Duration(minutes: 55);

  /// If `show()` produces no callback within this time, continue anyway so
  /// navigation can never get stuck.
  static const Duration _showWatchdog = Duration(seconds: 3);

  static const List<Duration> _retryDelays = [
    Duration(seconds: 30),
    Duration(minutes: 2),
    Duration(minutes: 5),
  ];

  AdCoordinator get _coordinator => AdCoordinator.instance;

  bool _started = false;
  InterstitialAd? _ad;
  DateTime? _adLoadedAt;
  bool _loading = false;
  int _loadFailures = 0;
  Timer? _retryTimer;

  int _navigationsSinceLastAd = 0;
  int _adsShownThisSession = 0;

  /// Navigation waiting for the on-screen ad to close. Non-null = an ad is
  /// being shown; further triggers are ignored until it's done.
  VoidCallback? _pendingContinue;
  Timer? _watchdog;

  /// Starts preloading whenever [AdCoordinator.adsEnabled] turns on, and
  /// drops the preloaded ad if it turns off (e.g. consent withdrawn).
  void start() {
    if (_started) return;
    _started = true;
    _coordinator.adsEnabled.addListener(_onAdsEnabledChanged);
    _onAdsEnabledChanged();
  }

  void _onAdsEnabledChanged() {
    if (_coordinator.adsEnabled.value) {
      _load();
    } else {
      _retryTimer?.cancel();
      _discardAd();
    }
  }

  void _load() {
    if (!_coordinator.adsEnabled.value || _ad != null || _loading) return;
    if (_adsShownThisSession >= maxAdsPerSession) return; // no use for it
    _loading = true;
    InterstitialAd.load(
      adUnitId: AdConfig.interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _loading = false;
          _loadFailures = 0;
          if (!_coordinator.adsEnabled.value) {
            ad.dispose();
            return;
          }
          _ad = ad;
          _adLoadedAt = DateTime.now();
        },
        onAdFailedToLoad: (_) {
          _loading = false;
          _scheduleRetry();
        },
      ),
    );
  }

  void _scheduleRetry() {
    if (_loadFailures >= _retryDelays.length) return; // give up this session
    final delay = _retryDelays[_loadFailures++];
    _retryTimer?.cancel();
    _retryTimer = Timer(delay, _load);
  }

  void _discardAd() {
    _ad?.dispose();
    _ad = null;
    _adLoadedAt = null;
  }

  /// A navigation at a natural break: shows the preloaded interstitial if
  /// all rules pass, then runs [proceed] once it's closed. Otherwise runs
  /// [proceed] right away. [proceed] runs at most once.
  void showThen(BuildContext context, VoidCallback proceed) {
    // An ad is already up for an earlier tap; drop this duplicate.
    if (_pendingContinue != null) return;

    _navigationsSinceLastAd++;
    if (!_canShowNow(context)) {
      proceed();
      return;
    }

    final ad = _ad!;
    _ad = null;
    _adLoadedAt = null;
    _pendingContinue = proceed;

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (_) {
        _watchdog?.cancel();
        _coordinator.onFullScreenAdShown();
        _adsShownThisSession++;
        _navigationsSinceLastAd = 0;
      },
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _finish();
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        _finish();
      },
    );
    // Pause timers right away, before the native ad covers the app.
    _coordinator.isShowingFullScreenAd.value = true;
    _watchdog?.cancel();
    _watchdog = Timer(_showWatchdog, _finish);
    ad.show();
  }

  /// Ad closed (or never showed): resume timers, continue the navigation,
  /// and preload the next ad.
  void _finish() {
    _watchdog?.cancel();
    _watchdog = null;
    _coordinator.onFullScreenAdClosed();
    final proceed = _pendingContinue;
    _pendingContinue = null;
    proceed?.call();
    _load();
  }

  bool _canShowNow(BuildContext context) {
    final ad = _ad;
    if (ad == null || !_coordinator.adsEnabled.value) return false;

    final now = DateTime.now();
    final loadedAt = _adLoadedAt;
    if (loadedAt == null || now.difference(loadedAt) > _adMaxAge) {
      _discardAd();
      _load();
      return false;
    }

    if (now.difference(_coordinator.launchTime) <
        AdCoordinator.launchGracePeriod) {
      return false;
    }
    if (_navigationsSinceLastAd < minNavigationsBetweenAds) return false;
    if (_adsShownThisSession >= maxAdsPerSession) return false;
    if (!_coordinator.fullScreenGapOk) return false;

    if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
      return false;
    }
    // A dialog (update, voucher, …) or another page is on top.
    if (!context.mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) {
      return false;
    }
    if (_isTyping()) return false;
    return true;
  }

  static bool _isTyping() {
    final focused = FocusManager.instance.primaryFocus?.context;
    if (focused == null) return false;
    return focused.widget is EditableText ||
        focused.findAncestorWidgetOfExactType<EditableText>() != null;
  }

  /// Frees the preloaded ad and timers.
  void dispose() {
    _coordinator.adsEnabled.removeListener(_onAdsEnabledChanged);
    _started = false;
    _retryTimer?.cancel();
    _watchdog?.cancel();
    _discardAd();
  }
}

/// Opens [route] from a list, showing an interstitial first if one is due.
void pushWithAd(BuildContext context, Route<void> route) {
  InterstitialAdManager.instance.showThen(context, () {
    if (context.mounted) Navigator.of(context).push(route);
  });
}

/// Named-route version of [pushWithAd].
void pushNamedWithAd(BuildContext context, String routeName,
    {Object? arguments}) {
  InterstitialAdManager.instance.showThen(context, () {
    if (context.mounted) {
      Navigator.of(context).pushNamed(routeName, arguments: arguments);
    }
  });
}
