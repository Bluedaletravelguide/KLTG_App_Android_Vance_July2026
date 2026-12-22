import 'package:flutter/material.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';
import 'package:kltheguide/features/auth/sign_in_page.dart';
import 'package:kltheguide/features/auth/verify_email_page.dart';
import 'package:kltheguide/features/auth/welcome_page.dart';
import 'package:kltheguide/features/shell/shell_tab.dart';
import 'package:kltheguide/features/shell/shell_view_model.dart';
import 'package:provider/provider.dart';

/// Route names of the auth screens. All but [verifyEmail] and [welcome]
/// start with [prefix], so a finished sign-in can close them all at once.
abstract final class AuthRoutes {
  static const prefix = '/auth/';
  static const signIn = '/auth/sign-in';
  static const createAccount = '/auth/create-account';
  static const emailSignIn = '/auth/email-sign-in';
  static const forgotPassword = '/auth/forgot-password';
  static const verifyEmail = '/verify-email';
  static const welcome = '/welcome';
}

/// Carries what the auth screens need from the page that opened them.
/// The screens are pushed on the root navigator, above the shell's
/// providers, so the shell's "go to Home" is captured here.
class AuthFlow {
  const AuthFlow({VoidCallback? onGoHome}) : _onGoHome = onGoHome;

  final VoidCallback? _onGoHome;

  /// Switches the shell to the Home tab (no-op outside the shell).
  void goHome() => _onGoHome?.call();
}

/// Opens the Sign In screen (design 03). Every "sign in" entry point uses
/// this: guest Home cards, locked items and the Profile guest card.
Future<void> showSignIn(BuildContext context) {
  final shell = Provider.of<ShellViewModel?>(context, listen: false);
  final flow = AuthFlow(onGoHome: shell == null
      ? null
      : () => shell.switchTo(ShellTab.home));
  context.read<AuthViewModel>().clearError();
  return pushAuthRoute(context, AuthRoutes.signIn, SignInPage(flow: flow));
}

/// Pushes an auth screen on the root navigator (above the bottom bar).
Future<T?> pushAuthRoute<T>(BuildContext context, String name, Widget page) =>
    Navigator.of(context, rootNavigator: true).push<T>(MaterialPageRoute(
      settings: RouteSettings(name: name),
      builder: (_) => page,
    ));

/// Swaps the current auth screen for another one (Create account <->
/// Sign in with email), so Back still leads to the Sign In screen.
Future<void> replaceAuthRoute(BuildContext context, String name, Widget page) {
  context.read<AuthViewModel>().clearError();
  return Navigator.of(context).pushReplacement(MaterialPageRoute(
    settings: RouteSettings(name: name),
    builder: (_) => page,
  ));
}

/// Call after a successful sign-in or sign-up: closes every auth screen,
/// back to where the user started, then shows "Verify your email" after
/// an email sign-up (it leads on to Welcome), or Welcome if the account
/// was just created another way.
void finishAuth(BuildContext context, AuthFlow flow) {
  final navigator = Navigator.of(context, rootNavigator: true);
  final auth = context.read<AuthViewModel>();
  final isNew = auth.takePendingWelcome();
  final mustVerify = auth.takePendingEmailVerification();
  navigator.popUntil(
      (route) => !(route.settings.name?.startsWith(AuthRoutes.prefix) ?? false));
  if (mustVerify) {
    navigator.push(MaterialPageRoute(
      settings: const RouteSettings(name: AuthRoutes.verifyEmail),
      builder: (_) => VerifyEmailPage(flow: flow),
    ));
  } else if (isNew) {
    navigator.push(_welcomeRoute(flow));
  }
}

/// Shows Welcome on the root navigator; with [replace], in place of the
/// current screen ("Verify your email").
void showWelcome(BuildContext context, AuthFlow flow, {bool replace = false}) {
  final navigator = Navigator.of(context, rootNavigator: true);
  replace
      ? navigator.pushReplacement(_welcomeRoute(flow))
      : navigator.push(_welcomeRoute(flow));
}

MaterialPageRoute<void> _welcomeRoute(AuthFlow flow) => MaterialPageRoute(
      settings: const RouteSettings(name: AuthRoutes.welcome),
      builder: (_) => WelcomePage(flow: flow),
    );
