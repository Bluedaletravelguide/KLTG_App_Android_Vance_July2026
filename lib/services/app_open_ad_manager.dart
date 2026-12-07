import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:kltheguide/services/ad_config.dart';
import 'package:kltheguide/services/ad_coordinator.dart';

/// AdMob app open ad, shown when the user comes back to the app.
///
/// Rules (all must hold):
/// - [AdCoordinator.adsEnabled]: consent, SDK ready, remote switch
///   `admobrandomswitch` == "1"
/// - the app was in the background for at least [minBackgroundTime]; never
///   on cold start (nothing was backgrounded yet)
/// - the preloaded ad is younger than [maxAdAge] (else it's discarded and
///   reloaded, and this return is skipped)
/// - at most [maxAdsPerSession] app open ads per session
/// - no full-screen ad on screen or in the last 2 minutes; showing one also
///   starts that 2-minute gap for the interstitial
/// - not during onboarding, any dialog (incl. the update dialog) or the
///   purchase flow ([AdCoordinator.isSensitiveScreen])
/// - not when the user is returning from tapping one of our ads
class AppOpenAdManager {
  AppOpenAdManager._();
  static final AppOpenAdManager instance = AppOpenAdManager._();

  static const Duration minBackgroundTime = Duration(seconds: 30);
  static const Duration maxAdAge = Duration(hours: 4);
  static const int maxAdsPerSession = 3;

  static const List<Duration> _retryDelays = [
    Duration(seconds: 30),
    Duration(minutes: 2),
    Duration(minutes: 5),
  ];

  AdCoordinator get _coordinator => AdCoordinator.instance;

  AppLifecycleListener? _lifecycle;
  AppOpenAd? _ad;
  DateTime? _adLoadedAt;
  bool _loading = false;
  int _loadFailures = 0;
  Timer? _retryTimer;
  int _adsShownThisSession = 0;

  /// When the app last went to the background; null on cold start and
  /// while one of our own full-screen ads covers the app.
  DateTime? _backgroundedAt;

  /// Starts listening to the app lifecycle and preloading.
  void start() {
    if (_lifecycle != null) return;
    _lifecycle = AppLifecycleListener(
      onHide: _onBackground,
      onShow: _onForeground,
    );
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

  void _onBackground() {
    // Our own interstitial / app open ad (or the advertiser's page opened
    // from it) also hides the app; that isn't the user leaving.
    if (_coordinator.isShowingFullScreenAd.value) return;
    _backgroundedAt ??= DateTime.now();
  }

  void _onForeground() {
    final since = _backgroundedAt;
    _backgroundedAt = null;
    final returningFromAdClick = _coordinator.takeAppOpenSuppression();
    if (since == null || returningFromAdClick) return;
    if (DateTime.now().difference(since) < minBackgroundTime) return;
    _maybeShow();
  }

  void _maybeShow() {
    final ad = _ad;
    if (ad == null || !_coordinator.adsEnabled.value) return;

    final loadedAt = _adLoadedAt;
    if (loadedAt == null || DateTime.now().difference(loadedAt) > maxAdAge) {
      _discardAd();
      _load();
      return;
    }
    if (_adsShownThisSession >= maxAdsPerSession) return;
    if (!_coordinator.fullScreenGapOk) return;
    if (_coordinator.isSensitiveScreen) return;

    _ad = null;
    _adLoadedAt = null;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (_) {
        _coordinator.onFullScreenAdShown();
        _adsShownThisSession++;
      },
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _coordinator.onFullScreenAdClosed();
        _load();
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        _coordinator.onFullScreenAdClosed();
        _load();
      },
    );
    _coordinator.isShowingFullScreenAd.value = true;
    ad.show();
  }

  void _load() {
    if (!_coordinator.adsEnabled.value || _ad != null || _loading) return;
    if (_adsShownThisSession >= maxAdsPerSession) return;
    _loading = true;
    AppOpenAd.load(
      adUnitId: AdConfig.appOpenAdUnitId,
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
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

  /// Stops listening and frees the preloaded ad.
  void dispose() {
    _lifecycle?.dispose();
    _lifecycle = null;
    _coordinator.adsEnabled.removeListener(_onAdsEnabledChanged);
    _retryTimer?.cancel();
    _discardAd();
  }
}
