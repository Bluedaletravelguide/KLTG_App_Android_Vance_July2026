import 'package:flutter/material.dart';
import 'package:kltheguide/core/config/brand_config.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';
import 'package:kltheguide/travel_buddy_page.dart';
import 'package:provider/provider.dart';

/// Travel Buddy's quick sheet (design: "Travel Buddy AI Quick Sheet"): a
/// greeting, two quick replies that start the chat with that question, and
/// "Open chat" for the full Travel Buddy page.
class TravelBuddySheet extends StatelessWidget {
  const TravelBuddySheet({super.key});

  /// Quick replies from the design. Each opens the chat and sends it.
  static const quickReplies = [
    'Plan 2-day KL itinerary',
    'Best halal supper spots',
  ];

  /// Shows the sheet over the whole app (bottom bar included).
  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
        context: context,
        useRootNavigator: true,
        isScrollControlled: true,
        showDragHandle: false,
        backgroundColor: Colors.transparent,
        builder: (_) => const TravelBuddySheet(),
      );

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    final auth = context.watch<AuthViewModel>();
    final firstName =
        auth.isAuthenticated ? (auth.member?.firstName ?? '').trim() : '';
    final hello = firstName.isEmpty ? 'Hi there!' : 'Hi $firstName!';

    void openChat([String? message]) {
      final navigator = Navigator.of(context);
      navigator.pop();
      navigator.push(
        MaterialPageRoute(
          settings: const RouteSettings(name: '/travel-buddy'),
          builder: (_) => TravelBuddyPage(initialMessage: message),
        ),
      );
    }

    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.only(top: AppSpacing.section),
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          color: c.brightness == Brightness.dark
              ? c.surfaceContainerLow
              : c.surfaceContainerLowest,
          borderRadius:
              const BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: BrandConfig.navy,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.smart_toy,
                      size: 20, color: BrandConfig.onNavy),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Travel Buddy AI',
                          style: text.titleMedium?.copyWith(color: c.onSurface)),
                      Text('Ask anything about KL',
                          style: text.labelMedium
                              ?.copyWith(color: c.onSurfaceVariant)),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Close Travel Buddy',
                  icon: Icon(Icons.close, color: c.onSurface),
                  constraints: const BoxConstraints.tightFor(
                    width: AppSpacing.minTouch,
                    height: AppSpacing.minTouch,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: c.brightness == Brightness.dark
                    ? c.surfaceContainer
                    : c.surfaceContainerLow,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Text(
                '$hello Looking for dinner near Bukit Bintang tonight, '
                'or planning a half-day trip to Batu Caves?',
                style: text.bodyMedium?.copyWith(color: c.onSurface),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (var i = 0; i < quickReplies.length; i++)
                  _QuickReply(
                    label: quickReplies[i],
                    background:
                        i.isEven ? c.primaryContainer : c.secondaryContainer,
                    foreground: i.isEven
                        ? c.onPrimaryContainer
                        : c.onSecondaryContainer,
                    onTap: () => openChat(quickReplies[i]),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: BrandConfig.navy,
                foregroundColor: BrandConfig.onNavy,
                minimumSize: const Size.fromHeight(AppSpacing.minTouch),
                shape: const StadiumBorder(),
                textStyle: text.labelLarge,
              ),
              onPressed: openChat,
              icon: const Icon(Icons.chat_bubble_outline, size: 18),
              label: const Text('Open chat'),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickReply extends StatelessWidget {
  const _QuickReply({
    required this.label,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  final String label;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSpacing.minTouch),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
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
    );
  }
}
