/// One book in an e-book category (`appEbook` API action).
///
/// The server sends no publication date: items come in its own order
/// (`ORDER BY ebook_name DESC`).
class EbookItem {
  const EbookItem({
    required this.title,
    required this.pdfUrl,
    required this.image,
    required this.stockQuantity,
  });

  final String title;

  /// The PDF to read; empty for print-only books.
  final String pdfUrl;

  /// Cover image URL.
  final String image;
  final int stockQuantity;

  bool get canRead => pdfUrl.isNotEmpty;

  factory EbookItem.fromJson(Map<String, dynamic> json) => EbookItem(
        title: '${json['title'] ?? ''}'.trim(),
        pdfUrl: '${json['content'] ?? ''}'.trim(),
        image: '${json['image'] ?? ''}'.trim(),
        stockQuantity: int.tryParse('${json['stock_quantity'] ?? ''}') ?? 0,
      );

  static List<EbookItem> parseList(Object? decoded) {
    if (decoded is! List) {
      throw const FormatException('appEbook returned an unexpected shape');
    }
    return decoded
        .whereType<Map>()
        .map((e) => EbookItem.fromJson(e.cast<String, dynamic>()))
        .where((e) => e.title.isNotEmpty)
        .toList();
  }
}
