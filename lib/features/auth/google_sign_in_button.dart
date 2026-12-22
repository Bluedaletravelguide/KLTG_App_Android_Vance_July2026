import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:kltheguide/core/config/brand_config.dart';
import 'package:kltheguide/core/theme/app_colors.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/generated/l10n.dart';

enum GoogleButtonStyle {
  /// Full width, white with the Google logo (on the navy card).
  white,

  /// Full width, navy (sign-in sheet).
  navy,

  /// Fits its label, navy (e-book card).
  navyCompact,

  /// Full width, card surface with an outline and the Google logo (auth
  /// screens, designs 03/23/24). Follows light and dark mode.
  outlined,
}

/// "Continue with Google". While [isLoading], shows a spinner and ignores
/// taps.
class GoogleSignInButton extends StatelessWidget {
  const GoogleSignInButton({
    super.key,
    required this.onPressed,
    required this.isLoading,
    required this.style,
  });

  final VoidCallback onPressed;
  final bool isLoading;
  final GoogleButtonStyle style;

  @override
  Widget build(BuildContext context) {
    final text = AppTextStyles.textTheme;
    final white = style == GoogleButtonStyle.white;
    final outlined = style == GoogleButtonStyle.outlined;
    final compact = style == GoogleButtonStyle.navyCompact;
    final c = context.tokenColors;
    final dark = c.brightness == Brightness.dark;
    final background = white
        ? AppColors.light.surfaceContainerLowest
        : outlined
            ? (dark ? c.surfaceContainerLow : c.surfaceContainerLowest)
            : BrandConfig.navy;
    final foreground = white
        ? AppColors.light.onSurface
        : outlined
            ? c.onSurface
            : BrandConfig.onNavy;
    final showLogo = white || outlined;
    final label = S.of(context).continueWithGoogle;

    final Widget? lead = isLoading
        ? SizedBox.square(
            dimension: 16,
            child: CircularProgressIndicator(strokeWidth: 2, color: foreground),
          )
        : (showLogo
            ? SvgPicture.string(_googleLogo,
                width: outlined ? 20 : 16, height: outlined ? 20 : 16)
            : null);

    return Semantics(
      button: true,
      enabled: !isLoading,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: background,
        shape: outlined
            ? StadiumBorder(side: BorderSide(color: c.outlineVariant))
            : const StadiumBorder(),
        elevation: white || outlined ? 1 : 0,
        shadowColor: Colors.black26,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: isLoading ? null : onPressed,
          child: ConstrainedBox(
            constraints: BoxConstraints(
                minHeight: style == GoogleButtonStyle.navy || outlined
                    ? 48
                    : AppSpacing.minTouch),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg, vertical: 10),
              child: Row(
                mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (lead != null) ...[lead, const SizedBox(width: 10)],
                  Flexible(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: (compact ? text.labelMedium : text.labelLarge)
                          ?.copyWith(color: foreground),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Google's multicolour "G" (from the design).
const _googleLogo = '''
<svg viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg">
<path fill="#4285F4" d="M23.745 12.27c0-.7-.06-1.4-.19-2.07H12v4.51h6.6c-.29 1.52-1.14 2.82-2.4 3.68v3.05h3.88c2.27-2.09 3.665-5.17 3.665-9.17Z"/>
<path fill="#34A853" d="M12 24c3.24 0 5.95-1.08 7.93-2.91l-3.88-3.05c-1.08.72-2.45 1.16-4.05 1.16-3.12 0-5.77-2.11-6.72-4.96H1.29v3.14C3.26 21.3 7.31 24 12 24Z"/>
<path fill="#FBBC05" d="M5.28 14.24c-.24-.72-.38-1.49-.38-2.24s.14-1.52.38-2.24V6.62H1.29C.47 8.24 0 10.06 0 12s.47 3.76 1.29 5.38l3.99-3.14Z"/>
<path fill="#EA4335" d="M12 4.75c1.77 0 3.35.61 4.6 1.8l3.42-3.42C17.95 1.19 15.24 0 12 0 7.31 0 3.26 2.7 1.29 6.62l3.99 3.14c.95-2.85 3.6-4.96 6.72-4.96Z"/>
</svg>
''';
