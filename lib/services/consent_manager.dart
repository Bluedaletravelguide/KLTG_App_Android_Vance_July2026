import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_android/shared_preferences_android.dart';

/// What the user's UMP choice allows Firebase Analytics to do, mapped to
/// Google consent mode. See [ConsentManager.analyticsConsent].
@immutable
class AnalyticsConsent {
  const AnalyticsConsent({
    required this.analyticsStorage,
    required this.adStorage,
    required this.adUserData,
    required this.adPersonalization,
  });

  /// Nothing granted: used until consent is known, and when it is refused.
  static const denied = AnalyticsConsent(
    analyticsStorage: false,
    adStorage: false,
    adUserData: false,
    adPersonalization: false,
  );

  /// Everything granted: regions where no consent is required.
  static const granted = AnalyticsConsent(
    analyticsStorage: true,
    adStorage: true,
    adUserData: true,
    adPersonalization: true,
  );

  final bool analyticsStorage;
  final bool adStorage;
  final bool adUserData;
  final bool adPersonalization;

  @override
  bool operator ==(Object other) =>
      other is AnalyticsConsent &&
      other.analyticsStorage == analyticsStorage &&
      other.adStorage == adStorage &&
      other.adUserData == adUserData &&
      other.adPersonalization == adPersonalization;

  @override
  int get hashCode =>
      Object.hash(analyticsStorage, adStorage, adUserData, adPersonalization);

  @override
  String toString() => 'AnalyticsConsent(analytics: $analyticsStorage, '
      'ads: $adStorage, adUserData: $adUserData, '
      'adPersonalization: $adPersonalization)';
}

/// Google User Messaging Platform (UMP) consent, required before requesting
/// ads (GDPR / UK and US state privacy messages are configured in the AdMob
/// console under Privacy & messaging).
///
/// Every call swallows platform errors: if consent can't be determined the
/// app simply doesn't request ads.
class ConsentManager {
  ConsentManager._();

  /// Updates consent info and, only if the user's region requires it and
  /// they haven't answered yet, shows the consent form. Completes when the
  /// form is closed or nothing needed to be shown.
  static Future<void> gatherConsent() {
    final done = Completer<void>();
    void finish() {
      if (!done.isCompleted) done.complete();
    }

    try {
      ConsentInformation.instance.requestConsentInfoUpdate(
        ConsentRequestParameters(),
        () async {
          try {
            await ConsentForm.loadAndShowConsentFormIfRequired((_) {});
          } catch (_) {}
          finish();
        },
        (_) => finish(),
      );
    } catch (_) {
      finish();
    }
    return done.future;
  }

  /// True once consent (or "not required") allows ad requests.
  static Future<bool> canRequestAds() async {
    try {
      return await ConsentInformation.instance.canRequestAds();
    } catch (_) {
      return false;
    }
  }

  /// The user's consent for Firebase Analytics, read from UMP.
  ///
  /// `canRequestAds()` can't be used for this: it is also true when an EEA
  /// user taps "Do not consent". So the decision comes from the UMP consent
  /// status plus the IAB TCF purpose choices UMP saves on the device (the
  /// `IABTCF_*` keys in the default SharedPreferences / NSUserDefaults).
  static Future<AnalyticsConsent> analyticsConsent() async {
    try {
      final status = await ConsentInformation.instance.getConsentStatus();
      final prefs = SharedPreferencesAsync(
        // UMP writes to the app's *default* SharedPreferences file, which the
        // plugin only reads with the legacy backend and no file name.
        options: Platform.isAndroid
            ? const SharedPreferencesAsyncAndroidOptions(
                backend:
                    SharedPreferencesAndroidBackendLibrary.SharedPreferences,
              )
            : const SharedPreferencesOptions(),
      );
      return analyticsConsentFrom(
        status: status,
        gdprApplies: await _readInt(prefs, 'IABTCF_gdprApplies'),
        purposeConsents: await _readString(prefs, 'IABTCF_PurposeConsents'),
      );
    } catch (_) {
      return AnalyticsConsent.denied;
    }
  }

  /// Maps the UMP status and TCF purposes to consent mode.
  ///
  /// * Consent still unknown, or required and not yet given: all denied.
  /// * No consent required for this region: all granted.
  /// * Consent obtained but GDPR doesn't apply (e.g. US state privacy
  ///   messages, which are opt-out): all granted.
  /// * GDPR applies: Google's TCF mapping. Storage (analytics and ads)
  ///   needs Purpose 1, ad user data Purposes 1 and 7, ad personalisation
  ///   Purposes 3 and 4.
  @visibleForTesting
  static AnalyticsConsent analyticsConsentFrom({
    required ConsentStatus status,
    required int? gdprApplies,
    required String? purposeConsents,
  }) {
    switch (status) {
      case ConsentStatus.notRequired:
        return AnalyticsConsent.granted;
      case ConsentStatus.unknown:
      case ConsentStatus.required:
        return AnalyticsConsent.denied;
      case ConsentStatus.obtained:
        break;
    }
    if (gdprApplies != 1) return AnalyticsConsent.granted;

    final p = purposeConsents ?? '';
    bool purpose(int n) => p.length >= n && p[n - 1] == '1';
    return AnalyticsConsent(
      analyticsStorage: purpose(1),
      adStorage: purpose(1),
      adUserData: purpose(1) && purpose(7),
      adPersonalization: purpose(3) && purpose(4),
    );
  }

  // UMP stores some keys as native ints and others as strings; a type
  // mismatch throws on Android, so each read is guarded.
  static Future<int?> _readInt(SharedPreferencesAsync prefs, String key) async {
    try {
      return await prefs.getInt(key);
    } catch (_) {
      try {
        return int.tryParse(await prefs.getString(key) ?? '');
      } catch (_) {
        return null;
      }
    }
  }

  static Future<String?> _readString(
    SharedPreferencesAsync prefs,
    String key,
  ) async {
    try {
      return await prefs.getString(key);
    } catch (_) {
      return null;
    }
  }

  /// Whether the user's region requires a "Privacy settings" entry point.
  static Future<bool> isPrivacyOptionsRequired() async {
    try {
      return await ConsentInformation.instance
              .getPrivacyOptionsRequirementStatus() ==
          PrivacyOptionsRequirementStatus.required;
    } catch (_) {
      return false;
    }
  }

  /// Shows the privacy options form so the user can change their choice.
  /// Returns false (without showing anything) when the form isn't required
  /// for this user or couldn't be shown.
  static Future<bool> showPrivacyOptionsForm() async {
    if (!await isPrivacyOptionsRequired()) return false;
    final done = Completer<bool>();
    try {
      await ConsentForm.showPrivacyOptionsForm((error) {
        if (!done.isCompleted) done.complete(error == null);
      });
    } catch (_) {
      if (!done.isCompleted) done.complete(false);
    }
    return done.future;
  }
}
