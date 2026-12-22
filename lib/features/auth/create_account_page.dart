import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/features/auth/auth_flow.dart';
import 'package:kltheguide/features/auth/auth_validators.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';
import 'package:kltheguide/features/auth/email_sign_in_page.dart';
import 'package:kltheguide/features/auth/google_sign_in_button.dart';
import 'package:kltheguide/features/auth/widgets/auth_widgets.dart';
import 'package:kltheguide/generated/l10n.dart';
import 'package:provider/provider.dart';

/// Which button started the running request, so only it shows a spinner.
enum _Action { email, google }

/// Create account with email (design:
/// docs/design/auth/23_create_account_email.html): name, email, password
/// (8–72), Create account, Continue with Google, link to Sign in.
///
/// HTTP 409 (email already registered) shows a banner with a "Sign in"
/// action that opens email sign-in with the email filled in.
class CreateAccountPage extends StatefulWidget {
  const CreateAccountPage({super.key, required this.flow, this.initialEmail});

  final AuthFlow flow;
  final String? initialEmail;

  @override
  State<CreateAccountPage> createState() => _CreateAccountPageState();
}

class _CreateAccountPageState extends State<CreateAccountPage> {
  final _name = TextEditingController();
  late final _email = TextEditingController(text: widget.initialEmail);
  final _password = TextEditingController();
  bool _obscure = true;

  /// Field errors show after the first submit, then update as you type.
  bool _submitted = false;
  _Action? _action;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  String? _nameError(S s) =>
      _submitted && _name.text.trim().isEmpty ? s.authNameRequired : null;

  String? _emailError(S s) =>
      _submitted && !AuthValidators.isValidEmail(_email.text)
          ? s.authEmailInvalid
          : null;

  String? _passwordError(S s) {
    if (!_submitted) return null;
    return switch (AuthValidators.checkNewPassword(_password.text)) {
      null => null,
      PasswordProblem.empty || PasswordProblem.tooShort => s.authPasswordTooShort,
      PasswordProblem.tooLong => s.authPasswordTooLong,
    };
  }

  Future<void> _create() async {
    final s = S.of(context);
    setState(() => _submitted = true);
    if (_nameError(s) != null ||
        _emailError(s) != null ||
        _passwordError(s) != null) {
      return;
    }
    FocusScope.of(context).unfocus();
    final auth = context.read<AuthViewModel>();
    setState(() => _action = _Action.email);
    await auth.register(
      email: _email.text,
      password: _password.text,
      displayName: _name.text,
    );
    if (!mounted) return;
    if (auth.isAuthenticated) {
      TextInput.finishAutofillContext();
      finishAuth(context, widget.flow);
    }
  }

  Future<void> _google() async {
    final auth = context.read<AuthViewModel>();
    setState(() => _action = _Action.google);
    await auth.loginWithGoogle();
    if (mounted && auth.isAuthenticated) finishAuth(context, widget.flow);
  }

  void _signIn() => replaceAuthRoute(
        context,
        AuthRoutes.emailSignIn,
        EmailSignInPage(flow: widget.flow, initialEmail: _email.text.trim()),
      );

  void _onEdited(String _) {
    if (_submitted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final auth = context.watch<AuthViewModel>();
    final busy = auth.isLoading;
    final failure = _action != null && !busy ? auth.failure : null;
    const gap = SizedBox(height: AppSpacing.xl);

    return AuthScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AuthBackButton(),
          gap,
          AuthHeading(title: s.authCreateTitle, subtitle: s.authCreateSubtitle),
          if (failure != null) ...[
            gap,
            AuthErrorBanner(
              message: authFailureText(s, failure),
              actions: [
                if (failure.kind == AuthFailureKind.emailTaken)
                  AuthBannerAction(label: s.authSignIn, onPressed: _signIn),
              ],
            ),
          ],
          gap,
          AutofillGroup(
            child: AuthFormCard(children: [
              AuthTextField(
                label: s.authFullName,
                hint: s.authFullNameHint,
                controller: _name,
                enabled: !busy,
                error: _nameError(s),
                textCapitalization: TextCapitalization.words,
                autofillHints: const [AutofillHints.name],
                maxLength: 100,
                onChanged: _onEdited,
              ),
              AuthTextField(
                label: s.authEmail,
                hint: 'you@example.com',
                controller: _email,
                enabled: !busy,
                error: _emailError(s),
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                maxLength: AuthValidators.maxEmailLength,
                onChanged: _onEdited,
              ),
              AuthTextField(
                label: s.authPassword,
                hint: s.authCreatePasswordHint,
                controller: _password,
                enabled: !busy,
                obscure: _obscure,
                helper: s.authPasswordRule,
                error: _passwordError(s),
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                maxLength: AuthValidators.maxPasswordBytes,
                onChanged: _onEdited,
                onSubmitted: (_) => _create(),
                suffix: PasswordVisibilityButton(
                  obscured: _obscure,
                  onToggle: () => setState(() => _obscure = !_obscure),
                ),
              ),
              AuthPrimaryButton(
                label: s.authCreateAccount,
                loadingLabel: s.authCreatingAccount,
                isLoading: busy && _action == _Action.email,
                onPressed: busy ? null : _create,
              ),
            ]),
          ),
          gap,
          const AuthOrDivider(),
          gap,
          GoogleSignInButton(
            onPressed: busy ? () {} : _google,
            isLoading: busy && _action == _Action.google,
            style: GoogleButtonStyle.outlined,
          ),
          const SizedBox(height: AppSpacing.xl),
          AuthTextLink(
            label: s.authHaveAccount,
            onPressed: busy ? null : _signIn,
          ),
          const SizedBox(height: AppSpacing.sm),
          const AuthLegalText(),
        ],
      ),
    );
  }
}
