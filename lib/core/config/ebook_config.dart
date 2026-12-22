/// E-Book tab settings for this city's app: which `appEbook` categories to
/// show (the API has no category list or titles, so they live here), the
/// print price rules and the reader's cache size.
///
/// Another "The Guide" city app swaps this file.
abstract final class EbookConfig {
  /// The city's own guide. Its newest book is the "Latest edition" hero.
  static const primaryCategory = 'kltg';

  /// Every category, in display order. Codes are `appEbook`'s `category`.
  static const categories = <EbookCategory>[
    EbookCategory(code: 'kltg', title: 'KL The Guide'),
    EbookCategory(code: 'kv4l', title: 'Klang Valley 4 Locals'),
    EbookCategory(code: 'mktg', title: 'Melaka The Guide'),
    EbookCategory(code: 'tptg', title: 'Taiping The Guide'),
    EbookCategory(code: 'uztg', title: 'Uzbekistan The Guide'),
    EbookCategory(code: 'kntg', title: 'Keningau The Guide'),
    EbookCategory(code: 'twtg', title: 'Tawau The Guide'),
    EbookCategory(code: 'tbtg', title: 'Tambunan The Guide'),
    EbookCategory(code: 'hstg', title: 'Hulu Selangor The Guide'),
    EbookCategory(code: 'prtg', title: 'Perak The Guide'),
    EbookCategory(code: 'sbtg', title: 'Seremban The Guide'),
    EbookCategory(code: 'nstg', title: 'Negeri Sembilan The Guide'),
    EbookCategory(code: 'kstg', title: 'Kuala Selangor The Guide'),
    EbookCategory(code: 'klgt', title: 'Kuala Langat The Guide'),
    EbookCategory(
      code: 'OtherBooks',
      title: 'Ebooks For You',
      printPrice: PrintPrice.otherBooks,
    ),
  ];

  static EbookCategory? category(String code) {
    for (final c in categories) {
      if (c.code == code) return c;
    }
    return null;
  }

  /// Books never sold in print (as in the old Book Shop).
  static const excludedPrintTitles = {
    'Celebrating Small Towns of Seberang Perai',
  };

  /// Guest preview length when `appEbook` sends no `preview_pages`.
  static const fallbackPreviewPages = 20;

  /// "Only N left" shows when real stock is 1..this.
  static const lowStockThreshold = 5;

  /// Downloaded books kept on the device (previews and full files
  /// together); least recently opened are removed first.
  static const fileCacheMaxBytes = 500 * 1024 * 1024;
}

/// One `appEbook` category.
class EbookCategory {
  const EbookCategory({
    required this.code,
    required this.title,
    this.printPrice = PrintPrice.guide,
  });

  final String code;
  final String title;
  final PrintPrice printPrice;
}

/// Print copy price, shipping included, by delivery region. Same rules as
/// checkout (`basket_checkout_page.dart`) and the server's `appCheckout`.
class PrintPrice {
  const PrintPrice({required this.peninsular, required this.eastMalaysia});

  final double peninsular;
  final double eastMalaysia;

  /// The lowest real price, for "from RM ...".
  double get from => peninsular < eastMalaysia ? peninsular : eastMalaysia;

  static const guide = PrintPrice(peninsular: 17.90, eastMalaysia: 22.90);
  static const otherBooks = PrintPrice(peninsular: 159.90, eastMalaysia: 179.90);
}
