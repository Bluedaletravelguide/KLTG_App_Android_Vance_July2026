import 'dart:async';

import 'package:google_mobile_ads/google_mobile_ads.dart';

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
