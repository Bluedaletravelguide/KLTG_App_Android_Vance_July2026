import 'package:flutter/material.dart';

import 'app_spacing.dart';
import 'app_text_styles.dart';
import 'app_theme.dart';

/// Temporary screen to check the theme against Stitch. Delete once done.
class ThemePreviewScreen extends StatelessWidget {
  const ThemePreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final extra = context.extraColors;
    final swatches = <String, Color>{
      'primary': c.primary,
      'primaryContainer': c.primaryContainer,
      'secondary': c.secondary,
      'secondaryContainer': c.secondaryContainer,
      'tertiary': c.tertiary,
      'tertiaryContainer': c.tertiaryContainer,
      'surface': c.surface,
      'surfaceContainer': c.surfaceContainer,
      'outline': c.outline,
      'error': c.error,
      'success': extra.success,
      'accent': extra.accent,
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Theme preview')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.page),
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final e in swatches.entries)
                Column(
                  children: [
                    Container(
                      width: 72,
                      height: 48,
                      decoration: BoxDecoration(
                        color: e.value,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        border: Border.all(color: c.outlineVariant),
                      ),
                    ),
                    SizedBox(width: 72, child: Text(e.key, style: context.text.labelSmall, overflow: TextOverflow.ellipsis)),
                  ],
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Text('Aa Display', style: context.text.displayLarge),
          Text('Headline', style: context.text.headlineMedium),
          Text('Title', style: context.text.titleLarge),
          Text('Body text for place descriptions.', style: context.text.bodyLarge),
          const Text('+50 PTS', style: AppTextStyles.monoMedium),
          const SizedBox(height: AppSpacing.xl),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              FilledButton(onPressed: () {}, child: const Text('Start exploring')),
              FilledButton(style: AppTheme.accentButton(context), onPressed: () {}, child: const Text('Check in +50 pts')),
              OutlinedButton(onPressed: () {}, child: const Text('Explore as guest')),
              const FilledButton(onPressed: null, child: Text('Redeemed')),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              ChoiceChip(label: const Text('All Places'), selected: true, onSelected: (_) {}),
              ChoiceChip(label: const Text('Street Food'), selected: false, onSelected: (_) {}),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Container(
            decoration: BoxDecoration(
              color: c.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              boxShadow: AppShadows.card,
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Petronas Twin Towers', style: context.text.titleMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Text('Iconic 88-storey towers in KLCC.', style: context.text.bodyMedium?.copyWith(color: c.onSurfaceVariant)),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const TextField(decoration: InputDecoration(hintText: 'Search places')),
        ],
      ),
    );
  }
}
