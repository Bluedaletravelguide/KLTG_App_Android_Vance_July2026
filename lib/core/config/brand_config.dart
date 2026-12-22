import 'package:flutter/material.dart';

/// Brand settings for this "The Guide" app.
///
/// This is the only file to change when reusing the app as a template for
/// Melaka, Seremban, KV4L and so on (SRS NFR-07).
abstract final class BrandConfig {
  static const appName = 'KL The Guide';
  static const tagline = 'The Ultimate Kuala Lumpur Companion';
  static const website = 'kltheguide.com.my';

  // City, as used in texts ("Free for everyone visiting KL").
  static const cityName = 'Kuala Lumpur';
  static const cityShortName = 'KL';

  /// The city's offset from UTC. Event times from the server are the
  /// city's wall-clock times, so "Today" and "ended" are judged by the
  /// city's clock, not the phone's time zone. (Malaysia: UTC+8, no DST.)
  static const cityUtcOffset = Duration(hours: 8);

  /// The current wall-clock time in the city (as a plain DateTime).
  static DateTime cityNow() {
    final t = DateTime.now().toUtc().add(cityUtcOffset);
    return DateTime(t.year, t.month, t.day, t.hour, t.minute, t.second);
  }

  /// Local greeting on the Welcome screen ("Selamat Datang, Aisyah!").
  static const localWelcome = 'Selamat Datang';

  /// The company named in the sign-in legal line.
  static const companyName = 'Bluedale';

  /// Legal pages linked from the sign-in screens. Empty: the names show
  /// as plain text, without a link.
  // TODO(T13): set the real Terms of Use and Privacy Policy URLs.
  static const termsOfUseUrl = '';
  static const privacyPolicyUrl = '';

  /// The member newsletter's name ("Also stop the KL Weekly Newsletter").
  static const newsletterName = 'KL Weekly Newsletter';

  /// The website's own account deletion page, linked from Delete account.
  static const deleteAccountWebUrl =
      'https://kltheguide.com.my/auth/account-deletion.php';

  // Assets
  /// Square logo on white (tile on the "Begin your KL journey" page).
  static const logo = 'assets/images/android-chrome-512x512.png';
  static const skyline = 'assets/brand/kl_skyline_wide.svg';

  // Native splash (shown while the app starts): [navy] with the logo on a
  // white rounded square. Not used by Dart code: tool/make_splash_images.dart
  // reads these paths and [navy] from this file, makes the two images from
  // [splashLogoSource] and writes flutter_native_splash.yaml. For another
  // city, change these and run the steps in that script.

  /// The transparent logo the splash images are made from.
  static const splashLogoSource = 'assets/brand/kltheguide_logo.png';

  /// iOS and Android 11 and below.
  static const splashLogo = 'assets/brand/splash_logo.png';

  /// Android 12+ (960 x 960, fits inside the round mask).
  static const splashLogoAndroid12 = 'assets/brand/splash_logo_android12.png';

  // Brand colours (Stitch: brand-navy, brand-orange)
  static const navy = Color(0xFF1B1F5E);
  static const onNavy = Color(0xFFFFFFFF);
  static const orange = Color(0xFFF07D2A);

  /// Text/icons on orange. Stitch: always deep ink, for 4.5:1 contrast.
  static const onOrange = Color(0xFF191C1F);
}
