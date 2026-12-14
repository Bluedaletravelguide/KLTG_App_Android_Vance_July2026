import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:kltheguide/constants/app_config.dart';
import 'package:kltheguide/home_page_v2.dart';
import 'package:kltheguide/services/api_service.dart';
import 'package:kltheguide/services/preferences_service.dart';
import 'package:kltheguide/services/url_service.dart';
import 'package:kltheguide/voucher.dart';
import 'package:kltheguide/widgets/purchase_book_popup.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// What the main screen does once at launch, moved unchanged in behaviour
/// from the old `MyHomePage` in main.dart (whose copy goes when that class
/// is deleted):
///
/// * Android in-app update, then the "Update Required" dialog when the
///   server's `desiredVersion` / `desiredBuildNumber` is newer.
/// * Launch popups, one at a time: the physical-copy popup (only while
///   [AppConfig.enableBookPopup]), then the new-vouchers popup.
///
/// [context] must be the shell's (root navigator) context.
abstract final class LaunchChecks {
  static void run(BuildContext context,
      {required bool Function() stillVisible}) {
    _checkVersion(context);
    _showLaunchPopups(context, stillVisible);
  }

  // ------------------------------------------------------------- Version

  static Future<void> _checkVersion(BuildContext context) async {
    if (Platform.isAndroid) {
      try {
        final info = await InAppUpdate.checkForUpdate();
        if (info.updateAvailability == UpdateAvailability.updateAvailable) {
          if (info.immediateUpdateAllowed) {
            InAppUpdate.performImmediateUpdate();
          } else if (info.flexibleUpdateAllowed) {
            InAppUpdate.startFlexibleUpdate()
                .then((_) => InAppUpdate.completeFlexibleUpdate());
          }
        }
      } catch (e) {
        debugPrint('Error checking for updates: $e');
      }
    }

    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final settings = await fetchAdsSettings();
      final desiredVersion = settings['desiredVersion']?.toString();
      final desiredBuild = settings['desiredBuildNumber']?.toString();
      if (desiredVersion == null || desiredBuild == null) return;
      if (isUpdateRequired(packageInfo.version, desiredVersion,
              packageInfo.buildNumber, desiredBuild) &&
          context.mounted) {
        _showUpdateDialog(context);
      }
    } catch (e) {
      debugPrint('Version check failed: $e');
    }
  }

  @visibleForTesting
  static bool isUpdateRequired(String currentVersion, String desiredVersion,
      String currentBuild, String desiredBuild) {
    final current = currentVersion.split('.').map(int.parse).toList();
    final desired = desiredVersion.split('.').map(int.parse).toList();
    for (var i = 0; i < current.length && i < desired.length; i++) {
      if (current[i] < desired[i]) return true;
      if (current[i] > desired[i]) return false;
    }
    return int.parse(currentBuild) < int.parse(desiredBuild);
  }

  static void _showUpdateDialog(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: scheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.system_update, color: scheme.primary),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Update Required',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: const Text(
          'A new version of the app is available. Please update to enjoy new features of the app.',
          style: TextStyle(fontSize: 15),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child:
                Text('Update Later', style: TextStyle(color: Colors.grey[600])),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              UrlService.launchURL(
                  'https://play.google.com/store/apps/details?id=my.com.kltheguide&hl=en&gl=US');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: scheme.primary,
              foregroundColor: scheme.onPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            child: const Text('Update Now'),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------- Popups

  static Future<void> _showLaunchPopups(
    BuildContext context,
    bool Function() stillVisible,
  ) async {
    if (AppConfig.enableBookPopup) {
      await PurchaseBookDialog.showForVisit(context,
          stillVisible: stillVisible);
    }
    if (context.mounted) await _checkVouchers(context);
  }

  static Future<void> _checkVouchers(BuildContext context) async {
    try {
      if (!await PreferencesService.getShowPromoPopups()) return;

      final vouchers = await fetchVouchers();
      final currentIds = vouchers.map((v) => v.voucher).toSet();

      final prefs = await SharedPreferences.getInstance();
      final seenIds = (prefs.getStringList('seen_voucher_ids') ?? []).toSet();
      final hasNewVoucher = currentIds.difference(seenIds).isNotEmpty;
      await prefs.setStringList('seen_voucher_ids', currentIds.toList());

      // Only after a previous check (not on the very first launch), and only
      // for a voucher that wasn't in the last-seen set.
      if (hasNewVoucher && seenIds.isNotEmpty && context.mounted) {
        _showVoucherPopup(context);
      }
    } catch (_) {
      // Couldn't verify vouchers right now: skip the popup.
    }
  }

  static void _showVoucherPopup(BuildContext context) {
    final palette = HomePalette.of(context);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: palette.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: palette.accent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.local_offer, color: palette.accent),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'New Vouchers Available!',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: palette.textPrimary,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          'New vouchers have been added. Check them out!',
          style: TextStyle(fontSize: 15, color: palette.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child:
                Text('Cancel', style: TextStyle(color: palette.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const VoucherScreen()),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: palette.accent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            child: const Text('View'),
          ),
        ],
      ),
    );
  }
}
