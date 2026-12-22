import 'dart:async';

import 'package:flutter/material.dart';
import 'package:kltheguide/features/auth/auth_flow.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';
import 'package:kltheguide/features/onboarding/launch_flow_view_model.dart';
import 'package:kltheguide/services/ad_coordinator.dart';
import 'package:provider/provider.dart';

/// The Sign In screen shown once at launch, over the shell: after
/// onboarding on a fresh install, on the first launch after updating from
/// the old app, and on the first launch after logging out. Skipped when
/// the member is already signed in.
///
/// "Explore as guest" or Back lands on Home as a guest; signing in or up
/// goes through Welcome (only for a new account) to Home.
abstract final class FirstLaunchSignIn {
  /// Shows the Sign In screen if it is due, and completes once it and any
  /// screen it led to (Verify email, Welcome) are closed, so the shell's
  /// launch popups never cover them. [context] must be the shell's.
  static Future<void> showIfPending(BuildContext context) async {
    try {
      final launch = Provider.of<LaunchFlowViewModel?>(context, listen: false);
      if (launch == null || !launch.signInPromptPending) return;

      final auth = context.read<AuthViewModel>();
      await auth.whenSessionChecked();
      if (!context.mounted) return;
      if (auth.isAuthenticated) {
        await launch.completeSignInPrompt();
        return;
      }

      final shellRoute = ModalRoute.of(context);
      AdCoordinator.instance.inOnboarding = true;
      await showSignIn(context);
      await launch.completeSignInPrompt();
      if (shellRoute != null) await _backOnTop(shellRoute);
    } finally {
      // Set by the Splash, and kept for the whole first-launch flow.
      AdCoordinator.instance.inOnboarding = false;
    }
  }

  /// Waits until [route] is the top route again with no page animating
  /// over it (Sign In closed, Welcome closed if it was shown).
  static Future<void> _backOnTop(ModalRoute<dynamic> route) {
    final animation = route.secondaryAnimation;
    bool settled() =>
        route.isCurrent &&
        (animation == null || animation.status == AnimationStatus.dismissed);
    if (settled() || animation == null) return Future.value();

    final done = Completer<void>();
    void listener(AnimationStatus _) {
      if (!route.isActive) {
        animation.removeStatusListener(listener);
        done.complete();
      } else if (settled()) {
        animation.removeStatusListener(listener);
        done.complete();
      }
    }

    animation.addStatusListener(listener);
    return done.future;
  }
}
