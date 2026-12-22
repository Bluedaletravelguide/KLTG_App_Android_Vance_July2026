import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:kltheguide/core/config/brand_config.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/features/auth/auth_flow.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';
import 'package:kltheguide/features/auth/widgets/auth_widgets.dart';
import 'package:kltheguide/generated/l10n.dart';
import 'package:provider/provider.dart';

/// Welcome (design: docs/design/auth/05_welcome_member.html), shown once
/// right after an account is created (`is_new`), whatever the method.
///
/// Only what is true today: no welcome points, no "My Trip syncs" (trips
/// are stored on the device only) and no "e-books unlocked" (e-books are
/// free for everyone, so membership unlocks nothing there). Stamps and the
/// quiz are listed as coming soon. The stamp has no member number.
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key, required this.flow});

  final AuthFlow flow;

  void _start(BuildContext context) {
    Navigator.of(context).pop();
    flow.goHome();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    final firstName = context
            .select<AuthViewModel, String?>((auth) => auth.member?.firstName)
            ?.trim() ??
        '';
    const greeting = BrandConfig.localWelcome;

    return PopScope(
      // Back does what "Start exploring" does.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _start(context);
      },
      child: AuthScaffold(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: AppSpacing.section),
            const Center(child: _WelcomeStamp()),
            const SizedBox(height: AppSpacing.section),
            Semantics(
              header: true,
              child: Text(
                firstName.isEmpty
                    ? s.authWelcomeGreetingNoName(greeting)
                    : s.authWelcomeGreeting(greeting, firstName),
                textAlign: TextAlign.center,
                style: text.displayMedium?.copyWith(color: c.onSurface),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              s.authWelcomeBody(BrandConfig.cityName),
              textAlign: TextAlign.center,
              style: text.bodyLarge?.copyWith(color: c.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.section),
            const _ComingSoonCard(),
            const SizedBox(height: AppSpacing.section * 2),
            AuthPrimaryButton(
              label: s.authStartExploring,
              trailingIcon: Icons.arrow_forward,
              onPressed: () => _start(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _ComingSoonCard extends StatelessWidget {
  const _ComingSoonCard();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    final iconColor =
        c.brightness == Brightness.dark ? c.primary : BrandConfig.navy;
    const city = BrandConfig.cityShortName;

    Widget row(IconData icon, String label) => MergeSemantics(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Row(
              children: [
                Icon(icon, size: 22, color: iconColor),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(label,
                      style: text.titleMedium?.copyWith(color: c.onSurface)),
                ),
                const SizedBox(width: AppSpacing.sm),
                const ComingSoonChip(),
              ],
            ),
          ),
        );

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
          Text(s.authComingForMembers,
              style: text.labelLarge?.copyWith(color: c.onSurfaceVariant)),
          const SizedBox(height: AppSpacing.sm),
          row(Icons.approval, s.authBenefitStampsTitle),
          Divider(color: c.outlineVariant.withValues(alpha: 0.4), height: 13),
          row(Icons.quiz_outlined, s.authBenefitQuizTitle(city)),
        ],
      ),
    );
  }
}

/// The round ink stamp: dashed navy ring, orange inner ring, "KL
/// PASSPORT" on top, "MEMBER" below, a verified mark and WELCOME in the
/// middle. Tilted like a real stamp.
class _WelcomeStamp extends StatelessWidget {
  const _WelcomeStamp();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.tokenColors;
    final ink = c.brightness == Brightness.dark ? c.primary : BrandConfig.navy;
    final ringText = AppTextStyles.textTheme.labelSmall?.copyWith(
      fontSize: 10,
      fontWeight: FontWeight.w800,
      letterSpacing: 1.5,
    );

    return ExcludeSemantics(
      child: Transform.rotate(
        angle: -6 * math.pi / 180,
        child: SizedBox.square(
          dimension: 160,
          child: CustomPaint(
            painter: _StampPainter(ink: ink, accent: BrandConfig.orange),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  top: 28,
                  left: 30,
                  right: 30,
                  child: Text(
                    s.authStampPassport(BrandConfig.cityShortName).toUpperCase(),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ringText?.copyWith(color: ink),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.verified, size: 36, color: ink),
                    const SizedBox(height: AppSpacing.xs),
                    SizedBox(
                      width: 96,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(s.authStampWelcome,
                            style: AppTextStyles.monoMedium
                                .copyWith(color: ink)),
                      ),
                    ),
                  ],
                ),
                Positioned(
                  bottom: 22,
                  left: 30,
                  right: 30,
                  child: Text(
                    s.authStampMember,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ringText?.copyWith(color: BrandConfig.orange),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StampPainter extends CustomPainter {
  _StampPainter({required this.ink, required this.accent});

  final Color ink;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 160;
    final center = size.center(Offset.zero);

    // Outer ring: r 72, 3px, dashes of 6 with gaps of 3.
    final dashed = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3 * scale;
    final outer = Rect.fromCircle(center: center, radius: 72 * scale);
    const dash = 6.0, gap = 3.0;
    final circumference = 2 * math.pi * 72;
    final count = (circumference / (dash + gap)).floor();
    final step = 2 * math.pi / count;
    final sweep = step * dash / (dash + gap);
    for (var i = 0; i < count; i++) {
      canvas.drawArc(outer, i * step, sweep, false, dashed);
    }

    // Inner ring: r 62, 2px, orange.
    canvas.drawCircle(
      center,
      62 * scale,
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2 * scale,
    );
  }

  @override
  bool shouldRepaint(_StampPainter old) =>
      old.ink != ink || old.accent != accent;
}
