import 'dart:io';

import 'package:flutter/foundation.dart';

/// Platform-specific AdMob unit IDs. The Android units must not be reused on
/// iOS — they belong to a different AdMob platform entry and serve zero ads
/// there.
///
/// Only release builds use the real units, so debug and profile runs on a
/// developer's phone never load (or risk clicking) live ads.
class AdConfig {
  AdConfig._();

  // Google's official sample units: always safe to load and click.
  static const String _testBannerAndroid =
      'ca-app-pub-3940256099942544/9214589741'; // adaptive banner
  static const String _testBannerIos =
      'ca-app-pub-3940256099942544/2435281174'; // adaptive banner
  static const String _testInterstitialAndroid =
      'ca-app-pub-3940256099942544/1033173712';
  static const String _testInterstitialIos =
      'ca-app-pub-3940256099942544/4411468910';
  static const String _testAppOpenAndroid =
      'ca-app-pub-3940256099942544/9257395921';
  static const String _testAppOpenIos =
      'ca-app-pub-3940256099942544/5575463023';

  // Real Android units.
  static const String _releaseBannerAndroid =
      'ca-app-pub-7002644831588730/4427349537';
  static const String _releaseInterstitialAndroid =
      'ca-app-pub-7002644831588730/8875777928';
  static const String _releaseAppOpenAndroid =
      'ca-app-pub-7002644831588730/6768489334';

  /// Inline anchored adaptive banner ([AppBannerAd]).
  static String get bannerAdUnitId {
    if (Platform.isIOS) {
      // TODO: replace with the real iOS banner unit before App Store release.
      return _testBannerIos;
    }
    return kReleaseMode ? _releaseBannerAndroid : _testBannerAndroid;
  }

  /// Full-screen interstitial (InterstitialAdManager).
  static String get interstitialAdUnitId {
    if (Platform.isIOS) {
      // TODO: replace with the real iOS interstitial unit before App Store
      // release.
      return _testInterstitialIos;
    }
    return kReleaseMode
        ? _releaseInterstitialAndroid
        : _testInterstitialAndroid;
  }

  /// App open ad shown on return to the app (AppOpenAdManager).
  static String get appOpenAdUnitId {
    if (Platform.isIOS) {
      // TODO: replace with the real iOS app open unit before App Store
      // release.
      return _testAppOpenIos;
    }
    return kReleaseMode ? _releaseAppOpenAndroid : _testAppOpenAndroid;
  }
}
