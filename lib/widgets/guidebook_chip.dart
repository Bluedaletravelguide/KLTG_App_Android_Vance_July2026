import 'package:flutter/material.dart';

import '../theme/app_component_colors.dart';

/// Home "Get the Guidebook" shortcut into the book purchase flow. Sits in the
/// camera + weather row and takes the remaining width. Same 20px corner
/// radius as the weather chip; the row stretches it to the weather chip's
/// height. Colors come from [AppComponentColors].
class GuidebookChip extends StatelessWidget {
  final VoidCallback onTap;

  /// Narrow screens: "Guidebook" instead of "Get the Guidebook".
  final bool compact;

  const GuidebookChip({super.key, required this.onTap, this.compact = false});

  static const String fullLabel = 'Get the Guidebook';
  static const String shortLabel = 'Guidebook';

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppComponentColors>()!;
    final foreground = colors.guidebookChipForeground;
    final border = colors.guidebookChipBorder;
    final radius = BorderRadius.circular(20);

    return Semantics(
      button: true,
      label: fullLabel,
      hint: 'Opens the book purchase page',
      excludeSemantics: true,
      child: Material(
        color: colors.guidebookChipBackground,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: border == null
              ? BorderSide.none
              : BorderSide(color: border, width: 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            // Tap target never below 48px, even before the row stretches it.
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Center(
                // Scales down rather than overflowing on very tight widths
                // or large font settings.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.menu_book_rounded,
                          color: foreground, size: 20),
                      const SizedBox(width: 6),
                      Text(
                        compact ? shortLabel : fullLabel,
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          color: foreground,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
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
