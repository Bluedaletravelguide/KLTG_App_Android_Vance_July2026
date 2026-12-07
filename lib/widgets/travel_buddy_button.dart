import 'package:flutter/material.dart';
import 'package:kltheguide/home_page_v2.dart';

/// Floating "Chat with Travel Buddy" button on Home.
///
/// Portrait: logo + label pill. Landscape: collapses to a small circular
/// button (logo only) so it takes less room on short screens.
class TravelBuddyButton extends StatelessWidget {
  final HomePalette palette;
  final double maxWidth;
  final VoidCallback onTap;

  const TravelBuddyButton({
    super.key,
    required this.palette,
    required this.maxWidth,
    required this.onTap,
  });

  static const double _pillHeight = 52; // 6 + 40 + 6
  static const double _compactSize = 48;
  static const String _label = 'Chat with Travel Buddy';

  static bool isCompact(BuildContext context) =>
      MediaQuery.orientationOf(context) == Orientation.landscape;

  /// Distance of the button from the bottom of the page.
  static const double bottomOffset = 16;

  /// Height of the button as laid out in [context].
  static double heightOf(BuildContext context) =>
      isCompact(context) ? _compactSize : _pillHeight;

  /// Bottom padding for the scrollable content behind the button: the
  /// button's [bottomOffset] + its height + a 16px gap, so the last item
  /// (e.g. a banner) can always scroll fully clear above it.
  static double contentBottomPadding(BuildContext context) =>
      bottomOffset + heightOf(context) + 16;

  Widget _logo({required double height}) => Image.asset(
        'assets/images/Logo_100x50.png',
        height: height,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) =>
            Icon(Icons.forum_rounded, color: palette.accent),
      );

  @override
  Widget build(BuildContext context) {
    return isCompact(context) ? _buildCompact() : _buildPill();
  }

  Widget _buildCompact() {
    return Tooltip(
      message: _label,
      child: Semantics(
        button: true,
        label: _label,
        excludeSemantics: true,
        child: Material(
          color: palette.accent,
          elevation: 4,
          shadowColor: Colors.black38,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox.square(
              dimension: _compactSize,
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Center(child: _logo(height: 20)),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPill() {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Tooltip(
        message: _label,
        child: Material(
          color: palette.accent,
          elevation: 4,
          shadowColor: Colors.black38,
          borderRadius: BorderRadius.circular(28),
          child: InkWell(
            borderRadius: BorderRadius.circular(28),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(6, 6, 16, 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 40,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: _logo(height: 32),
                  ),
                  const SizedBox(width: 10),
                  const Flexible(
                    child: Text(
                      _label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
