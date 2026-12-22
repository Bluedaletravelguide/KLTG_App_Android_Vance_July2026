/// One book in an e-book category (`appEbook` API action).
///
/// Items come in the server's order (`ORDER BY ebook_name DESC`). Newer
/// servers also send `id`, `preview_pages`, `page_count`, `file_size` and
/// `ebook_year_published`; each may be null or missing, so those fields are
/// nullable here and never replaced by made-up values.
class EbookItem {
  const EbookItem({
    required this.title,
    required this.pdfUrl,
    required this.image,
    required this.stockQuantity,
    this.id,
    this.category = '',
    this.previewPages,
    this.pageCount,
    this.fileSize,
    this.yearPublished,
  });

  final String title;

  /// The PDF to read; empty for print-only books.
  final String pdfUrl;

  /// Cover image URL.
  final String image;

  /// Print copies in stock (0 = sold out).
  final int stockQuantity;

  /// `ebook_id` (sent as `id`, or `ebook_id` by older servers): needed for
  /// `appEbookFile` and the basket. Null when missing.
  final int? id;

  /// The `appEbook` category code this item was loaded from.
  final String category;

  /// Pages a guest may read.
  final int? previewPages;
  final int? pageCount;

  /// Size of the full PDF in bytes.
  final int? fileSize;
  final int? yearPublished;

  bool get canRead => pdfUrl.isNotEmpty;
  bool get inStock => stockQuantity > 0;

  factory EbookItem.fromJson(
    Map<String, dynamic> json, {
    String category = '',
  }) =>
      EbookItem(
        title: '${json['title'] ?? ''}'.trim(),
        pdfUrl: '${json['content'] ?? ''}'.trim(),
        image: '${json['image'] ?? ''}'.trim(),
        stockQuantity: _positive(json['stock_quantity']) ?? 0,
        id: _positive(json['id'] ?? json['ebook_id']),
        category: category,
        previewPages: _positive(json['preview_pages']),
        pageCount: _positive(json['page_count']),
        fileSize: _positive(json['file_size']),
        yearPublished: _positive(json['ebook_year_published']),
      );

  static List<EbookItem> parseList(Object? decoded, {String category = ''}) {
    if (decoded is! List) {
      throw const FormatException('appEbook returned an unexpected shape');
    }
    return decoded
        .whereType<Map>()
        .map((e) =>
            EbookItem.fromJson(e.cast<String, dynamic>(), category: category))
        .where((e) => e.title.isNotEmpty)
        .toList();
  }

  /// The newest of [items]: highest `ebook_year_published`, then highest
  /// `id`. Items without a year rank below those with one, and without an
  /// id below those with one; on a full tie the earlier item (server order)
  /// wins. Null when [items] is empty.
  static EbookItem? newestOf(Iterable<EbookItem> items) {
    EbookItem? best;
    for (final item in items) {
      if (best == null || compareNewest(item, best) > 0) best = item;
    }
    return best;
  }

  /// Positive when [a] is newer than [b] (see [newestOf]).
  static int compareNewest(EbookItem a, EbookItem b) {
    final byYear = _compareNullable(a.yearPublished, b.yearPublished);
    if (byYear != 0) return byYear;
    return _compareNullable(a.id, b.id);
  }

  static int _compareNullable(int? a, int? b) {
    if (a == b) return 0;
    if (a == null) return -1;
    if (b == null) return 1;
    return a.compareTo(b);
  }

  static int? _positive(Object? value) {
    final n = value is num ? value.toInt() : int.tryParse('${value ?? ''}');
    return n != null && n > 0 ? n : null;
  }
}
