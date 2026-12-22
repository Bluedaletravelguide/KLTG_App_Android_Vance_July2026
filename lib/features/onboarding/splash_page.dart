import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kltheguide/core/config/brand_config.dart';
import 'package:kltheguide/core/theme/app_colors.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/features/onboarding/onboarding_page.dart';
import 'package:kltheguide/features/onboarding/widgets/songket_pattern.dart';
import 'package:kltheguide/generated/l10n.dart';
import 'package:kltheguide/l10n/app_languages.dart';
import 'package:kltheguide/language_selection_page.dart';
import 'package:kltheguide/services/ad_coordinator.dart';

/// "Begin your KL journey" (design: docs/design/auth/01_splash.html),
/// first launch only, right after the native splash: navy with the songket
/// accent, logo, app name, tagline and "Begin your KL journey", which opens
/// onboarding.
///
/// Not in the design: a small language button at the top right, so
/// tourists can switch language before reading anything (the app follows
/// the phone's language until then).
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  static const routeName = '/splash';

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    // No app open ad over the first-launch screens.
    AdCoordinator.instance.inOnboarding = true;
  }

  void _begin() {
    Navigator.of(context).pushReplacement(OnboardingPage.route());
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final text = AppTextStyles.textTheme;
    final language =
        languageForCode(Localizations.localeOf(context).languageCode);
    final onNavyMuted = AppColors.light.primaryContainer; // #E0E0FF

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: BrandConfig.navy,
        body: Stack(
          children: [
            // Songket accent across the top (design: h-56, 15%).
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 224,
              child: Opacity(opacity: 0.15, child: SongketPattern()),
            ),
            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.section,
                        AppSpacing.sm, AppSpacing.section, AppSpacing.section),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: TextButton.icon(
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const LanguageSelectionPage(),
                              ),
                            ),
                            icon: const Icon(Icons.language, size: 18),
                            label: Text(
                              language.nativeName,
                              semanticsLabel:
                                  '${s.language}: ${language.nativeName}',
                            ),
                            style: TextButton.styleFrom(
                              foregroundColor: onNavyMuted,
                              minimumSize: const Size(0, AppSpacing.minTouch),
                              shape: const StadiumBorder(),
                              textStyle: text.labelLarge,
                            ),
                          ),
                        ),
                        Expanded(
                          child: SingleChildScrollView(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  vertical: AppSpacing.section),
                              child: Column(
                                children: [
                                  const _LogoTile(),
                                  const SizedBox(height: AppSpacing.section),
                                  Semantics(
                                    header: true,
                                    child: Text(
                                      BrandConfig.appName,
                                      textAlign: TextAlign.center,
                                      style: text.displayMedium?.copyWith(
                                          color: BrandConfig.onNavy),
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  ConstrainedBox(
                                    constraints:
                                        const BoxConstraints(maxWidth: 320),
                                    child: Text(
                                      s.splashTagline(BrandConfig.cityName),
                                      textAlign: TextAlign.center,
                                      style: text.bodyLarge
                                          ?.copyWith(color: onNavyMuted),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        FilledButton(
                          onPressed: _begin,
                          style: FilledButton.styleFrom(
                            backgroundColor: BrandConfig.orange,
                            foregroundColor: BrandConfig.onOrange,
                            minimumSize: const Size.fromHeight(48),
                            shape: const StadiumBorder(),
                            textStyle: text.labelLarge,
                            elevation: 3,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  s.splashBegin(BrandConfig.cityShortName),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              const Icon(Icons.arrow_forward, size: 20),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          BrandConfig.website,
                          textAlign: TextAlign.center,
                          style: text.labelMedium?.copyWith(
                              color: onNavyMuted.withValues(alpha: 0.8)),
                        ),
                      ],
                    ),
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

/// White rounded tile with the logo (design: 112px, rounded-2xl, p-2,
/// shadow-lg).
class _LogoTile extends StatelessWidget {
  const _LogoTile();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 112,
      height: 112,
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.light.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.xxl),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            offset: Offset(0, 10),
            blurRadius: 15,
            spreadRadius: -3,
          ),
        ],
      ),
      child: Image.asset(
        BrandConfig.logo,
        fit: BoxFit.contain,
        semanticLabel: BrandConfig.appName,
      ),
    );
  }
}
