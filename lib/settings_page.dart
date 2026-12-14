import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:kltheguide/data/services/analytics_service.dart';
import 'package:kltheguide/features/auth/auth_debug_page.dart';
import 'package:kltheguide/generated/l10n.dart';
import 'package:kltheguide/home_page_v2.dart';
import 'package:kltheguide/l10n/app_languages.dart';
import 'package:kltheguide/language_selection_page.dart';
import 'package:kltheguide/main.dart';
import 'package:kltheguide/services/consent_manager.dart';
import 'package:kltheguide/services/ad_coordinator.dart';
import 'package:kltheguide/services/preferences_service.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:provider/provider.dart';
import 'widgets/content_safe_area.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _showPromoPopups = true;
  bool _pushNotificationsEnabled = true;
  bool _loadedPrefs = false;

  final _themeLabelGroup = AutoSizeGroup();

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  /// Google UMP privacy options form (ad consent). Only some regions
  /// require it; elsewhere there's nothing to change.
  Future<void> _openPrivacySettings() async {
    final analytics = context.read<AnalyticsService>();
    final shown = await ConsentManager.showPrivacyOptionsForm();
    if (!mounted) return;
    if (shown) {
      await AdCoordinator.instance.onConsentChanged();
      await analytics.applyConsent();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No privacy choices are needed for your region.'),
        ),
      );
    }
  }

  Future<void> _loadPrefs() async {
    final showPromoPopups = await PreferencesService.getShowPromoPopups();
    final pushNotificationsEnabled =
        await PreferencesService.getPushNotificationsEnabled();
    if (!mounted) return;
    setState(() {
      _showPromoPopups = showPromoPopups;
      _pushNotificationsEnabled = pushNotificationsEnabled;
      _loadedPrefs = true;
    });
  }

  Widget _sectionLabel(String text, HomePalette palette) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: 'Raleway',
          fontWeight: FontWeight.w700,
          fontSize: 12.5,
          letterSpacing: 0.6,
          color: palette.textSecondary,
        ),
      ),
    );
  }

  Widget _accentSwatch({
    required AccentPreset preset,
    required bool selected,
    required HomePalette palette,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: preset.lightAccent,
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? palette.textPrimary : Colors.transparent,
                width: 2.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: selected
                ? const Icon(Icons.check, color: Colors.white, size: 20)
                : null,
          ),
          const SizedBox(height: 6),
          Text(
            preset.label,
            style: TextStyle(fontSize: 11.5, color: palette.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard(HomePalette palette, {required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }

  Widget _themeOption({
    required ThemeMode mode,
    required IconData icon,
    required String label,
    required ThemeMode current,
    required HomePalette palette,
  }) {
    final selected = mode == current;
    final fg = selected ? Colors.white : palette.textPrimary;
    return Expanded(
      child: Material(
        color: selected ? palette.accent : palette.background,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => MyApp.setThemeMode(context, mode),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected
                    ? Colors.transparent
                    : palette.accent.withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: fg, size: 20),
                const SizedBox(height: 6),
                AutoSizeText(
                  label,
                  group: _themeLabelGroup,
                  maxLines: 1,
                  minFontSize: 8,
                  wrapWords: false,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: fg,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentLanguage =
        languageForCode(Localizations.localeOf(context).languageCode);
    final currentThemeMode = MyApp.themeModeOf(context);
    final currentAccentPreset = MyApp.accentColorOf(context);
    final palette = HomePalette.of(context);

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.background,
        elevation: 0,
        iconTheme: IconThemeData(color: palette.accent),
        title: Text(
          S.of(context).settings,
          style: TextStyle(
            fontFamily: 'Raleway',
            fontWeight: FontWeight.w800,
            fontSize: 20,
            color: palette.textPrimary,
          ),
        ),
      ),
      body: ContentSafeArea(child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          _sectionLabel('GENERAL', palette),
          _sectionCard(
            palette,
            child: ListTile(
              leading: Icon(Icons.language, color: palette.accent),
              title: Text(
                S.of(context).language,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: palette.textPrimary,
                ),
              ),
              subtitle: Text(
                '${currentLanguage.flag}  ${currentLanguage.nativeName}',
                style: TextStyle(color: palette.textSecondary),
              ),
              trailing: Icon(Icons.chevron_right, color: palette.textSecondary),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) => const LanguageSelectionPage()),
              ),
            ),
          ),
          const SizedBox(height: 24),
          _sectionLabel(S.current.appearance, palette),
          _sectionCard(
            palette,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.dark_mode_outlined, color: palette.accent),
                      const SizedBox(width: 12),
                      Text(
                        S.current.appearance,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: palette.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _themeOption(
                        mode: ThemeMode.light,
                        icon: Icons.light_mode_outlined,
                        label: S.current.light,
                        current: currentThemeMode,
                        palette: palette,
                      ),
                      const SizedBox(width: 8),
                      _themeOption(
                        mode: ThemeMode.dark,
                        icon: Icons.dark_mode_outlined,
                        label: S.current.dark,
                        current: currentThemeMode,
                        palette: palette,
                      ),
                      const SizedBox(width: 8),
                      _themeOption(
                        mode: ThemeMode.system,
                        icon: Icons.settings_suggest_outlined,
                        label: 'System',
                        current: currentThemeMode,
                        palette: palette,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    S.current.accentColor,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 16,
                    runSpacing: 12,
                    children: [
                      for (final preset in AccentPreset.values)
                        _accentSwatch(
                          preset: preset,
                          selected: preset == currentAccentPreset,
                          palette: palette,
                          onTap: () => MyApp.setAccentColor(context, preset),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          _sectionLabel(S.current.notifications, palette),
          _sectionCard(
            palette,
            child: SwitchListTile(
              secondary:
                  Icon(Icons.notifications_outlined, color: palette.accent),
              title: Text(
                S.current.promotionalPopups,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: palette.textPrimary,
                ),
              ),
              subtitle: Text(
                S.current.showAdsAndVoucher,
                style: TextStyle(color: palette.textSecondary),
              ),
              activeThumbColor: palette.accent,
              value: _loadedPrefs ? _showPromoPopups : true,
              onChanged: !_loadedPrefs
                  ? null
                  : (value) {
                      setState(() => _showPromoPopups = value);
                      PreferencesService.setShowPromoPopups(value);
                    },
            ),
          ),
          const SizedBox(height: 12),
          _sectionCard(
            palette,
            child: SwitchListTile(
              secondary: Icon(Icons.campaign_outlined, color: palette.accent),
              title: Text(
                S.current.pushNotification,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: palette.textPrimary,
                ),
              ),
              subtitle: Text(
                S.current.getAlertForNew,
                style: TextStyle(color: palette.textSecondary),
              ),
              activeThumbColor: palette.accent,
              value: _loadedPrefs ? _pushNotificationsEnabled : true,
              onChanged: !_loadedPrefs
                  ? null
                  : (value) {
                      setState(() => _pushNotificationsEnabled = value);
                      PreferencesService.setPushNotificationsEnabled(value);
                      if (value) {
                        OneSignal.Notifications.requestPermission(true);
                        OneSignal.User.pushSubscription.optIn();
                      } else {
                        OneSignal.User.pushSubscription.optOut();
                      }
                    },
            ),
          ),
          const SizedBox(height: 24),
          _sectionLabel('PRIVACY', palette),
          _sectionCard(
            palette,
            child: ListTile(
              leading: Icon(Icons.privacy_tip_outlined, color: palette.accent),
              title: Text(
                'Privacy settings',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: palette.textPrimary,
                ),
              ),
              subtitle: Text(
                'Manage how ads use your data',
                style: TextStyle(color: palette.textSecondary),
              ),
              trailing: Icon(Icons.chevron_right, color: palette.textSecondary),
              onTap: _openPrivacySettings,
            ),
          ),
          if (kDebugMode) ...[
            const SizedBox(height: 24),
            _sectionLabel('DEBUG', palette),
            _sectionCard(
              palette,
              child: ListTile(
                leading: Icon(Icons.bug_report_outlined, color: palette.accent),
                title: Text(
                  'Auth Debug',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: palette.textPrimary,
                  ),
                ),
                trailing: Icon(Icons.chevron_right, color: palette.textSecondary),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AuthDebugPage()),
                ),
              ),
            ),
          ],
        ],
      )),
    );
  }
}
