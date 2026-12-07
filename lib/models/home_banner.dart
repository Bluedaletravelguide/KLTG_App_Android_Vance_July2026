/// One slide of the Home banner carousel (`appHomeBanners` API action).
class HomeBanner {
  final String name;
  final String filename;

  /// Full image URL.
  final String image;

  /// Where a tap goes (opened in the external browser); null = not tappable.
  final String? url;

  const HomeBanner({
    required this.name,
    required this.filename,
    required this.image,
    this.url,
  });

  factory HomeBanner.fromJson(Map<String, dynamic> json) {
    final url = json['url']?.toString().trim();
    return HomeBanner(
      name: (json['name'] ?? '').toString(),
      filename: (json['filename'] ?? '').toString(),
      image: (json['image'] ?? '').toString().trim(),
      url: (url == null || url.isEmpty) ? null : url,
    );
  }
}
