import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/features/auth/auth_flow.dart';
import 'package:kltheguide/features/auth/auth_validators.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';
import 'package:kltheguide/features/auth/create_account_page.dart';
import 'package:kltheguide/features/auth/forgot_password_page.dart';
import 'package:kltheguide/features/auth/google_sign_in_button.dart';
import 'package:kltheguide/features/auth/widgets/auth_widgets.dart';
import 'package:kltheguide/generated/l10n.dart';
import 'package:provider/provider.dart';

enum _Action { email, google }

/// Sign in with email (design: docs/design/auth/24_sign_in_email.html).
///
/// HTTP 401 shows "Incorrect email or password."; for an account that
/// only has Google sign-in the banner says so and offers Continue with
/// Google.
class EmailSignInPage extends StatefulWidget {
  const EmailSignInPage({super.key, required this.flow, this.initialEmail});

  final AuthFlow flow;
  final String? initialEmail;

  @override
  State<EmailSignInPage> createState() => _EmailSignInPageState();
}

class _EmailSignInPageState extends State<EmailSignInPage> {
  late final _email = TextEditingController(text: widget.initialEmail);
  final _password = TextEditingController();
  bool _obscure = true;
  bool _submitted = false;
  _Action? _action;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  String? _emailError(S s) =>
      _submitted && !AuthValidators.isValidEmail(_email.text)
          ? s.authEmailInvalid
          : null;

  String? _passwordError(S s) =>
      _submitted && _password.text.isEmpty ? s.authPasswordRequired : null;

  Future<void> _signIn() async {
    final s = S.of(context);
    setState(() => _submitted = true);
    if (_emailError(s) != null || _passwordError(s) != null) return;
    FocusScope.of(context).unfocus();
    final auth = context.read<AuthViewModel>();
    setState(() => _action = _Action.email);
    await auth.login(email: _email.text, password: _password.text);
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

  void _forgot() {
    context.read<AuthViewModel>().clearError();
    setState(() => _action = null);
    pushAuthRoute(
      context,
      AuthRoutes.forgotPassword,
      ForgotPasswordPage(flow: widget.flow, initialEmail: _email.text.trim()),
    );
  }

  void _create() => replaceAuthRoute(
        context,
        AuthRoutes.createAccount,
        CreateAccountPage(flow: widget.flow, initialEmail: _email.text.trim()),
      );

  void _onEdited(String _) {
    if (_submitted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.tokenColors;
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
          AuthHeading(
            title: s.authWelcomeBackTitle,
            subtitle: s.authWelcomeBackSubtitle,
          ),
          if (failure != null) ...[
            gap,
            AuthErrorBanner(
              message: authFailureText(s, failure),
              actions: [
                if (failure.kind == AuthFailureKind.usesGoogle)
                  SizedBox(
                    width: double.infinity,
                    child: GoogleSignInButton(
                      onPressed: _google,
                      isLoading: false,
                      style: GoogleButtonStyle.outlined,
                    ),
                  ),
              ],
            ),
          ],
          gap,
          AutofillGroup(
            child: AuthFormCard(children: [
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AuthTextField(
                    label: s.authPassword,
                    hint: s.authPasswordHint,
                    controller: _password,
                    enabled: !busy,
                    obscure: _obscure,
                    error: _passwordError(s),
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.password],
                    maxLength: AuthValidators.maxPasswordBytes,
                    onChanged: _onEdited,
                    onSubmitted: (_) => _signIn(),
                    suffix: PasswordVisibilityButton(
                      obscured: _obscure,
                      onToggle: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: AuthTextLink(
                      label: s.authForgotPassword,
                      onPressed: busy ? null : _forgot,
                      color: c.secondary,
                      small: true,
                    ),
                  ),
                ],
              ),
              AuthPrimaryButton(
                label: s.authSignIn,
                loadingLabel: s.authSigningIn,
                isLoading: busy && _action == _Action.email,
                onPressed: busy ? null : _signIn,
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
            label: s.authNewHere,
            onPressed: busy ? null : _create,
          ),
        ],
      ),
    );
  }
}
