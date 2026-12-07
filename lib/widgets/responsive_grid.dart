import 'package:flutter/material.dart';

/// Builds one grid cell. [tileWidth] is the cell's actual width, so tiles
/// can scale text with [ResponsiveGrid.scaledFontSize].
typedef ResponsiveGridItemBuilder = Widget Function(
    BuildContext context, int index, double tileWidth);

/// Card grid whose column count follows the space it's given:
///
/// | available width | columns | typical device                          |
/// |-----------------|---------|-----------------------------------------|
/// | < 600           | 2       | phones                                  |
/// | 600 – 899       | 3       | unfolded foldables, small tablets, landscape phones |
/// | ≥ 900           | 4       | tablets                                 |
///
/// It's built on [LayoutBuilder], so it re-lays out live when the window
/// changes size (folding/unfolding, rotating, split screen) — no page
/// restart needed. Cells always fill the width evenly and keep
/// [childAspectRatio].
class ResponsiveGrid extends StatelessWidget {
  final int itemCount;
  final ResponsiveGridItemBuilder itemBuilder;

  /// Cell width ÷ height — same meaning as in a fixed-count grid delegate.
  final double childAspectRatio;
  final double spacing;
  final EdgeInsetsGeometry padding;

  /// For grids nested inside another scroll view (e.g. Home).
  final bool shrinkWrap;
  final ScrollPhysics? physics;

  const ResponsiveGrid({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    required this.childAspectRatio,
    this.spacing = 12,
    this.padding = EdgeInsets.zero,
    this.shrinkWrap = false,
    this.physics,
  });

  /// Column count for a given available width (see table above).
  static int columnsForWidth(double width) {
    if (width >= 900) return 4;
    if (width >= 600) return 3;
    return 2;
  }

  /// Width of one cell for [width] of available space.
  static double tileWidthFor(
    double width, {
    double spacing = 12,
    EdgeInsetsGeometry padding = EdgeInsets.zero,
  }) {
    final columns = columnsForWidth(width);
    final inner = width - padding.horizontal - spacing * (columns - 1);
    return inner / columns;
  }

  /// Scales [base] gently with tile width: [base] on a typical phone tile
  /// (~165 px), up to +20 % on large tablet tiles and down to −10 % on very
  /// small ones. Pair with `maxLines` + ellipsis so text never overflows.
  static double scaledFontSize(double tileWidth, double base) {
    const referenceTileWidth = 165.0;
    final factor = (tileWidth / referenceTileWidth).clamp(0.9, 1.2);
    return base * factor;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final columns = columnsForWidth(width);
        final tileWidth =
            tileWidthFor(width, spacing: spacing, padding: padding);
        return GridView.builder(
          padding: padding,
          shrinkWrap: shrinkWrap,
          physics: physics,
          itemCount: itemCount,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: spacing,
            mainAxisSpacing: spacing,
            childAspectRatio: childAspectRatio,
          ),
          itemBuilder: (context, index) =>
              itemBuilder(context, index, tileWidth),
        );
      },
    );
  }
}

/// Same column rules as [ResponsiveGrid] (2 / 3 / 4 by width), but each row
/// is as tall as its tallest card's content instead of a fixed aspect ratio,
/// and every card in a row is stretched to that height. Children must
/// support intrinsic sizing (no LayoutBuilder inside, e.g. AutoSizeText).
class ResponsiveRowGrid extends StatelessWidget {
  final int itemCount;
  final ResponsiveGridItemBuilder itemBuilder;
  final double spacing;
  final EdgeInsetsGeometry padding;

  const ResponsiveRowGrid({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.spacing = 12,
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final columns = ResponsiveGrid.columnsForWidth(width);
        final tileWidth = ResponsiveGrid.tileWidthFor(width,
            spacing: spacing, padding: padding);
        final rows = (itemCount / columns).ceil();
        return ListView.separated(
          padding: padding,
          itemCount: rows,
          separatorBuilder: (_, __) => SizedBox(height: spacing),
          itemBuilder: (context, row) => IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var c = 0; c < columns; c++) ...[
                  if (c != 0) SizedBox(width: spacing),
                  Expanded(
                    child: row * columns + c < itemCount
                        ? itemBuilder(context, row * columns + c, tileWidth)
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
