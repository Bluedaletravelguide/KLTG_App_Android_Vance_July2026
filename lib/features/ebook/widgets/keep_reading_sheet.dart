import 'package:flutter/material.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/features/auth/auth_flow.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';
import 'package:kltheguide/features/auth/email_sign_in_page.dart';
import 'package:kltheguide/features/auth/google_sign_in_button.dart';
import 'package:kltheguide/features/ebook/widgets/ebook_common.dart';
import 'package:provider/provider.dart';

/// "Keep reading for free" (design 22, guest page limit): Continue with
/// Google, Sign in with email, Not now. The reader reloads the full book
/// by itself once the user is signed in.
Future<void> showKeepReadingSheet(
  BuildContext context, {
  required VoidCallback onSignInStarted,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: ebookCardColor(context),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
    ),
    builder: (_) => _KeepReadingSheet(
      hostContext: context,
      onSignInStarted: onSignInStarted,
    ),
  );
}

class _KeepReadingSheet extends StatefulWidget {
  const _KeepReadingSheet({
    required this.hostContext,
    required this.onSignInStarted,
  });

  /// The reader: the email sign-in screen opens from there.
  final BuildContext hostContext;
  final VoidCallback onSignInStarted;

  @override
  State<_KeepReadingSheet> createState() => _KeepReadingSheetState();
}

class _KeepReadingSheetState extends State<_KeepReadingSheet> {
  bool _tried = false;

  Future<void> _google() async {
    final auth = context.read<AuthViewModel>();
    setState(() => _tried = true);
    widget.onSignInStarted();
    auth.clearError();
    await auth.loginWithGoogle();
    if (mounted && auth.isAuthenticated) Navigator.of(context).pop();
  }

  void _email() {
    widget.onSignInStarted();
    Navigator.of(context).pop();
    final host = widget.hostContext;
    if (!host.mounted) return;
    host.read<AuthViewModel>().clearError();
    // finishAuth closes the auth screens and lands back in the reader.
    pushAuthRoute<void>(
      host,
      AuthRoutes.emailSignIn,
      const EmailSignInPage(flow: AuthFlow()),
    );
  }

  @override
  Widget build(BuildContext context) {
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: AppSpacing.minTouch,
                  height: AppSpacing.minTouch,
                  decoration: BoxDecoration(
                    color: c.secondaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.lock, size: 22, color: c.onSecondaryContainer),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text('Keep reading for free',
                            style: text.headlineMedium
                                ?.copyWith(color: c.onSurface)),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text('Sign in to read the whole book',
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
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: auth.isLoading ? null : _email,
              style: OutlinedButton.styleFrom(
                foregroundColor: c.onSurface,
                minimumSize: const Size.fromHeight(AppSpacing.minTouch),
                shape: const StadiumBorder(),
                side: BorderSide(color: c.outlineVariant),
                textStyle: text.labelLarge,
              ),
              child: const Text('Sign in with email'),
            ),
            const SizedBox(height: AppSpacing.xs),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              style: TextButton.styleFrom(
                foregroundColor: c.onSurfaceVariant,
                minimumSize: const Size.fromHeight(AppSpacing.minTouch),
                textStyle: text.labelLarge,
              ),
              child: const Text('Not now'),
            ),
          ],
        ),
      ),
    );
  }
}
