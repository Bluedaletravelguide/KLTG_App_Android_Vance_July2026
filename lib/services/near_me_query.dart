/// Parses search text like "spa near me" / "food near me" into a backend
/// category key for `appNearbyPlaces`.
class NearMeQuery {
  /// Backend category key, or '' to search all categories.
  final String category;

  /// The query with "near me" removed, e.g. "spa" — used for the normal
  /// keyword-search fallback.
  final String keyword;

  const NearMeQuery({required this.category, required this.keyword});

  static final RegExp _nearMe = RegExp(r'\bnear\s*me\b', caseSensitive: false);

  static bool isNearMe(String query) => _nearMe.hasMatch(query);

  /// Category keys understood by the backend, with display names.
  static const Map<String, String> categoryNames = {
    'historical': 'Historical Sites',
    'explore': 'Explore KL',
    'kids': 'KL for Kids',
    'worship': 'Places of Worship',
    'nightlife': 'Nightlife',
    'food': 'Food',
    'shop': 'Shop',
    'spa': 'Spa',
    'medical': 'Medical Tourism',
    'stay': 'Stay',
    'beyond': 'Beyond KL',
  };

  // Keyword/synonym → category key. Multi-word phrases are checked first so
  // "things to do" or "street food" win over their single words.
  static const Map<String, String> _synonyms = {
    // historical
    'historical': 'historical', 'history': 'historical',
    'historic': 'historical', 'heritage': 'historical',
    'museum': 'historical', 'museums': 'historical',
    'monument': 'historical', 'monuments': 'historical',
    // explore
    'things to do': 'explore', 'what to do': 'explore',
    'explore': 'explore', 'attraction': 'explore', 'attractions': 'explore',
    'sightseeing': 'explore', 'sights': 'explore', 'tourist': 'explore',
    'park': 'explore', 'parks': 'explore',
    // kids
    'kids': 'kids', 'kid': 'kids', 'children': 'kids', 'child': 'kids',
    'family': 'kids', 'playground': 'kids',
    // worship
    'worship': 'worship', 'mosque': 'worship', 'mosques': 'worship',
    'masjid': 'worship', 'temple': 'worship', 'temples': 'worship',
    'church': 'worship', 'churches': 'worship', 'religious': 'worship',
    // nightlife
    'nightlife': 'nightlife', 'night life': 'nightlife', 'bar': 'nightlife',
    'bars': 'nightlife', 'club': 'nightlife', 'clubs': 'nightlife',
    'pub': 'nightlife', 'pubs': 'nightlife', 'rooftop': 'nightlife',
    // food
    'street food': 'food', 'food': 'food', 'eat': 'food', 'eats': 'food',
    'eating': 'food', 'restaurant': 'food', 'restaurants': 'food',
    'cafe': 'food', 'cafes': 'food', 'café': 'food', 'coffee': 'food',
    'dining': 'food', 'dinner': 'food', 'lunch': 'food',
    'breakfast': 'food', 'makan': 'food', 'hawker': 'food',
    // shop
    'shop': 'shop', 'shops': 'shop', 'shopping': 'shop', 'mall': 'shop',
    'malls': 'shop', 'market': 'shop', 'markets': 'shop', 'store': 'shop',
    'stores': 'shop', 'souvenir': 'shop', 'souvenirs': 'shop',
    // spa
    'spa': 'spa', 'spas': 'spa', 'massage': 'spa', 'massages': 'spa',
    'reflexology': 'spa', 'wellness': 'spa',
    // medical
    'medical': 'medical', 'clinic': 'medical', 'clinics': 'medical',
    'hospital': 'medical', 'hospitals': 'medical', 'doctor': 'medical',
    'dental': 'medical', 'dentist': 'medical', 'health': 'medical',
    // stay
    'stay': 'stay', 'hotel': 'stay', 'hotels': 'stay', 'hostel': 'stay',
    'hostels': 'stay', 'accommodation': 'stay', 'homestay': 'stay',
    'resort': 'stay', 'resorts': 'stay', 'lodging': 'stay',
    'place to stay': 'stay', 'places to stay': 'stay',
    // beyond
    'beyond kl': 'beyond', 'beyond': 'beyond', 'day trip': 'beyond',
    'outside kl': 'beyond',
  };

  static NearMeQuery parse(String query) {
    final keyword = query
        .replaceAll(_nearMe, ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    final text = keyword.toLowerCase();
    if (text.isEmpty) return const NearMeQuery(category: '', keyword: '');

    final phrases = _synonyms.keys.toList()
      ..sort((a, b) => b.length.compareTo(a.length));
    for (final phrase in phrases) {
      final pattern = RegExp('(^|\\W)${RegExp.escape(phrase)}(\$|\\W)');
      if (pattern.hasMatch(text)) {
        return NearMeQuery(category: _synonyms[phrase]!, keyword: keyword);
      }
    }
    // Unrecognised category word ("pizza near me"): search all categories.
    return NearMeQuery(category: '', keyword: keyword);
  }
}
