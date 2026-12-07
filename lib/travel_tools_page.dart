import 'package:flutter/material.dart';
import 'package:kltheguide/services/interstitial_ad_manager.dart';
import 'package:kltheguide/currency_converter_page.dart';
import 'package:kltheguide/home_page_v2.dart';
import 'package:kltheguide/phrasebook_page.dart';
import 'package:kltheguide/safety_page.dart';
import 'package:kltheguide/theme/app_component_colors.dart';
import 'package:kltheguide/widgets/action_card.dart';
import 'package:kltheguide/widgets/responsive_grid.dart';
import 'widgets/content_safe_area.dart';

class _Tool {
  final String label;
  final String description;
  final IconData icon;
  final WidgetBuilder builder;

  /// Picks this tool's card colors from the theme (light or dark set).
  final ActionCardColors Function(AppComponentColors) colors;

  const _Tool({
    required this.label,
    required this.description,
    required this.icon,
    required this.builder,
    required this.colors,
  });
}

final _tools = [
  _Tool(
    label: 'Currency Converter',
    description: 'Convert MYR',
    icon: Icons.currency_exchange_rounded,
    builder: (_) => const CurrencyConverterPage(),
    colors: (c) => c.currencyTool,
  ),
  _Tool(
    label: 'Phrasebook',
    description: 'Useful Malay phrases',
    icon: Icons.translate_rounded,
    builder: (_) => const PhrasebookPage(),
    colors: (c) => c.phrasebookTool,
  ),
  _Tool(
    label: 'Safety & Emergency',
    description: 'Emergency numbers',
    icon: Icons.health_and_safety_rounded,
    builder: (_) => const SafetyPage(),
    colors: (c) => c.safetyTool,
  ),
];

// A single grouped entry point for reference tools that don't need frequent
// access (unlike Search or My Trip) — keeps the shared ⋮ menu from growing
// one flat item per tool.
class TravelToolsPage extends StatelessWidget {
  const TravelToolsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = HomePalette.of(context);

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.background,
        elevation: 0,
        iconTheme: IconThemeData(color: palette.accent),
        title: Text(
          'Travel Tools',
          style: TextStyle(
            fontFamily: 'Raleway',
            fontWeight: FontWeight.w800,
            fontSize: 20,
            color: palette.textPrimary,
          ),
        ),
      ),
      // 2 / 3 / 4 columns by available width (same rules as the other
      // grids); each row is as tall as its content, cards in a row match.
      body: ContentSafeArea(child: ResponsiveRowGrid(
        padding: const EdgeInsets.all(16),
        spacing: 14,
        itemCount: _tools.length,
        itemBuilder: (context, index, tileWidth) {
          final tool = _tools[index];
          final theme = Theme.of(context);
          final colors = tool.colors(theme.extension<AppComponentColors>() ??
              (theme.brightness == Brightness.dark
                  ? AppComponentColors.dark
                  : AppComponentColors.light));
          return ActionCard(
            icon: tool.icon,
            label: tool.label,
            description: tool.description,
            padding: const EdgeInsets.all(16),
            labelFontSize: ResponsiveGrid.scaledFontSize(tileWidth, 13),
            autoSizeLabel: false,
            backgroundColor: colors.background,
            borderColor: colors.border,
            iconColor: colors.icon,
            iconCircleColor: colors.iconCircle,
            labelColor: colors.label,
            onTap: () =>
                pushWithAd(context, MaterialPageRoute(builder: tool.builder)),
          );
        },
      )),
    );
  }
}
