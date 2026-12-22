import 'package:flutter/material.dart';
import 'package:kltheguide/core/config/brand_config.dart';
import 'package:kltheguide/core/config/onboarding_config.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/features/auth/widgets/auth_widgets.dart';
import 'package:kltheguide/features/onboarding/launch_flow_view_model.dart';
import 'package:kltheguide/features/onboarding/widgets/songket_pattern.dart';
import 'package:kltheguide/features/shell/shell_page.dart';
import 'package:kltheguide/generated/l10n.dart';
import 'package:provider/provider.dart';

/// Onboarding (design: docs/design/auth/02_onboarding.html), first launch
/// only: three slides (picture, title, text), dots, Skip and Next / "Get
/// started". Both Skip and "Get started" open the app shell, which then
/// shows the Sign In screen once (see `FirstLaunchSignIn`).
///
/// Slides 2 and 3 describe only what exists today (Explore, Place detail,
/// My Trip; E-Books, Travel Buddy): no points, stamps, quizzes or rewards.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  static const routeName = '/onboarding';

  static Route<void> route() => PageRouteBuilder(
        settings: const RouteSettings(name: routeName),
        transitionDuration: AppMotion.surfaceEnter,
        pageBuilder: (_, __, ___) => const OnboardingPage(),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
      );

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

/// Title and text of a slide, from l10n.
typedef _SlideText = ({String title, String body});

class _OnboardingPageState extends State<OnboardingPage> {
  final _controller = PageController();
  int _index = 0;
  bool _finishing = false;

  int get _count => OnboardingConfig.slides.length;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<_SlideText> _texts(S s) => [
        (
          title: s.onboardingSlide1Title(BrandConfig.cityShortName),
          body: s.onboardingSlide1Body(BrandConfig.cityName),
        ),
        (
          title: s.onboardingSlide2Title(BrandConfig.cityShortName),
          body: s.onboardingSlide2Body,
        ),
        (
          title: s.onboardingSlide3Title,
          body: s.onboardingSlide3Body(BrandConfig.appName),
        ),
      ];

  void _goTo(int index) => _controller.animateToPage(
        index,
        duration: AppMotion.surfaceEnter,
        curve: AppMotion.surfaceEnterCurve,
      );

  void _next() => _index < _count - 1 ? _goTo(_index + 1) : _finish();

  /// Skip or "Get started": on to the shell (Sign In shows on top of it).
  Future<void> _finish() async {
    if (_finishing) return;
    _finishing = true;
    final navigator = Navigator.of(context);
    await context.read<LaunchFlowViewModel>().completeOnboarding();
    navigator.pushReplacement(PageRouteBuilder(
      transitionDuration: AppMotion.surfaceEnter,
      pageBuilder: (_, __, ___) => const ShellPage(),
      transitionsBuilder: (_, animation, __, child) =>
          FadeTransition(opacity: animation, child: child),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    final texts = _texts(s);
    final isLast = _index == _count - 1;

    // Back goes to the previous slide; on the first one it leaves the app.
    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goTo(_index - 1);
      },
      child: Scaffold(
        backgroundColor: c.surface,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.page, vertical: AppSpacing.section),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Brand mark and Skip.
                    Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: const BoxDecoration(
                            color: BrandConfig.orange,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(BrandConfig.appName,
                              style: text.labelLarge
                                  ?.copyWith(color: c.primary)),
                        ),
                        TextButton(
                          onPressed: _finish,
                          style: TextButton.styleFrom(
                            foregroundColor: c.onSurfaceVariant,
                            minimumSize: const Size(64, AppSpacing.minTouch),
                            shape: const StadiumBorder(),
                            textStyle: text.labelLarge,
                          ),
                          child: Text(s.onboardingSkip),
                        ),
                      ],
                    ),
                    Expanded(
                      child: PageView.builder(
                        controller: _controller,
                        itemCount: _count,
                        onPageChanged: (i) => setState(() => _index = i),
                        itemBuilder: (context, i) => _Slide(
                          config: OnboardingConfig.slides[i],
                          title: texts[i].title,
                          body: texts[i].body,
                          badge: s.onboardingSlideOf(i + 1, _count),
                        ),
                      ),
                    ),
                    _Dots(count: _count, index: _index, onTap: _goTo),
                    const SizedBox(height: AppSpacing.xl),
                    AuthPrimaryButton(
                      label: isLast ? s.onboardingGetStarted : s.onboardingNext,
                      trailingIcon: Icons.arrow_forward,
                      onPressed: _next,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Slide extends StatelessWidget {
  const _Slide({
    required this.config,
    required this.title,
    required this.body,
    required this.badge,
  });

  final OnboardingSlideConfig config;
  final String title;
  final String body;
  final String badge;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    final dark = c.brightness == Brightness.dark;

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpacing.lg),
              // Picture card (design: rounded-2xl, 4:3, navy-tinted shadow).
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.xxl),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1F1B1F5E), // navy at 12%
                      offset: Offset(0, 8),
                      blurRadius: 28,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.xxl),
                  child: AspectRatio(
                    aspectRatio: 4 / 3,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ColoredBox(color: c.surfaceContainer),
                        if (config.image case final image?)
                          Image.asset(image, fit: BoxFit.cover)
                        else
                          _BrandPanel(icon: config.icon),
                        // Design: h-24 gradient from black/60.
                        const Align(
                          alignment: Alignment.bottomCenter,
                          child: SizedBox(
                            height: 96,
                            width: double.infinity,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                  colors: [
                                    Color(0x99000000),
                                    Color(0x00000000),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        PositionedDirectional(
                          start: AppSpacing.md,
                          bottom: AppSpacing.md,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md, vertical: 4),
                            decoration: BoxDecoration(
                              color: (dark
                                      ? c.surfaceContainerLow
                                      : c.surfaceContainerLowest)
                                  .withValues(alpha: 0.95),
                              borderRadius:
                                  BorderRadius.circular(AppRadius.full),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(config.icon,
                                    size: 16, color: c.secondary),
                                const SizedBox(width: 6),
                                Text(badge,
                                    style: text.labelMedium
                                        ?.copyWith(color: c.onSurface)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.section),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(title,
                          style: text.displayMedium
                              ?.copyWith(color: c.onSurface)),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(body,
                        style: text.bodyLarge
                            ?.copyWith(color: c.onSurfaceVariant)),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }
}

/// Stands in for a slide photo until one is set in [OnboardingConfig]:
/// navy with the songket accent and the slide's icon.
class _BrandPanel extends StatelessWidget {
  const _BrandPanel({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Stack(
        fit: StackFit.expand,
        children: [
          const ColoredBox(color: BrandConfig.navy),
          const Opacity(opacity: 0.15, child: SongketPattern()),
          Center(
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: BrandConfig.orange.withValues(alpha: 0.18),
                shape: BoxShape.circle,
                border: Border.all(
                    color: BrandConfig.orange.withValues(alpha: 0.6)),
              ),
              child: Icon(icon, size: 48, color: BrandConfig.onNavy),
            ),
          ),
        ],
      ),
    );
  }
}

/// Page dots (design: active 28x10 navy, others 10x10 outline-variant).
class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index, required this.onTap});

  final int count;
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.tokenColors;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          Semantics(
            button: true,
            selected: i == index,
            label: s.onboardingSlideOf(i + 1, count),
            excludeSemantics: true,
            child: GestureDetector(
              onTap: () => onTap(i),
              behavior: HitTestBehavior.opaque,
              child: Padding(
                // Bigger tap target than the dot itself.
                padding: const EdgeInsets.symmetric(
                    horizontal: 4, vertical: AppSpacing.md),
                child: AnimatedContainer(
                  duration: AppMotion.stateChange,
                  curve: AppMotion.stateChangeCurve,
                  width: i == index ? 28 : 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: i == index ? c.primary : c.outlineVariant,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

