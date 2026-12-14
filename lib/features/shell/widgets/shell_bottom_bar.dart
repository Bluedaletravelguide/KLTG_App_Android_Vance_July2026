import 'package:flutter/material.dart';
import 'package:kltheguide/core/config/brand_config.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/features/shell/shell_tab.dart';

/// The 5-tab bottom bar from the design (docs/design/app_shell): a white
/// bar with a faint top border, no selection pill; the active tab is navy
/// with a filled icon, the others on-surface-variant with outlined icons.
class ShellBottomBar extends StatelessWidget {
  const ShellBottomBar({
    super.key,
    required this.currentTab,
    required this.onSelected,
  });

  final ShellTab currentTab;
  final ValueChanged<ShellTab> onSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.brightness == Brightness.dark
            ? c.surfaceContainerLow
            : c.surfaceContainerLowest,
        border: Border(
          top: BorderSide(color: c.outlineVariant.withValues(alpha: 0.4)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: 6,
          ),
          child: Row(
            children: [
              for (final tab in ShellTab.values)
                Expanded(
                  child: _TabButton(
                    tab: tab,
                    selected: tab == currentTab,
                    onTap: () => onSelected(tab),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.tab,
    required this.selected,
    required this.onTap,
  });

  final ShellTab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final color = selected
        ? (c.brightness == Brightness.dark ? c.primary : BrandConfig.navy)
        : c.onSurfaceVariant;

    return Semantics(
      selected: selected,
      button: true,
      label: tab.label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        containedInkWell: true,
        highlightShape: BoxShape.rectangle,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSpacing.minTouch),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedSwitcher(
                duration: AppMotion.stateChange,
                switchInCurve: AppMotion.stateChangeCurve,
                child: Icon(
                  selected ? tab.selectedIcon : tab.icon,
                  key: ValueKey(selected),
                  size: 22,
                  color: color,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                tab.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.textTheme.labelMedium?.copyWith(
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
