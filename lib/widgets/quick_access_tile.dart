import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:kltheguide/home_page_v2.dart';
import 'package:kltheguide/theme/app_surface.dart';

// Square icon-over-label tile in the theme accent color (Travel Tools grid).
// Home's Quick Access / Stay Connected rows use the pastel ActionCard.
class QuickAccessTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final HomePalette palette;

  const QuickAccessTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    required this.palette,
  });

  Widget _buildIconCircle(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: palette.accent.withValues(alpha: 0.15),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: palette.accent, size: 20),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Secondary small card: white + soft shadow (light), outlined (dark).
    return AppSurfaceCard(
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildIconCircle(context),
              const SizedBox(height: 8),
              AutoSizeText(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                minFontSize: 8,
                wrapWords: false,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: palette.textPrimary,
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
