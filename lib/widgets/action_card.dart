import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';

/// Icon-over-label card used by Home's Quick Access and Stay Connected rows
/// and the Travel Tools grid. All colors are passed in (see
/// `AppComponentColors` in the theme); the card itself hardcodes none.
/// 1px border, no shadow. Optional one-line [description] under the label,
/// in the label color at 75% opacity. When the card is stretched taller
/// than its content (e.g. to match a neighbour), the content is centered.
class ActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  final Color backgroundColor;
  final Color borderColor;
  final Color iconColor;
  final Color iconCircleColor;
  final Color labelColor;

  /// Optional one-line text under the label.
  final String? description;

  /// Space around the content.
  final EdgeInsetsGeometry padding;

  /// Label font size (Travel Tools uses a larger one on its wider cards).
  final double labelFontSize;

  /// Shrinks the label to fit (Home's narrow cards). Off for cards laid out
  /// in equal-height rows, which need a measurable (plain) label.
  final bool autoSizeLabel;

  const ActionCard({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    required this.backgroundColor,
    required this.borderColor,
    required this.iconColor,
    required this.iconCircleColor,
    required this.labelColor,
    this.description,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
    this.labelFontSize = 11.5,
    this.autoSizeLabel = true,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(18);
    final labelStyle = TextStyle(
      fontSize: labelFontSize,
      fontWeight: FontWeight.w600,
      color: labelColor,
      height: 1.25,
    );
    return Material(
      color: backgroundColor,
      // The side is stroked on the shape, so it adds no size or padding.
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: borderColor, width: 1),
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: padding,
          // heightFactor 1: sized to the content, but centered when the
          // card is stretched taller.
          child: Align(
            heightFactor: 1,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: iconCircleColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: iconColor, size: 20),
                ),
                const SizedBox(height: 8),
                if (autoSizeLabel)
                  AutoSizeText(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    minFontSize: 8,
                    wrapWords: false,
                    style: labelStyle,
                  )
                else
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: labelStyle,
                  ),
                if (description != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    description!,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: labelFontSize - 1.5,
                      color: labelColor.withValues(alpha: 0.75),
                      height: 1.25,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
