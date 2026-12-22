import 'package:flutter/material.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/features/ebook/widgets/ebook_common.dart';

class EbookLoadingView extends StatelessWidget {
  const EbookLoadingView({super.key});

  @override
  Widget build(BuildContext context) => Center(
        child: Semantics(
          label: 'Loading e-books',
          child: CircularProgressIndicator(color: context.tokenColors.primary),
        ),
      );
}

class EbookErrorView extends StatelessWidget {
  const EbookErrorView({
    super.key,
    required this.onRetry,
    this.message = 'Could not load the e-books. Check your connection and try again.',
  });

  final VoidCallback onRetry;
  final String message;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.section),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_outlined, size: 48, color: c.onSurfaceVariant),
            const SizedBox(height: AppSpacing.md),
            Text(message,
                textAlign: TextAlign.center,
                style: AppTextStyles.textTheme.bodyMedium
                    ?.copyWith(color: c.onSurfaceVariant)),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              onPressed: onRetry,
              style: navyPillStyle(),
              child: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}

class EbookEmptyView extends StatelessWidget {
  const EbookEmptyView({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          Icon(Icons.menu_book_outlined, size: 48, color: c.onSurfaceVariant),
          const SizedBox(height: AppSpacing.md),
          Text(message,
              textAlign: TextAlign.center,
              style: AppTextStyles.textTheme.bodyMedium
                  ?.copyWith(color: c.onSurfaceVariant)),
        ],
      ),
    );
  }
}
