import 'package:flutter/material.dart';
import 'package:kltheguide/features/explore/explore_catalog.dart';
import 'package:kltheguide/generated/l10n.dart';

/// The categories on Home's "Browse by category" tiles. Each opens the
/// Explore tab on its [tab] (see `ShellViewModel.openExplore`).
enum ExploreCategory {
  exploreKl(ExploreTab.exploreKl, Icons.explore, accent: false),
  beyondKl(ExploreTab.beyondKl, Icons.landscape, accent: true),
  shop(ExploreTab.shop, Icons.shopping_bag, accent: false),
  spa(ExploreTab.spa, Icons.spa, accent: true),
  stay(ExploreTab.stay, Icons.hotel, accent: false),
  medical(ExploreTab.medical, Icons.medical_services, accent: true);

  const ExploreCategory(this.tab, this.icon, {required this.accent});

  /// The Explore tab the tile opens.
  final ExploreTab tab;
  final IconData icon;

  /// Design alternates navy and secondary (orange-brown) icons.
  final bool accent;

  /// Analytics screen name for the category.
  String get routeName => tab.routeName;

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
