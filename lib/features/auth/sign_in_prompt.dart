import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:kltheguide/features/auth/auth_debug_page.dart';

/// Opens sign-in / sign-up. Used by the profile avatar and Home's guest
/// passport card.
///
/// TEMPORARY until the real sign-in screen exists: the auth debug page in
/// debug builds; release builds only get a message.
void showSignInPrompt(BuildContext context) {
  if (kDebugMode) {
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(
        settings: const RouteSettings(name: '/auth-debug'),
        builder: (_) => const AuthDebugPage(),
      ),
    );
    return;
  }
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      const SnackBar(content: Text('Sign-in is coming soon.')),
    );
}
