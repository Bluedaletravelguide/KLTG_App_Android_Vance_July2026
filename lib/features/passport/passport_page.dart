import 'package:flutter/material.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';

/// PLACEHOLDER for the Passport tab (stamps, check-ins, points). The real
/// feature replaces this page.
class PassportPage extends StatelessWidget {
  const PassportPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.section),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: c.primaryContainer,
                shape: BoxShape.circle,
              ),
              child:
                  Icon(Icons.approval, size: 44, color: c.onPrimaryContainer),
            ),
            const SizedBox(height: AppSpacing.section),
            Text(
              'KL Passport',
              textAlign: TextAlign.center,
              style: text.headlineMedium?.copyWith(color: c.onSurface),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Coming soon',
              textAlign: TextAlign.center,
              style: text.titleMedium?.copyWith(color: c.secondary),
            ),
            const SizedBox(height: AppSpacing.md),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: Text(
                'Collect stamps as you check in around Kuala Lumpur.',
                textAlign: TextAlign.center,
                style: text.bodyMedium?.copyWith(color: c.onSurfaceVariant),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
