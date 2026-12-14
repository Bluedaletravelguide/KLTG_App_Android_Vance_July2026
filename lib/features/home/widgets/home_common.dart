import 'package:flutter/material.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';

/// White card (dark: surface-container-low), as used by most Home sections.
Color homeCardColor(ColorScheme c) => c.brightness == Brightness.dark
    ? c.surfaceContainerLow
    : c.surfaceContainerLowest;

/// The design's soft card: [AppRadius.xl] corners and [AppShadows.card].
class HomeCard extends StatelessWidget {
  const HomeCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.onTap,
    this.semanticLabel,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final radius = BorderRadius.circular(AppRadius.xl);
    Widget content = Padding(padding: padding, child: child);
    if (onTap != null) {
      content = InkWell(onTap: onTap, borderRadius: radius, child: content);
    }
    return Semantics(
      label: semanticLabel,
      button: onTap != null,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: AppShadows.card,
        ),
        child: Material(
          color: homeCardColor(c),
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: content,
        ),
      ),
    );
  }
}

/// Section title (title-lg) with an optional "See all" link, and an
/// optional one-line description under it.
class HomeSectionHeader extends StatelessWidget {
  const HomeSectionHeader({
    super.key,
    required this.title,
    this.onSeeAll,
    this.description,
  });

  final String title;
  final VoidCallback? onSeeAll;
  final String? description;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSpacing.minTouch),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(title,
                        style: text.titleLarge?.copyWith(color: c.onSurface)),
                  ),
                ),
                if (onSeeAll != null)
                  TextButton(
                    onPressed: onSeeAll,
                    style: TextButton.styleFrom(
                      foregroundColor: c.secondary,
                      textStyle: text.labelLarge,
                      minimumSize:
                          const Size(AppSpacing.minTouch, AppSpacing.minTouch),
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm),
                    ),
                    child: const Text('See all'),
                  ),
              ],
            ),
          ),
          if (description != null)
            Text(description!,
                style: text.bodyMedium?.copyWith(color: c.onSurfaceVariant)),
        ],
      ),
    );
  }
}

/// A grey block standing in for content that is still loading. Never
/// shows text or numbers.
class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key, this.width, required this.height});

  final double? width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: c.brightness == Brightness.dark
            ? c.surfaceContainer
            : c.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
    );
  }
}

/// Small rounded label (date chips, "Coming soon").
class HomeChip extends StatelessWidget {
  const HomeChip({
    super.key,
    required this.label,
    required this.background,
    required this.foreground,
    this.radius = AppRadius.full,
    this.mono = false,
  });

  final String label;
  final Color background;
  final Color foreground;
  final double radius;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    final style = mono
        ? AppTextStyles.monoMedium
        : AppTextStyles.textTheme.labelMedium;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Text(label, style: style?.copyWith(color: foreground)),
    );
  }
}
