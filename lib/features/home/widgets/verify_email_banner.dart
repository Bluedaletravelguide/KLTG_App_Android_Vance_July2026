import 'package:flutter/material.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';
import 'package:kltheguide/generated/l10n.dart';
import 'package:provider/provider.dart';

/// "Please verify your email — check your inbox" on the member Home, for
/// email/password accounts that haven't verified yet
/// ([AuthViewModel.showVerifyBanner]). "I've verified" asks the server
/// ("Email verified ✓" or "Not verified yet"); Resend sends the email
/// again (the server allows one every two minutes and says so); × hides
/// the banner for this session. The shell reloads the member on app
/// resume, so the banner goes away after the link is clicked.
class VerifyEmailBanner extends StatelessWidget {
  const VerifyEmailBanner({super.key});

  static void _snack(ScaffoldMessengerState messenger, String text) => messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _resend(BuildContext context) async {
    final s = S.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final (outcome, message) =
        await context.read<AuthViewModel>().resendVerification();
    _snack(
      messenger,
      switch (outcome) {
        ResendVerifyOutcome.sent => s.authVerifySent,
        ResendVerifyOutcome.alreadyVerified => s.authEmailVerified,
        ResendVerifyOutcome.tooSoon ||
        ResendVerifyOutcome.failed =>
          message ?? s.authOffline,
      },
    );
  }

  Future<void> _check(BuildContext context) async {
    final s = S.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final (outcome, message) =
        await context.read<AuthViewModel>().checkEmailVerified();
    final text = switch (outcome) {
      VerifyCheckOutcome.verified => s.authEmailVerified,
      VerifyCheckOutcome.notVerified => s.authNotVerifiedYet,
      // Null: a check was already running.
      VerifyCheckOutcome.failed => message,
    };
    if (text != null) _snack(messenger, text);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    if (!auth.showVerifyBanner) return const SizedBox.shrink();

    final s = S.of(context);
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    final resending = auth.isResendingVerification;
    final checking = auth.isCheckingVerification;

    Widget action(String label, bool busy, VoidCallback onPressed) =>
        TextButton(
          onPressed: resending || checking ? null : onPressed,
          style: TextButton.styleFrom(
            foregroundColor: c.onTertiaryContainer,
            disabledForegroundColor:
                c.onTertiaryContainer.withValues(alpha: 0.5),
            minimumSize: const Size(48, AppSpacing.minTouch),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            textStyle: text.labelLarge,
          ),
          child: busy
              ? SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: c.onTertiaryContainer),
                )
              : Text(label),
        );

    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.page, 0, AppSpacing.page, AppSpacing.sm),
      child: Semantics(
        container: true,
        child: Container(
          padding: const EdgeInsets.only(left: 14, top: 6, right: 4, bottom: 2),
          decoration: BoxDecoration(
            color: c.tertiaryContainer,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(Icons.mark_email_unread_outlined,
                      size: 20, color: c.onTertiaryContainer),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(s.authVerifyBanner,
                        style: text.bodyMedium
                            ?.copyWith(color: c.onTertiaryContainer)),
                  ),
                  IconButton(
                    onPressed: auth.dismissVerifyBanner,
                    tooltip: s.authDismiss,
                    icon: const Icon(Icons.close, size: 20),
                    color: c.onTertiaryContainer,
                  ),
                ],
              ),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: AppSpacing.xs,
                children: [
                  action(s.authResend, resending, () => _resend(context)),
                  action(s.authIveVerified, checking, () => _check(context)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
