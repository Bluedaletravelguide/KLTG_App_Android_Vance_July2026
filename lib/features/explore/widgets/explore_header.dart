import 'package:flutter/material.dart';
import 'package:kltheguide/core/config/brand_config.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/features/explore/explore_catalog.dart';
import 'package:kltheguide/generated/l10n.dart';

/// Explore's fixed header: "Explore KL" with the My Trip button, the
/// category tabs and, for tabs that have them, the sub-category chips.
class ExploreHeader extends StatelessWidget {
  const ExploreHeader({
    super.key,
    required this.tab,
    required this.chips,
    required this.selectedChipId,
    required this.onTabSelected,
    required this.onChipSelected,
    required this.onMyTrip,
  });

  final ExploreTab tab;

  /// Empty for a tab with a single list: no chip row.
  final List<ExploreChip> chips;
  final String selectedChipId;
  final ValueChanged<ExploreTab> onTabSelected;
  final ValueChanged<String> onChipSelected;
  final VoidCallback onMyTrip;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    final s = S.of(context);

    return ColoredBox(
      color: c.surface,
      child: Padding(
        padding: const EdgeInsets.only(
            top: AppSpacing.lg, bottom: AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(s.exploreKL,
                          style:
                              text.headlineLarge?.copyWith(color: c.onSurface)),
                    ),
                  ),
                  _MyTripButton(onPressed: onMyTrip),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _PillRow(
              semanticLabel: s.exploreCategories,
              selectedIndex: ExploreTab.values.indexOf(tab),
              children: [
                for (final t in ExploreTab.values)
                  _TabPill(
                    label: t.label(s),
                    selected: t == tab,
                    onTap: () => onTabSelected(t),
                  ),
              ],
            ),
            if (chips.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              _PillRow(
                // A new row per tab: starts scrolled to the left.
                key: ValueKey(tab),
                selectedIndex:
                    chips.indexWhere((chip) => chip.id == selectedChipId),
                children: [
                  for (final chip in chips)
                    _ChipPill(
                      label: chip.label(s),
                      selected: chip.id == selectedChipId,
                      onTap: () => onChipSelected(chip.id),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MyTripButton extends StatelessWidget {
  const _MyTripButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    return Material(
      color: c.primaryContainer,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSpacing.minTouch),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.luggage_outlined,
                    size: 18, color: c.onPrimaryContainer),
                const SizedBox(width: 6),
                Text(S.of(context).exploreMyTrip,
                    style: AppTextStyles.textTheme.labelMedium
                        ?.copyWith(color: c.onPrimaryContainer)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A horizontally scrolling row of pills that keeps the selected one in
/// view (e.g. when Home opens Explore on "Places To Stay").
class _PillRow extends StatefulWidget {
  const _PillRow({
    super.key,
    required this.children,
    required this.selectedIndex,
    this.semanticLabel,
  });

  final List<Widget> children;
  final int selectedIndex;
  final String? semanticLabel;

  @override
  State<_PillRow> createState() => _PillRowState();
}

class _PillRowState extends State<_PillRow> {
  final List<GlobalKey> _keys = [];

  @override
  void initState() {
    super.initState();
    _revealSelected(animate: false);
  }

  @override
  void didUpdateWidget(_PillRow old) {
    super.didUpdateWidget(old);
    if (old.selectedIndex != widget.selectedIndex) _revealSelected();
  }

  void _revealSelected({bool animate = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final index = widget.selectedIndex;
      if (!mounted || index < 0 || index >= _keys.length) return;
      final pill = _keys[index].currentContext;
      if (pill == null) return;
      Scrollable.ensureVisible(
        pill,
        alignment: 0.5,
        alignmentPolicy: ScrollPositionAlignmentPolicy.explicit,
        duration: animate ? AppMotion.surfaceEnter : Duration.zero,
        curve: AppMotion.surfaceEnterCurve,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    while (_keys.length < widget.children.length) {
      _keys.add(GlobalKey());
    }
    return Semantics(
      label: widget.semanticLabel,
      container: widget.semanticLabel != null,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
        child: Row(
          children: [
            for (var i = 0; i < widget.children.length; i++) ...[
              if (i > 0) const SizedBox(width: AppSpacing.sm),
              KeyedSubtree(key: _keys[i], child: widget.children[i]),
            ],
          ],
        ),
      ),
    );
  }
}

/// A top tab: navy when selected, card colour otherwise.
class _TabPill extends StatelessWidget {
  const _TabPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final background = selected
        ? BrandConfig.navy
        : (c.brightness == Brightness.dark
            ? c.surfaceContainerLow
            : c.surfaceContainerLowest);
    final foreground = selected ? BrandConfig.onNavy : c.onSurfaceVariant;
    return _Pill(
      label: label,
      selected: selected,
      onTap: onTap,
      background: background,
      foreground: foreground,
      horizontalPadding: AppSpacing.lg,
    );
  }
}

/// A sub-category chip: primary container when selected, outlined
/// otherwise.
class _ChipPill extends StatelessWidget {
  const _ChipPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    return _Pill(
      label: label,
      selected: selected,
      onTap: onTap,
      background: selected ? c.primaryContainer : Colors.transparent,
      foreground: selected ? c.onPrimaryContainer : c.onSurface,
      border: selected ? null : BorderSide(color: c.outlineVariant),
      horizontalPadding: 14,
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.background,
    required this.foreground,
    required this.horizontalPadding,
    this.border,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color background;
  final Color foreground;
  final double horizontalPadding;
  final BorderSide? border;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: AnimatedContainer(
        duration: AppMotion.stateChange,
        curve: AppMotion.stateChangeCurve,
        decoration: ShapeDecoration(
          color: background,
          shape: StadiumBorder(side: border ?? BorderSide.none),
        ),
        child: Material(
          type: MaterialType.transparency,
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSpacing.minTouch),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                child: Center(
                  widthFactor: 1,
                  child: Text(
                    label,
                    style: AppTextStyles.textTheme.labelMedium
                        ?.copyWith(color: foreground),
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
