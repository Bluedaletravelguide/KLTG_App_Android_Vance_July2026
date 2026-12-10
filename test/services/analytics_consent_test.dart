import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:kltheguide/services/consent_manager.dart';

void main() {
  AnalyticsConsent map(
    ConsentStatus status, {
    int? gdprApplies,
    String? purposes,
  }) =>
      ConsentManager.analyticsConsentFrom(
        status: status,
        gdprApplies: gdprApplies,
        purposeConsents: purposes,
      );

  group('ConsentManager.analyticsConsentFrom', () {
    test('not required: everything granted', () {
      expect(map(ConsentStatus.notRequired), AnalyticsConsent.granted);
    });

    test('unknown or not yet answered: everything denied', () {
      expect(map(ConsentStatus.unknown), AnalyticsConsent.denied);
      expect(
        map(ConsentStatus.required, gdprApplies: 1, purposes: '1111111111'),
        AnalyticsConsent.denied,
      );
    });

    test('obtained outside GDPR (US state message): granted', () {
      expect(
        map(ConsentStatus.obtained, gdprApplies: 0),
        AnalyticsConsent.granted,
      );
      expect(map(ConsentStatus.obtained), AnalyticsConsent.granted);
    });

    test('GDPR "Consent" to all purposes: granted', () {
      expect(
        map(ConsentStatus.obtained, gdprApplies: 1, purposes: '11111111111'),
        AnalyticsConsent.granted,
      );
    });

    test('GDPR "Do not consent": denied', () {
      expect(
        map(ConsentStatus.obtained, gdprApplies: 1, purposes: '00000000000'),
        AnalyticsConsent.denied,
      );
      expect(
        map(ConsentStatus.obtained, gdprApplies: 1, purposes: ''),
        AnalyticsConsent.denied,
      );
      expect(
        map(ConsentStatus.obtained, gdprApplies: 1),
        AnalyticsConsent.denied,
      );
    });

    test('GDPR storage only (Purpose 1): analytics on, ad signals off', () {
      expect(
        map(ConsentStatus.obtained, gdprApplies: 1, purposes: '1000000000'),
        const AnalyticsConsent(
          analyticsStorage: true,
          adStorage: true,
          adUserData: false,
          adPersonalization: false,
        ),
      );
    });

    test('GDPR without Purpose 1: no storage even with other purposes', () {
      expect(
        map(ConsentStatus.obtained, gdprApplies: 1, purposes: '0111111111'),
        const AnalyticsConsent(
          analyticsStorage: false,
          adStorage: false,
          adUserData: false,
          adPersonalization: true,
        ),
      );
    });
  });
}
