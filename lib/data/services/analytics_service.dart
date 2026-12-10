import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:kltheguide/services/consent_manager.dart';

/// How a member signed in or registered; the `method` parameter of the
/// standard `login` / `sign_up` events.
enum AuthMethod {
  email,
  google,
  apple;

  String get value => name;
}

/// The app's single entry point to Firebase Analytics. Registered once at
/// the root of the app (see `main.dart`); view models and widgets get it
/// with `context.read<AnalyticsService>()`.
///
/// Collection starts switched off (see the native
/// `firebase_analytics_collection_enabled` / `FIREBASE_ANALYTICS_COLLECTION_ENABLED`
/// flags) and is only switched on by [applyConsent] once UMP says the user
/// agreed. Every call swallows errors: analytics must never break a screen.
///
/// Names follow Firebase's limits: snake_case, at most 40 characters for
/// event and parameter names, 24 for user properties, 100 for values.
class AnalyticsService {
  AnalyticsService(this._analytics);

  final FirebaseAnalytics _analytics;

  /// For `MaterialApp.navigatorObservers`: logs a `screen_view` for every
  /// named route.
  late final FirebaseAnalyticsObserver observer = createObserver();

  /// A new observer for a nested [Navigator] (e.g. each bottom-nav tab): an
  /// observer can only be attached to one navigator.
  FirebaseAnalyticsObserver createObserver() =>
      FirebaseAnalyticsObserver(analytics: _analytics);

  // Custom event names.
  static const eventQuizPlay = 'quiz_play';
  static const eventCheckIn = 'check_in';
  static const eventBannerImpression = 'banner_impression';
  static const eventBannerClick = 'banner_click';

  // Custom parameter and user property names.
  static const paramQuizId = 'quiz_id';
  static const paramScore = 'score';
  static const paramPlaceId = 'place_id';
  static const paramBannerName = 'banner_name';
  static const propertySignupSource = 'signup_source';

  // ------------------------------------------------------------- Consent

  /// Turns collection on or off and sets consent mode from UMP. Call after
  /// the UMP flow at launch and after the user changes their choice.
  Future<void> applyConsent([AnalyticsConsent? consent]) async {
    final c = consent ?? await ConsentManager.analyticsConsent();
    await _guard(() async {
      await _analytics.setConsent(
        analyticsStorageConsentGranted: c.analyticsStorage,
        adStorageConsentGranted: c.adStorage,
        adUserDataConsentGranted: c.adUserData,
        adPersonalizationSignalsConsentGranted: c.adPersonalization,
      );
      // No analytics consent: send nothing at all, not even the cookieless
      // pings consent mode would otherwise allow.
      await _analytics.setAnalyticsCollectionEnabled(c.analyticsStorage);
    });
  }

  // ---------------------------------------------------------------- Auth

  Future<void> logLogin(AuthMethod method) =>
      _guard(() => _analytics.logLogin(loginMethod: method.value));

  Future<void> logSignUp(AuthMethod method) =>
      _guard(() => _analytics.logSignUp(signUpMethod: method.value));

  /// The member's server id, so events from one member's devices are
  /// joined up. Never pass an email or other personal data. Null or empty
  /// clears it (logout).
  Future<void> setUserId(String? memberId) => _guard(() => _analytics.setUserId(
      id: (memberId == null || memberId.isEmpty) ? null : memberId));

  /// Clears the user id and member-specific user properties.
  Future<void> clearUser() async {
    await setUserId(null);
    await setSignupSource(null);
  }

  /// How the member's account was created, e.g. [AuthMethod.value].
  Future<void> setSignupSource(String? source) => _guard(() => _analytics
      .setUserProperty(name: propertySignupSource, value: _clip(source)));

  // ------------------------------------------------- Features (not wired)

  /// Not called yet: ready for the quiz feature.
  Future<void> logQuizPlay({required String quizId, required int score}) =>
      _log(eventQuizPlay, {paramQuizId: quizId, paramScore: score});

  /// Not called yet: ready for the check-in feature.
  Future<void> logCheckIn({required String placeId}) =>
      _log(eventCheckIn, {paramPlaceId: placeId});

  // ------------------------------------------------------------- Screens

  /// A screen view the navigator observers can't see, e.g. switching back
  /// to a bottom-nav tab that was already open.
  Future<void> logScreenView(String screenName) =>
      _guard(() => _analytics.logScreenView(screenName: _clip(screenName)));

  // ------------------------------------------------------------- Banners

  Future<void> logBannerImpression(String bannerName) =>
      _log(eventBannerImpression, {paramBannerName: bannerName});

  Future<void> logBannerClick(String bannerName) =>
      _log(eventBannerClick, {paramBannerName: bannerName});

  // ------------------------------------------------------------- Helpers

  Future<void> _log(String name, Map<String, Object> parameters) => _guard(
        () => _analytics.logEvent(
          name: name,
          parameters: {
            for (final e in parameters.entries)
              e.key: e.value is String ? _clip(e.value as String)! : e.value,
          },
        ),
      );

  /// Firebase drops string values over 100 characters.
  static String? _clip(String? value) =>
      value == null || value.length <= 100 ? value : value.substring(0, 100);

  static Future<void> _guard(Future<void> Function() call) async {
    try {
      await call();
    } catch (e) {
      debugPrint('AnalyticsService: $e');
    }
  }
}
