import 'package:flutter/material.dart';
import 'package:kltheguide/features/auth/auth_flow.dart';

/// Opens the Sign In screen. Kept for older callers (the sign-in sheet);
/// new code calls [showSignIn] directly.
void showSignInPrompt(BuildContext context) => showSignIn(context);
