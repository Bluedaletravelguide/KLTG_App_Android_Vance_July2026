import 'package:flutter/material.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/data/models/ebook_item.dart';
import 'package:kltheguide/features/ebook/ebook_basket_page.dart';
import 'package:kltheguide/features/ebook/ebook_basket_view_model.dart';
import 'package:kltheguide/features/ebook/ebook_reader_page.dart';
import 'package:kltheguide/features/ebook/widgets/ebook_common.dart';
import 'package:kltheguide/services/ad_coordinator.dart';
import 'package:kltheguide/services/interstitial_ad_manager.dart';
import 'package:provider/provider.dart';

/// Opens the reader full screen (above the bottom bar), after an
/// interstitial if one is due (as the old e-book list did).
void openEbookReader(BuildContext context, EbookItem book) {
  InterstitialAdManager.instance.showThen(context, () {
    if (!context.mounted) return;
    Navigator.of(context, rootNavigator: true).push(EbookReaderPage.route(book));
  });
}

/// Opens the basket (design 29) full screen. After a successful checkout
/// it shows "Order received", as the old Book Shop did.
///
/// The route is named like the old Book Shop ([AdRouteObserver.purchaseRoute])
/// so app-open ads and the "buy the book" popup stay away from the basket
/// and checkout (e.g. when returning from the receipt picker).
Future<void> openEbookBasket(BuildContext context) async {
  final basket = context.read<EbookBasketViewModel>();
  final message = await Navigator.of(context, rootNavigator: true).push<String>(
    MaterialPageRoute(
      settings: const RouteSettings(name: AdRouteObserver.purchaseRoute),
      builder: (_) => ChangeNotifierProvider.value(
        value: basket,
        child: const EbookBasketPage(),
      ),
    ),
  );
  if (message != null && context.mounted) {
    await showOrderReceived(context, message);
  }
}

Future<void> showOrderReceived(BuildContext context, String message) {
  final c = context.tokenColors;
  final text = AppTextStyles.textTheme;
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: ebookCardColor(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      title: Text('Order received',
          textAlign: TextAlign.center,
          style: text.headlineMedium?.copyWith(color: c.onSurface)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle,
              size: 56, color: context.tokenExtraColors.success),
          const SizedBox(height: AppSpacing.md),
          Text(message,
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: c.onSurface)),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'For any enquiries, please email us at enquiry@bluedale.com.my.',
            textAlign: TextAlign.center,
            style: text.bodySmall?.copyWith(color: c.onSurfaceVariant),
          ),
        ],
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext),
          style: navyPillStyle(),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}
