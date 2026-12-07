import 'package:flutter/material.dart';
import 'package:kltheguide/constants/app_config.dart';
import 'package:kltheguide/home_page_v2.dart';
import 'package:kltheguide/services/preferences_service.dart';

/// Route of the existing printed-guide purchase flow (BookShop → basket →
/// checkout). "Buy Now" goes here so the flow is unchanged.
const String kPurchaseRoute = '/merchandise';

/// How long after a page/tab opens before the popup appears.
const Duration kPhysicalCopyDelay = Duration(milliseconds: 800);

/// Default wording of the physical-copy popup.
const String kPhysicalCopyTitle = 'Prefer the physical copy?';
const String kPhysicalCopyMessage = 'Get the printed guide delivered to you.';

/// Reusable "buy the printed guide" (physical copy) dialog, with a close (X)
/// button and a "Buy Now" button into the existing purchase flow. Defined
/// once and shown app-wide by [PurchaseBookPopupObserver].
class PurchaseBookDialog extends StatelessWidget {
  final String title;
  final String message;

  const PurchaseBookDialog({
    super.key,
    this.title = kPhysicalCopyTitle,
    this.message = kPhysicalCopyMessage,
  });

  /// Shows the dialog. Resolves to true if the user tapped "Buy Now" (the
  /// purchase flow has then already been opened).
  /// Shows the popup for a visit the route observer can't see: app launch
  /// and bottom-nav tab switches (tabs swap content inside one screen, so
  /// [PurchaseBookPopupObserver] never sees them).
  ///
  /// Same rules as page visits: waits [kPhysicalCopyDelay], then skips if
  /// [stillVisible] says the user has moved on, if another dialog or page is
  /// on top, or if Settings → "Show promo popups" is off.
  static Future<void> showForVisit(
    BuildContext context, {
    bool Function()? stillVisible,
  }) async {
    await Future.delayed(kPhysicalCopyDelay);
    if (!context.mounted || stillVisible?.call() == false) return;
    final route = ModalRoute.of(context);
    if (route == null || !route.isCurrent) return;
    if (!await PreferencesService.getShowPromoPopups()) return;
    if (!context.mounted ||
        stillVisible?.call() == false ||
        !route.isCurrent) {
      return;
    }
    await show(context);
  }

  static Future<bool> show(
    BuildContext context, {
    String title = kPhysicalCopyTitle,
    String message = kPhysicalCopyMessage,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (_) => PurchaseBookDialog(title: title, message: message),
    );
    if (result == true && context.mounted) {
      Navigator.of(context).pushNamed(kPurchaseRoute);
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final palette = HomePalette.of(context);
    final width = MediaQuery.sizeOf(context).width;
    // Narrow phones get most of the width; tablets/landscape stay readable.
    final maxWidth = width < 420 ? width - 32 : 380.0;

    return Dialog(
      backgroundColor: palette.card,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 8, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    tooltip: 'Close',
                    icon: Icon(Icons.close, color: palette.textSecondary),
                    onPressed: () => Navigator.of(context).pop(false),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Center(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: palette.accent.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.menu_book_rounded,
                              color: palette.accent, size: 30),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Raleway',
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: palette.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        message,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.4,
                          color: palette.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 48,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: palette.accent,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () => Navigator.of(context).pop(true),
                          icon: const Icon(Icons.shopping_cart_outlined,
                              size: 20),
                          label: const Text(
                            'Buy Now',
                            style: TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// How often the app-wide "Purchase the Book" popup may appear.
enum PurchasePopupFrequency {
  /// At most once per app session (default — least intrusive).
  oncePerSession,

  /// Every time a new page is opened.
  oncePerPageVisit,
}

/// Navigator observer that shows [PurchaseBookDialog] on any page the user
/// opens, so the prompt doesn't have to be wired into each screen. Register
/// it once in `MaterialApp.navigatorObservers`.
///
/// Rules:
/// - Only full pages trigger it (not dialogs / bottom sheets), and never the
///   app's first route — the main screen shows it itself at launch and on
///   tab switches via [PurchaseBookDialog.showForVisit].
/// - Skipped while the user is already inside the purchase flow.
/// - Respects Settings → "Show promo popups".
/// - Shown after a short delay, and only if that page is still on top, so it
///   never stacks on top of another dialog or a page the user has left.
class PurchaseBookPopupObserver extends NavigatorObserver {
  PurchaseBookPopupObserver({
    this.frequency = PurchasePopupFrequency.oncePerSession,
    this.delay = kPhysicalCopyDelay,
  });

  final PurchasePopupFrequency frequency;
  final Duration delay;

  static bool _shownThisSession = false;
  int _purchaseFlowDepth = 0;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is! PageRoute) return;
    if (route.settings.name == kPurchaseRoute) {
      _purchaseFlowDepth++;
      // Already buying — no need to prompt again this session.
      _shownThisSession = true;
      return;
    }
    if (_purchaseFlowDepth > 0) return; // basket / checkout pages
    if (previousRoute == null) return; // app's first route
    if (frequency == PurchasePopupFrequency.oncePerSession &&
        _shownThisSession) {
      return;
    }
    if (!AppConfig.enableBookPopup) return; // popup switched off
    _schedule(route);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PageRoute && route.settings.name == kPurchaseRoute) {
      _purchaseFlowDepth = (_purchaseFlowDepth - 1).clamp(0, 1 << 30);
    }
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      didPop(route, previousRoute);

  void _schedule(Route<dynamic> route) {
    Future.delayed(delay, () async {
      if (!route.isCurrent || !route.isActive) return;
      if (frequency == PurchasePopupFrequency.oncePerSession &&
          _shownThisSession) {
        return;
      }
      if (!await PreferencesService.getShowPromoPopups()) return;
      final ctx = route.navigator?.overlay?.context;
      if (ctx == null || !ctx.mounted || !route.isCurrent) return;
      _shownThisSession = true;
      await PurchaseBookDialog.show(ctx);
    });
  }
}
