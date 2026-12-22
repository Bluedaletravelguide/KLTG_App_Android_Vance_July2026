import 'package:flutter/material.dart';

/// One onboarding slide's picture. Its title and text are in l10n
/// (`onboardingSlide1Title` ... `onboardingSlide3Body`).
@immutable
class OnboardingSlideConfig {
  const OnboardingSlideConfig({required this.icon, this.image});

  /// Shown in the "Slide 1 of 3" badge, and large on the branded panel
  /// that stands in while [image] is null.
  final IconData icon;

  /// A photo asset (4:3), e.g. 'assets/onboarding/kwai_chai_hong.jpg'.
  /// Null: a navy songket panel with [icon] instead.
  final String? image;
}

/// The onboarding slides (design: docs/design/auth/02_onboarding.html).
/// City-specific: change the pictures here when reusing the app for
/// another city.
abstract final class OnboardingConfig {
  // TODO(T15): add the three photos (rights-cleared) to assets/onboarding/
  // and set `image`. Design: Kwai Chai Hong, Batu Caves, Central Market.
  static const slides = [
    // Discover KL like a local.
    OnboardingSlideConfig(icon: Icons.explore_outlined),
    // Plan your days: Explore, Place detail, My Trip.
    OnboardingSlideConfig(icon: Icons.event_note_outlined),
    // E-Books and Travel Buddy.
    OnboardingSlideConfig(icon: Icons.menu_book_outlined),
  ];
}
