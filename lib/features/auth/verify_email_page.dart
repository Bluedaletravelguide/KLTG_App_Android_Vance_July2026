import 'package:flutter/material.dart';
import 'package:kltheguide/core/config/brand_config.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/data/services/mail_app_service.dart';
import 'package:kltheguide/features/auth/auth_flow.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';
import 'package:kltheguide/features/auth/verify_email_view_model.dart';
import 'package:kltheguide/features/auth/widgets/auth_widgets.dart';
import 'package:kltheguide/generated/l10n.dart';
import 'package:provider/provider.dart';

/// "Verify your email", shown after an email sign-up and before Welcome
/// (Google and Apple sign-ups skip it). Styled like the "Check your inbox"
/// state of Forgot password (docs/design/auth/25_forgot_password.html).
///
/// Verified (button, app resume or resend) -> Welcome. "Skip for now" (and
/// Back) -> Home, where the verify banner stays as a reminder.
class VerifyEmailPage extends StatelessWidget {
  const VerifyEmailPage({super.key, required this.flow});

  final AuthFlow flow;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => VerifyEmailViewModel(
        context.read<AuthViewModel>(),
        Provider.of<MailAppService?>(context, listen: false) ??
            const MailAppService(),
      ),
      child: _VerifyEmailView(flow: flow),
    );
  }
}

class _VerifyEmailView extends StatefulWidget {
  const _VerifyEmailView({required this.flow});

  final AuthFlow flow;

  @override
  State<_VerifyEmailView> createState() => _VerifyEmailViewState();
}

class _VerifyEmailViewState extends State<_VerifyEmailView> {
  late final VerifyEmailViewModel _vm = context.read<VerifyEmailViewModel>();
  late final AppLifecycleListener _lifecycle;
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    _vm.addListener(_onChanged);
    _lifecycle = AppLifecycleListener(onResume: _vm.onAppResumed);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _vm.removeListener(_onChanged);
    super.dispose();
  }

  /// Leaves the screen once the address is verified or the user is signed
  /// out.
  void _onChanged() {
    if (_leaving || !mounted) return;
    if (_vm.verified) {
      _leaving = true;
      showWelcome(context, widget.flow, replace: true);
    } else if (_vm.signedOut) {
      _leaving = true;
      Navigator.of(context).pop();
    }
  }

  void _skip() {
    if (_leaving) return;
    _leaving = true;
    Navigator.of(context).pop();
    widget.flow.goHome();
  }

  Future<void> _resend() async {
    final s = S.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final (outcome, message) = await _vm.resend();
    final text = switch (outcome) {
      ResendVerifyOutcome.sent => s.authVerifySent,
      // Moves on to Welcome; no message needed.
      ResendVerifyOutcome.alreadyVerified => null,
      ResendVerifyOutcome.tooSoon ||
      ResendVerifyOutcome.failed =>
        message ?? s.authOffline,
    };
    if (text == null || !mounted) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  static String _mmss(Duration d) {
    final seconds = (d.inMilliseconds / 1000).ceil();
    return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    final vm = context.watch<VerifyEmailViewModel>();
    final error = vm.isChecking ? null : vm.errorMessage;

    final verifiedButton = vm.canOpenMailApp
        ? _OutlinedPillButton(
            label: s.authIveVerified,
            loadingLabel: s.authChecking,
            isLoading: vm.isChecking,
            onPressed: vm.checkVerified,
          )
        : AuthPrimaryButton(
            label: s.authIveVerified,
            loadingLabel: s.authChecking,
            isLoading: vm.isChecking,
            onPressed: vm.checkVerified,
          );

    return PopScope(
      // Back does what "Skip for now" does.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _skip();
      },
      child: AuthScaffold(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: AppSpacing.section),
            Center(
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                    color: c.primaryContainer, shape: BoxShape.circle),
                child: Icon(Icons.mail_outline,
                    size: 32, color: c.onPrimaryContainer),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Semantics(
              header: true,
              child: Text(s.authVerifyTitle,
                  textAlign: TextAlign.center,
                  style: text.headlineLarge?.copyWith(color: c.onSurface)),
            ),
            const SizedBox(height: 6),
            Text(s.authVerifyBody(vm.email),
                textAlign: TextAlign.center,
                style: text.bodyMedium?.copyWith(color: c.onSurfaceVariant)),
            if (error != null) ...[
              const SizedBox(height: AppSpacing.lg),
              AuthErrorBanner(message: error),
            ],
            const SizedBox(height: AppSpacing.section),
            if (vm.canOpenMailApp) ...[
              AuthPrimaryButton(
                label: s.authOpenEmailApp,
                trailingIcon: Icons.open_in_new,
                onPressed: vm.openMailApp,
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            verifiedButton,
            if (vm.notVerifiedYet && !vm.isChecking) ...[
              const SizedBox(height: AppSpacing.md),
              Semantics(
                liveRegion: true,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: Icon(Icons.info_outline,
                          size: 18, color: c.onSurfaceVariant),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(s.authNotVerifiedYet,
                          style: text.bodyMedium
                              ?.copyWith(color: c.onSurfaceVariant)),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            AuthTextLink(
              label: vm.canResend || vm.isResending
                  ? s.authResendEmail
                  : s.authResendEmailIn(_mmss(vm.resendRemaining)),
              onPressed: vm.canResend ? _resend : null,
              color: c.secondary,
              small: true,
            ),
            AuthTextLink(
              label: s.authSkipForNow,
              onPressed: _skip,
              color: c.onSurfaceVariant,
              small: true,
            ),
          ],
        ),
      ),
    );
  }
}

/// Navy outlined pill, the secondary partner of [AuthPrimaryButton].
class _OutlinedPillButton extends StatelessWidget {
  const _OutlinedPillButton({
    required this.label,
    required this.loadingLabel,
    required this.isLoading,
    required this.onPressed,
  });

  final String label;
  final String loadingLabel;
  final bool isLoading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final ink = c.brightness == Brightness.dark ? c.primary : BrandConfig.navy;
    return OutlinedButton(
      onPressed: isLoading ? null : onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: ink,
        disabledForegroundColor: isLoading ? ink : null,
        side: BorderSide(color: ink, width: 1.5),
        minimumSize: const Size.fromHeight(48),
        shape: const StadiumBorder(),
        textStyle: AppTextStyles.textTheme.labelLarge,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isLoading) ...[
            SizedBox.square(
              dimension: 16,
              child: CircularProgressIndicator(strokeWidth: 2, color: ink),
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
          Flexible(
            child: Text(isLoading ? loadingLabel : label,
                textAlign: TextAlign.center),
          ),
        ],
      ),
    );
  }
}
