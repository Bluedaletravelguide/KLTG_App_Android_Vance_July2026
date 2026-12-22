import 'package:flutter/material.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/data/models/weather.dart';
import 'package:kltheguide/features/home/widgets/home_common.dart';
import 'package:kltheguide/features/shell/widgets/profile_avatar_button.dart';
import 'package:kltheguide/notification_inbox_page.dart';
import 'package:kltheguide/services/notification_inbox_service.dart';

/// Top of Home (design section 1): brand label and greeting on the left;
/// weather chip, notification bell and profile avatar on the right; the
/// search bar below.
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.greeting,
    required this.weather,
    required this.onSearch,
  });

  final String greeting;

  /// Null while loading or unavailable: the chip is hidden.
  final WeatherInfo? weather;

  /// The typed query (may be empty).
  final ValueChanged<String> onSearch;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    final weather = this.weather;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.page, AppSpacing.lg, AppSpacing.page, AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('KL The Guide',
                        style: text.labelMedium?.copyWith(color: c.secondary)),
                    Semantics(
                      header: true,
                      child: Text(
                        greeting,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style:
                            text.headlineMedium?.copyWith(color: c.onSurface),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              if (weather != null) ...[
                HomeWeatherChip(weather: weather),
                const SizedBox(width: AppSpacing.sm),
              ],
              const _NotificationBell(),
              const SizedBox(width: AppSpacing.sm),
              const ProfileAvatarButton(),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          HomeSearchBar(onSearch: onSearch),
        ],
      ),
    );
  }
}

/// Temperature pill with the weather icon.
class HomeWeatherChip extends StatelessWidget {
  const HomeWeatherChip({super.key, required this.weather});

  final WeatherInfo weather;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final temp = '${weather.temperatureC.round()}°C';
    return Semantics(
      label: 'Kuala Lumpur weather: $temp, ${weather.description}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: homeCardColor(c),
          borderRadius: BorderRadius.circular(AppRadius.full),
          boxShadow: kElevationToShadow[1],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(weather.icon, size: 16, color: c.secondary),
            const SizedBox(width: AppSpacing.xs),
            Text(temp,
                style: AppTextStyles.textTheme.labelMedium
                    ?.copyWith(color: c.onSurface)),
          ],
        ),
      ),
    );
  }
}

/// Opens the notification inbox. The orange dot shows only while there is
/// something the user hasn't seen.
class _NotificationBell extends StatelessWidget {
  const _NotificationBell();

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final extra = context.tokenExtraColors;
    return ValueListenableBuilder<bool>(
      valueListenable: NotificationInboxService.hasUnread,
      builder: (context, unread, _) => Semantics(
        button: true,
        label: unread ? 'Notifications, unread' : 'Notifications',
        excludeSemantics: true,
        child: Material(
          type: MaterialType.circle,
          color: homeCardColor(c),
          elevation: 1,
          shadowColor: c.shadow.withValues(alpha: 0.3),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                settings: const RouteSettings(name: '/notifications'),
                builder: (_) => const NotificationInboxPage(),
              ),
            ),
            child: SizedBox.square(
              dimension: AppSpacing.minTouch,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(Icons.notifications_outlined,
                      size: 20, color: c.onSurface),
                  if (unread)
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: extra.accent,
                          shape: BoxShape.circle,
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

/// Rounded search field with the orange round button. Submitting (keyboard
/// or button) passes the query on and clears the field.
class HomeSearchBar extends StatefulWidget {
  const HomeSearchBar({
    super.key,
    required this.onSearch,
    this.hintText = 'Search Nasi Lemak, Batu Caves, events...',
    this.fieldLabel,
    this.buttonIcon = Icons.arrow_forward,
    this.buttonLabel = 'Search',
    this.boxShadow = AppShadows.card,
  });

  final ValueChanged<String> onSearch;
  final String hintText;

  /// Accessibility label for the field; the hint is read when null.
  final String? fieldLabel;
  final IconData buttonIcon;
  final String buttonLabel;
  final List<BoxShadow> boxShadow;

  @override
  State<HomeSearchBar> createState() => _HomeSearchBarState();
}

class _HomeSearchBarState extends State<HomeSearchBar> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final query = _controller.text.trim();
    FocusScope.of(context).unfocus();
    widget.onSearch(query);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final extra = context.tokenExtraColors;
    final text = AppTextStyles.textTheme;

    return Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsets.only(left: AppSpacing.lg, right: 6),
      decoration: BoxDecoration(
        color: homeCardColor(c),
        borderRadius: BorderRadius.circular(AppRadius.full),
        boxShadow: widget.boxShadow,
      ),
      child: Row(
        children: [
          Icon(Icons.search, size: 20, color: c.onSurfaceVariant),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Semantics(
              textField: true,
              label: widget.fieldLabel,
              child: TextField(
                controller: _controller,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _submit(),
                style: text.bodyMedium?.copyWith(color: c.onSurface),
                decoration: InputDecoration(
                  isDense: true,
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  hintText: widget.hintText,
                  hintStyle:
                      text.bodyMedium?.copyWith(color: c.onSurfaceVariant),
                ),
              ),
            ),
          ),
          Semantics(
            button: true,
            label: widget.buttonLabel,
            excludeSemantics: true,
            child: Material(
              color: extra.accent,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: _submit,
                child: SizedBox.square(
                  dimension: 40,
                  child:
                      Icon(widget.buttonIcon, size: 18, color: extra.onAccent),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
