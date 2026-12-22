import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kltheguide/core/config/brand_config.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';
import 'package:kltheguide/generated/l10n.dart';
import 'package:kltheguide/services/url_service.dart';

/// Shared building blocks of the auth screens (designs:
/// docs/design/auth/23, 24, 25): back button, form card, labelled fields,
/// error banner, primary button with a loading state, "or" divider and the
/// legal line.

/// Page background: surface, with dark status bar icons in light mode.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({super.key, required this.child, this.showBack = true});

  final Widget child;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: c.brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: c.surface,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.page, vertical: AppSpacing.xl),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 2 * AppSpacing.xl),
                child: Center(
                  child: ConstrainedBox(
                    // Design: max-w-sm.
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Round back button (design: 44px, card surface, soft shadow).
class AuthBackButton extends StatelessWidget {
  const AuthBackButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Semantics(
        button: true,
        label: S.of(context).authBack,
        excludeSemantics: true,
        child: Container(
          width: AppSpacing.minTouch,
          height: AppSpacing.minTouch,
          decoration: BoxDecoration(
            color: authCardColor(c),
            shape: BoxShape.circle,
            boxShadow: AppShadows.card,
          ),
          child: Material(
            type: MaterialType.transparency,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onPressed ?? () => Navigator.of(context).maybePop(),
              child: Icon(Icons.arrow_back, size: 20, color: c.onSurface),
            ),
          ),
        ),
      ),
    );
  }
}

/// Card colour: surface-container-lowest (light) / -low (dark).
Color authCardColor(ColorScheme c) => c.brightness == Brightness.dark
    ? c.surfaceContainerLow
    : c.surfaceContainerLowest;

/// Title and subtitle at the top of a form screen.
class AuthHeading extends StatelessWidget {
  const AuthHeading({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(title,
              style: text.headlineLarge?.copyWith(color: c.onSurface)),
        ),
        const SizedBox(height: 6),
        Text(subtitle,
            style: text.bodyMedium?.copyWith(color: c.onSurfaceVariant)),
      ],
    );
  }
}

/// The white card holding a form.
class AuthFormCard extends StatelessWidget {
  const AuthFormCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: authCardColor(c),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.lg),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// A labelled text field (design: label above, 48px field, helper or
/// error text below).
class AuthTextField extends StatelessWidget {
  const AuthTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.helper,
    this.error,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.autofillHints,
    this.obscure = false,
    this.suffix,
    this.onSubmitted,
    this.onChanged,
    this.enabled = true,
    this.textCapitalization = TextCapitalization.none,
    this.maxLength,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final String? helper;
  final String? error;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final Iterable<String>? autofillHints;
  final bool obscure;
  final Widget? suffix;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final bool enabled;
  final TextCapitalization textCapitalization;
  final int? maxLength;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    final hasError = error != null;
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: color, width: width),
        );
    final note = error ?? helper;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: text.labelLarge?.copyWith(color: c.onSurface)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          enabled: enabled,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          autofillHints: autofillHints,
          obscureText: obscure,
          autocorrect: !obscure && keyboardType != TextInputType.emailAddress,
          enableSuggestions: !obscure,
          textCapitalization: textCapitalization,
          onSubmitted: onSubmitted,
          onChanged: onChanged,
          maxLength: maxLength,
          style: text.bodyMedium?.copyWith(color: c.onSurface),
          decoration: InputDecoration(
            isDense: true,
            counterText: '',
            hintText: hint,
            hintStyle: text.bodyMedium?.copyWith(color: c.onSurfaceVariant),
            filled: true,
            fillColor: c.surface,
            constraints: const BoxConstraints(minHeight: 48),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            suffixIcon: suffix,
            border: border(hasError ? c.error : c.outlineVariant),
            enabledBorder: border(hasError ? c.error : c.outlineVariant),
            disabledBorder: border(c.outlineVariant),
            focusedBorder: border(hasError ? c.error : c.primary, 2),
          ),
        ),
        if (note != null) ...[
          const SizedBox(height: 6),
          Semantics(
            liveRegion: hasError,
            child: Text(
              note,
              style: text.labelMedium?.copyWith(
                  color: hasError ? c.error : c.onSurfaceVariant),
            ),
          ),
        ],
      ],
    );
  }
}

/// Show/hide toggle for a password field.
class PasswordVisibilityButton extends StatelessWidget {
  const PasswordVisibilityButton({
    super.key,
    required this.obscured,
    required this.onToggle,
  });

  final bool obscured;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return IconButton(
      onPressed: onToggle,
      tooltip: obscured ? s.authShowPassword : s.authHidePassword,
      icon: Icon(obscured ? Icons.visibility : Icons.visibility_off, size: 20),
      color: context.tokenColors.onSurfaceVariant,
    );
  }
}

/// Error banner (design: error-container, error icon, message, optional
/// action).
class AuthErrorBanner extends StatelessWidget {
  const AuthErrorBanner({super.key, required this.message, this.actions = const []});

  final String message;

  /// Buttons under the message, e.g. "Sign in" or Continue with Google.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: c.errorContainer,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Icon(Icons.error_outline,
                      size: 20, color: c.onErrorContainer),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(message,
                      style: text.bodyMedium
                          ?.copyWith(color: c.onErrorContainer)),
                ),
              ],
            ),
            if (actions.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                alignment: WrapAlignment.end,
                children: actions,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A text action inside [AuthErrorBanner].
class AuthBannerAction extends StatelessWidget {
  const AuthBannerAction({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: c.onErrorContainer,
        minimumSize: const Size(64, AppSpacing.minTouch),
        textStyle: AppTextStyles.textTheme.labelLarge
            ?.copyWith(decoration: TextDecoration.underline),
      ),
      child: Text(label),
    );
  }
}

/// Navy pill button (design: button-primary). While [isLoading], shows a
/// spinner with [loadingLabel] and ignores taps.
class AuthPrimaryButton extends StatelessWidget {
  const AuthPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.loadingLabel,
    this.trailingIcon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final String? loadingLabel;
  final IconData? trailingIcon;

  @override
  Widget build(BuildContext context) {
    final text = AppTextStyles.textTheme;
    return FilledButton(
      onPressed: isLoading ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: BrandConfig.navy,
        foregroundColor: BrandConfig.onNavy,
        // Keep the navy look while loading.
        disabledBackgroundColor:
            isLoading ? BrandConfig.navy : null,
        disabledForegroundColor:
            isLoading ? BrandConfig.onNavy : null,
        minimumSize: const Size.fromHeight(48),
        shape: const StadiumBorder(),
        textStyle: text.labelLarge,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isLoading) ...[
            const SizedBox.square(
              dimension: 16,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: BrandConfig.onNavy),
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
          Flexible(
            child: Text(
              isLoading ? (loadingLabel ?? label) : label,
              textAlign: TextAlign.center,
            ),
          ),
          if (!isLoading && trailingIcon != null) ...[
            const SizedBox(width: AppSpacing.sm),
            Icon(trailingIcon, size: 20),
          ],
        ],
      ),
    );
  }
}

/// Navy text link (footer "Already have an account? Sign in").
class AuthTextLink extends StatelessWidget {
  const AuthTextLink({
    super.key,
    required this.label,
    required this.onPressed,
    this.color,
    this.small = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color? color;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: color ??
            (c.brightness == Brightness.dark ? c.primary : BrandConfig.navy),
        minimumSize: const Size(48, AppSpacing.minTouch),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        textStyle: small ? text.labelMedium : text.labelLarge,
      ),
      child: Text(label, textAlign: TextAlign.center),
    );
  }
}

/// "—— or ——".
class AuthOrDivider extends StatelessWidget {
  const AuthOrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final line = Expanded(
      child: Container(
          height: 1, color: c.outlineVariant.withValues(alpha: 0.6)),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      child: Row(
        children: [
          line,
          const SizedBox(width: AppSpacing.md),
          Text(S.of(context).authOr,
              style: AppTextStyles.textTheme.labelMedium
                  ?.copyWith(color: c.onSurfaceVariant)),
          const SizedBox(width: AppSpacing.md),
          line,
        ],
      ),
    );
  }
}

/// "By continuing, you agree to Bluedale's Terms of Use and Privacy
/// Policy." The two names link to [BrandConfig.termsOfUseUrl] and
/// [BrandConfig.privacyPolicyUrl] when those are set.
class AuthLegalText extends StatefulWidget {
  const AuthLegalText({super.key});

  @override
  State<AuthLegalText> createState() => _AuthLegalTextState();
}

class _AuthLegalTextState extends State<AuthLegalText> {
  final _terms = TapGestureRecognizer();
  final _privacy = TapGestureRecognizer();

  @override
  void dispose() {
    _terms.dispose();
    _privacy.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.tokenColors;
    final style =
        AppTextStyles.textTheme.labelMedium?.copyWith(color: c.onSurfaceVariant);

    // Placeholders are swapped for markers, then split, so the links work
    // whatever the word order of the language.
    const termsMarker = '\u0001';
    const privacyMarker = '\u0002';
    final full = s.authLegal(BrandConfig.companyName, termsMarker, privacyMarker);

    InlineSpan link(String label, String url, TapGestureRecognizer recognizer) {
      if (url.isEmpty) return TextSpan(text: label);
      recognizer.onTap = () => UrlService.launchURL(url);
      return TextSpan(
        text: label,
        recognizer: recognizer,
        style: const TextStyle(decoration: TextDecoration.underline),
      );
    }

    final spans = <InlineSpan>[];
    final buffer = StringBuffer();
    for (final char in full.characters) {
      if (char == termsMarker || char == privacyMarker) {
        if (buffer.isNotEmpty) spans.add(TextSpan(text: buffer.toString()));
        buffer.clear();
        spans.add(char == termsMarker
            ? link(s.authTermsOfUse, BrandConfig.termsOfUseUrl, _terms)
            : link(s.authPrivacyPolicy, BrandConfig.privacyPolicyUrl, _privacy));
      } else {
        buffer.write(char);
      }
    }
    if (buffer.isNotEmpty) spans.add(TextSpan(text: buffer.toString()));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      child: Text.rich(
        TextSpan(children: spans),
        textAlign: TextAlign.center,
        style: style,
      ),
    );
  }
}

/// A "Coming soon" chip.
class ComingSoonChip extends StatelessWidget {
  const ComingSoonChip({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: c.secondaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Text(
        S.of(context).profileComingSoon,
        style: AppTextStyles.textTheme.labelSmall
            ?.copyWith(color: c.onSecondaryContainer),
      ),
    );
  }
}

/// The message to show for [failure], localized for the known cases.
String authFailureText(S s, AuthFailure failure) => switch (failure.kind) {
      AuthFailureKind.emailTaken => s.authEmailTaken,
      AuthFailureKind.wrongCredentials => s.authWrongCredentials,
      AuthFailureKind.usesGoogle => s.authUsesGoogle,
      AuthFailureKind.offline => s.authOffline,
      AuthFailureKind.other => failure.message,
    };
