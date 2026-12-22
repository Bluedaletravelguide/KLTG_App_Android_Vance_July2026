import 'package:flutter/material.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';
import 'package:kltheguide/features/auth/google_sign_in_button.dart';
import 'package:kltheguide/features/auth/sign_in_prompt.dart';
import 'package:kltheguide/generated/l10n.dart';
import 'package:provider/provider.dart';

/// The "Sign in to unlock" bottom sheet for a locked feature (design:
/// 06_home_guest.html, lock sheet). [feature] names what is locked.
///
/// Continue with Google signs in here and closes the sheet on success;
/// "Other sign-in options" opens the email sign-in / sign-up flow
/// ([showSignInPrompt]).
Future<void> showSignInSheet(BuildContext context, {required String feature}) {
  final c = context.tokenColors;
  return showModalBottomSheet<void>(
    context: context,
    // Above the bottom navigation bar.
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: c.brightness == Brightness.dark
        ? c.surfaceContainerLow
        : c.surfaceContainerLowest,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
    ),
    builder: (_) => _SignInSheet(feature: feature, hostContext: context),
  );
}

class _SignInSheet extends StatefulWidget {
  const _SignInSheet({required this.feature, required this.hostContext});

  final String feature;

  /// The page that opened the sheet: "Other sign-in options" opens from
  /// there once the sheet is closed.
  final BuildContext hostContext;

  @override
  State<_SignInSheet> createState() => _SignInSheetState();
}

class _SignInSheetState extends State<_SignInSheet> {
  /// Errors show only for a sign-in started from this sheet.
  bool _tried = false;

  Future<void> _google() async {
    final auth = context.read<AuthViewModel>();
    setState(() => _tried = true);
    await auth.loginWithGoogle();
    if (mounted && auth.isAuthenticated) Navigator.of(context).pop();
  }

  void _otherOptions() {
    Navigator.of(context).pop();
    final host = widget.hostContext;
    if (host.mounted) showSignInPrompt(host);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    final auth = context.watch<AuthViewModel>();
    final error = _tried && !auth.isLoading ? auth.errorMessage : null;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.section),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: c.outlineVariant,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: c.secondaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.lock_open,
                      size: 22, color: c.onSecondaryContainer),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(s.guestSignInToUnlock,
                            style: text.headlineMedium
                                ?.copyWith(color: c.onSurface)),
                      ),
                      Text(s.guestUnlockFeature(widget.feature),
                          style: text.bodyMedium
                              ?.copyWith(color: c.onSurfaceVariant)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            GoogleSignInButton(
              onPressed: _google,
              isLoading: auth.isLoading,
              style: GoogleButtonStyle.navy,
            ),
            if (error != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Semantics(
                liveRegion: true,
                child: Text(error,
                    textAlign: TextAlign.center,
                    style: text.bodySmall?.copyWith(color: c.error)),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            OutlinedButton(
              onPressed: auth.isLoading ? null : _otherOptions,
              style: OutlinedButton.styleFrom(
                foregroundColor: c.onSurface,
                minimumSize: const Size.fromHeight(AppSpacing.minTouch),
                shape: const StadiumBorder(),
                side: BorderSide(color: c.outlineVariant),
                textStyle: text.labelLarge,
              ),
              child: Text(s.guestOtherSignIn),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              style: TextButton.styleFrom(
                foregroundColor: c.onSurfaceVariant,
                minimumSize: const Size.fromHeight(AppSpacing.minTouch),
                textStyle: text.labelLarge,
              ),
              child: Text(s.guestNotNow),
            ),
          ],
        ),
      ),
    );
  }
}
