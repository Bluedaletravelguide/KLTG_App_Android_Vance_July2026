/// One travel-tips card (`appHighlightsTravelTips`): `{image, link}`, keyed
/// by its content key (weather, timezone, currency, visa…).
class TravelTip {
  const TravelTip({required this.image, required this.link});

  /// Card image URL; may be empty (the page then shows an icon banner).
  final String image;

  /// Where the card links to; may be empty.
  final String link;

  factory TravelTip.fromJson(Map<String, dynamic> json) => TravelTip(
        image: (json['image'] ?? '').toString(),
        link: (json['link'] ?? '').toString(),
      );

  @override
  String toString() => 'TravelTip($image, $link)';
}
