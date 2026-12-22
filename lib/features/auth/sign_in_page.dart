import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kltheguide/core/config/brand_config.dart';
import 'package:kltheguide/core/theme/app_colors.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/core/widgets/skyline_background.dart';
import 'package:kltheguide/features/auth/auth_flow.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';
import 'package:kltheguide/features/auth/create_account_page.dart';
import 'package:kltheguide/features/auth/google_sign_in_button.dart';
import 'package:kltheguide/features/auth/widgets/auth_widgets.dart';
import 'package:kltheguide/generated/l10n.dart';
import 'package:provider/provider.dart';

/// Sign In (design: docs/design/auth/03_sign_in.html): hero, what members
/// get, Google / Apple (iOS) / email, "Explore as guest" and the legal
/// line.
///
/// Benefits are only what is true today: stamps and the quiz carry a
/// "Coming soon" chip; no points, no fake member counts.
class SignInPage extends StatefulWidget {
  const SignInPage({super.key, required this.flow});

  final AuthFlow flow;

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  /// Errors only for a sign-in started on this screen.
  bool _tried = false;

  Future<void> _social(Future<void> Function(AuthViewModel) signIn) async {
    final auth = context.read<AuthViewModel>();
    setState(() => _tried = true);
    await signIn(auth);
    if (mounted && auth.isAuthenticated) finishAuth(context, widget.flow);
  }

  void _email() {
    context.read<AuthViewModel>().clearError();
    pushAuthRoute(context, AuthRoutes.createAccount,
        CreateAccountPage(flow: widget.flow));
  }

  void _guest() {
    context.read<AuthViewModel>().continueAsGuest();
    Navigator.of(context).pop();
    widget.flow.goHome();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.tokenColors;
    final auth = context.watch<AuthViewModel>();
    final failure = _tried && !auth.isLoading ? auth.failure : null;
    final busy = auth.isLoading;
    const gap = SizedBox(height: AppSpacing.md);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Light icons over the navy hero.
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: c.surface,
        body: ListView(
          padding: EdgeInsets.only(
              bottom: MediaQuery.paddingOf(context).bottom + AppSpacing.section),
          children: [
            const _Hero(),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.page),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: AppSpacing.xl),
                      const _Benefits(),
                      const SizedBox(height: AppSpacing.xl),
                      if (failure != null) ...[
                        AuthErrorBanner(message: authFailureText(s, failure)),
                        gap,
                      ],
                      GoogleSignInButton(
                        onPressed: () => _social((a) => a.loginWithGoogle()),
                        isLoading: busy,
                        style: GoogleButtonStyle.outlined,
                      ),
                      if (auth.canLoginWithApple) ...[
                        gap,
                        _AppleButton(
                          onPressed: busy
                              ? null
                              : () => _social((a) => a.loginWithApple()),
                        ),
                      ],
                      gap,
                      OutlinedButton.icon(
                        onPressed: busy ? null : _email,
                        icon: const Icon(Icons.mail_outline, size: 18),
                        label: Text(s.authContinueWithEmail),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: c.onSurface,
                          side: BorderSide(color: c.outlineVariant),
                          minimumSize: const Size.fromHeight(AppSpacing.minTouch),
                          shape: const StadiumBorder(),
                          textStyle: AppTextStyles.textTheme.labelLarge,
                        ),
                      ),
                      gap,
                      AuthTextLink(
                        label: s.authExploreAsGuest,
                        onPressed: busy ? null : _guest,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      const AuthLegalText(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final text = AppTextStyles.textTheme;
    final top = MediaQuery.paddingOf(context).top;

    return ClipRRect(
      borderRadius:
          const BorderRadius.vertical(bottom: Radius.circular(AppRadius.xxl)),
      child: SizedBox(
        height: 256 + top,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const SkylineBackground(opacity: 0.35, heightFactor: 0.75),
            // Design: from-brand-navy/90 via-brand-navy/40 to-transparent.
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    BrandConfig.navy.withValues(alpha: 0.9),
                    BrandConfig.navy.withValues(alpha: 0.4),
                    BrandConfig.navy.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
            Positioned(
              left: AppSpacing.xl,
              right: AppSpacing.xl,
              bottom: AppSpacing.xl,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                    decoration: BoxDecoration(
                      color: BrandConfig.orange,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    child: Text(s.authFreeMembership,
                        style: text.labelMedium
                            ?.copyWith(color: BrandConfig.onOrange)),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Semantics(
                    header: true,
                    child: Text(s.authSignInTitle(BrandConfig.appName),
                        style: text.headlineLarge
                            ?.copyWith(color: BrandConfig.onNavy)),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(s.authSignInSubtitle(BrandConfig.cityShortName),
                      style: text.bodyMedium
                          ?.copyWith(color: AppColors.light.primaryContainer)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Benefits extends StatelessWidget {
  const _Benefits();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.tokenColors;
    final extra = context.tokenExtraColors;
    const city = BrandConfig.cityShortName;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: authCardColor(c),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        children: [
          _Benefit(
            icon: Icons.approval,
            background: c.secondaryContainer,
            foreground: c.onSecondaryContainer,
            title: s.authBenefitStampsTitle,
            body: s.authBenefitStampsBody(city),
            comingSoon: true,
          ),
          const SizedBox(height: 14),
          _Benefit(
            icon: Icons.quiz_outlined,
            background: c.primaryContainer,
            foreground: c.onPrimaryContainer,
            title: s.authBenefitQuizTitle(city),
            body: s.authBenefitQuizBody(city),
            comingSoon: true,
          ),
          const SizedBox(height: 14),
          _Benefit(
            icon: Icons.mail_outline,
            background: extra.successContainer,
            foreground: extra.onSuccessContainer,
            title: s.authBenefitNewsTitle(city),
            body: s.authBenefitNewsBody,
          ),
        ],
      ),
    );
  }
}

class _Benefit extends StatelessWidget {
  const _Benefit({
    required this.icon,
    required this.background,
    required this.foreground,
    required this.title,
    required this.body,
    this.comingSoon = false,
  });

  final IconData icon;
  final Color background;
  final Color foreground;
  final String title;
  final String body;
  final bool comingSoon;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    return MergeSemantics(
      child: Row(
        children: [
          Container(
            width: AppSpacing.minTouch,
            height: AppSpacing.minTouch,
            decoration: BoxDecoration(color: background, shape: BoxShape.circle),
            child: Icon(icon, size: 20, color: foreground),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(title,
                        style: text.titleMedium?.copyWith(color: c.onSurface)),
                    if (comingSoon) const ComingSoonChip(),
                  ],
                ),
                Text(body,
                    style:
                        text.bodyMedium?.copyWith(color: c.onSurfaceVariant)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "Sign in with Apple" (design: inverse surface pill). iOS only.
class _AppleButton extends StatelessWidget {
  const _AppleButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    return FilledButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.apple, size: 20),
      label: Text(S.of(context).authSignInWithApple),
      style: FilledButton.styleFrom(
        backgroundColor: c.inverseSurface,
        foregroundColor: c.onInverseSurface,
        minimumSize: const Size.fromHeight(48),
        shape: const StadiumBorder(),
        textStyle: AppTextStyles.textTheme.labelLarge,
      ),
    );
  }
}
