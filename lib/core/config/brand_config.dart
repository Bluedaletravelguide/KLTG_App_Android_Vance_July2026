import 'package:flutter/material.dart';

/// Brand settings for this "The Guide" app.
///
/// This is the only file to change when reusing the app as a template for
/// Melaka, Seremban, KV4L and so on (SRS NFR-07).
abstract final class BrandConfig {
  static const appName = 'KL The Guide';
  static const tagline = 'The Ultimate Kuala Lumpur Companion';
  static const website = 'kltheguide.com.my';

  // Assets
  static const logo = 'assets/brand/logo.png';
  static const skyline = 'assets/brand/kl_skyline_wide.svg';

  // Brand colours (Stitch: brand-navy, brand-orange)
  static const navy = Color(0xFF1B1F5E);
  static const onNavy = Color(0xFFFFFFFF);
  static const orange = Color(0xFFF07D2A);

  /// Text/icons on orange. Stitch: always deep ink, for 4.5:1 contrast.
  static const onOrange = Color(0xFF191C1F);
}
