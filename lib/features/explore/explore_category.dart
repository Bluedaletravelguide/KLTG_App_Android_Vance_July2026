import 'package:flutter/material.dart';
import 'package:kltheguide/generated/l10n.dart';

/// Explore's top-level categories, as on Home's "Browse by category".
///
/// Until the Explore redesign, each opens its existing page inside the
/// Explore tab: [routeName] is its `appRoutes` name, or null for Explore
/// KL, which is the Explore tab's own root page.
enum ExploreCategory {
  exploreKl(null, Icons.explore, accent: false),
  beyondKl('/rmd-5', Icons.landscape, accent: true),
  shop('/rmd-1', Icons.shopping_bag, accent: false),
  spa('/rmd-3', Icons.spa, accent: true),
  stay('/rmd-2', Icons.hotel, accent: false),
  medical('/rmd-4', Icons.medical_services, accent: true);

  const ExploreCategory(this.pageRoute, this.icon, {required this.accent});

  /// The category's page in `appRoutes`; null = the Explore tab root.
  final String? pageRoute;
  final IconData icon;

  /// Design alternates navy and secondary (orange-brown) icons.
  final bool accent;

  /// Analytics screen name for the category's page.
  String get routeName => pageRoute ?? '/explore';

  /// Short label for tiles (localised where the app has a string).
  String label(BuildContext context) {
    final s = S.of(context);
    return switch (this) {
      exploreKl => s.exploreKL,
      beyondKl => s.beyondKL,
      shop => s.shopLikeLocals,
      spa => s.spaTime,
      stay => s.placesToStay,
      medical => s.medicalTourism,
    };
  }
}
