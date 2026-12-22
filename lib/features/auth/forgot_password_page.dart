import 'package:flutter/material.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/data/repositories/auth_repository.dart';
import 'package:kltheguide/features/auth/auth_flow.dart';
import 'package:kltheguide/features/auth/auth_validators.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';
import 'package:kltheguide/features/auth/create_account_page.dart';
import 'package:kltheguide/features/auth/forgot_password_view_model.dart';
import 'package:kltheguide/features/auth/widgets/auth_widgets.dart';
import 'package:kltheguide/generated/l10n.dart';
import 'package:provider/provider.dart';

/// Forgot password (design: docs/design/auth/25_forgot_password.html):
/// email -> Send reset link -> "Check your inbox" on the same screen, with
/// "Back to sign in" and "Resend link" (after two minutes). The link opens
/// a page on the website; there is no in-app reset screen.
///
/// The backend never reveals whether an email is registered, so the
/// success text only says a link was sent *if* an account exists, and
/// offers "Create an account" for people who have none.
class ForgotPasswordPage extends StatelessWidget {
  const ForgotPasswordPage({super.key, required this.flow, this.initialEmail});

  final AuthFlow flow;
  final String? initialEmail;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) =>
          ForgotPasswordViewModel(context.read<AuthRepository>()),
      child: _ForgotPasswordView(flow: flow, initialEmail: initialEmail),
    );
  }
}

class _ForgotPasswordView extends StatefulWidget {
  const _ForgotPasswordView({required this.flow, this.initialEmail});

  final AuthFlow flow;
  final String? initialEmail;

  @override
  State<_ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<_ForgotPasswordView> {
  late final _email = TextEditingController(text: widget.initialEmail);
  bool _submitted = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  String? _emailError(S s) =>
      _submitted && !AuthValidators.isValidEmail(_email.text)
          ? s.authEmailInvalid
          : null;

  Future<void> _send() async {
    setState(() => _submitted = true);
    if (_emailError(S.of(context)) != null) return;
    FocusScope.of(context).unfocus();
    await context.read<ForgotPasswordViewModel>().send(_email.text);
  }

  Future<void> _resend() async {
    final messenger = ScaffoldMessenger.of(context);
    final s = S.of(context);
    final ok = await context.read<ForgotPasswordViewModel>().resend();
    if (ok) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(s.authLinkResent)));
    }
  }

  /// Replaces this screen, so Back from Create account returns to
  /// Sign in with email.
  void _createAccount(String email) => replaceAuthRoute(
        context,
        AuthRoutes.createAccount,
        CreateAccountPage(flow: widget.flow, initialEmail: email),
      );

  static String _mmss(Duration d) {
    final seconds = (d.inMilliseconds / 1000).ceil();
    return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final vm = context.watch<ForgotPasswordViewModel>();
    final failure = vm.isSending ? null : vm.failure;
    const gap = SizedBox(height: AppSpacing.xl);

    return AuthScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AuthBackButton(),
          const SizedBox(height: AppSpacing.section),
          if (!vm.sent) ...[
            AuthHeading(title: s.authResetTitle, subtitle: s.authResetSubtitle),
            if (failure != null) ...[
              gap,
              AuthErrorBanner(message: authFailureText(s, failure)),
            ],
            gap,
            AuthFormCard(children: [
              AuthTextField(
                label: s.authEmail,
                hint: 'you@example.com',
                controller: _email,
                enabled: !vm.isSending,
                error: _emailError(s),
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.send,
                autofillHints: const [AutofillHints.email],
                maxLength: AuthValidators.maxEmailLength,
                onChanged: (_) {
                  if (_submitted) setState(() {});
                },
                onSubmitted: (_) => _send(),
              ),
              AuthPrimaryButton(
                label: s.authSendResetLink,
                loadingLabel: s.authSending,
                isLoading: vm.isSending,
                onPressed: _send,
              ),
            ]),
          ] else
            _SentView(
              email: vm.email,
              failure: failure,
              resendLabel: vm.canResend || vm.isSending
                  ? s.authResendLink
                  : s.authResendLinkIn(_mmss(vm.resendRemaining)),
              isResending: vm.isSending,
              onResend: vm.canResend ? _resend : null,
              onCreateAccount: () => _createAccount(vm.email),
            ),
        ],
      ),
    );
  }
}

class _SentView extends StatelessWidget {
  const _SentView({
    required this.email,
    required this.failure,
    required this.resendLabel,
    required this.isResending,
    required this.onResend,
    required this.onCreateAccount,
  });

  final String email;
  final AuthFailure? failure;
  final String resendLabel;
  final bool isResending;
  final VoidCallback? onResend;
  final VoidCallback onCreateAccount;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    final failure = this.failure;

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.section * 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                  color: c.primaryContainer, shape: BoxShape.circle),
              child: Icon(Icons.mark_email_read_outlined,
                  size: 32, color: c.onPrimaryContainer),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Semantics(
            header: true,
            liveRegion: true,
            child: Text(s.authCheckInbox,
                textAlign: TextAlign.center,
                style: text.headlineLarge?.copyWith(color: c.onSurface)),
          ),
          const SizedBox(height: 6),
          Text(s.authResetSentTo(email),
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: c.onSurfaceVariant)),
          if (failure != null) ...[
            const SizedBox(height: AppSpacing.lg),
            AuthErrorBanner(message: authFailureText(s, failure)),
          ],
          const SizedBox(height: AppSpacing.section),
          AuthPrimaryButton(
            label: s.authBackToSignIn,
            onPressed: () => Navigator.of(context).pop(),
          ),
          const SizedBox(height: AppSpacing.sm),
          AuthTextLink(
            label: resendLabel,
            onPressed: isResending ? null : onResend,
            color: c.secondary,
            small: true,
          ),
          AuthTextLink(
            label: s.authResetCreateAccount,
            onPressed: onCreateAccount,
            small: true,
          ),
        ],
      ),
    );
  }
}
