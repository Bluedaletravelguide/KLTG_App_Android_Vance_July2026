/// One place returned by the `appNearbyPlaces` endpoint.
///
/// `title`, `category`, `lat`, `lng` and `distanceKm` are always present;
/// every other field may be null in the API response and is normalised to an
/// empty string here so the UI never has to null-check.
class NearbyPlace {
  final String title;
  final String category;
  final String image;
  final String location;
  final String locationUrl;
  final String hours;
  final String phone;
  final String website;
  final double lat;
  final double lng;
  final double distanceKm;

  const NearbyPlace({
    required this.title,
    required this.category,
    required this.lat,
    required this.lng,
    required this.distanceKm,
    this.image = '',
    this.location = '',
    this.locationUrl = '',
    this.hours = '',
    this.phone = '',
    this.website = '',
  });

  /// Throws [FormatException] if a required field is missing or invalid.
  factory NearbyPlace.fromJson(Map<String, dynamic> json) {
    final title = _str(json['title']);
    final category = _str(json['category']);
    final lat = _num(json['lat']);
    final lng = _num(json['lng']);
    final distance = _num(json['distance_km']);
    if (title.isEmpty || lat == null || lng == null || distance == null) {
      throw FormatException('Invalid nearby place: $json');
    }
    return NearbyPlace(
      title: title,
      category: category,
      lat: lat,
      lng: lng,
      distanceKm: distance,
      image: _str(json['image']),
      location: _str(json['location']),
      locationUrl: _str(json['locationurl']),
      hours: _str(json['hours']),
      phone: _str(json['phone']),
      website: _str(json['website']),
    );
  }

  /// "850 m" under 1 km, otherwise "1.2 km".
  String get distanceLabel => distanceKm < 1
      ? '${(distanceKm * 1000).round()} m'
      : '${distanceKm.toStringAsFixed(1)} km';

  /// Google Maps link: the place's own `locationurl` if it has one,
  /// otherwise a pin at its coordinates.
  String get mapsLink => locationUrl.isNotEmpty
      ? locationUrl
      : 'https://www.google.com/maps/search/?api=1&query=$lat,$lng';

  static String _str(dynamic v) => v == null ? '' : v.toString().trim();

  static double? _num(dynamic v) {
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v.trim());
    return null;
  }
}

/// Full `appNearbyPlaces` response.
class NearbyPlacesResult {
  /// True when nothing was within the radius and the backend returned the
  /// nearest places instead.
  final bool fallback;
  final double radiusKm;
  final int count;
  final List<NearbyPlace> results;
  final List<String> skippedTables;

  const NearbyPlacesResult({
    required this.fallback,
    required this.radiusKm,
    required this.count,
    required this.results,
    required this.skippedTables,
  });

  factory NearbyPlacesResult.fromJson(Map<String, dynamic> json) {
    final places = <NearbyPlace>[];
    final raw = json['results'];
    if (raw is List) {
      for (final e in raw) {
        if (e is! Map) continue;
        try {
          places.add(NearbyPlace.fromJson(e.cast<String, dynamic>()));
        } on FormatException {
          // Skip a malformed row rather than failing the whole search.
        }
      }
    }
    final skipped = json['skipped_tables'];
    return NearbyPlacesResult(
      fallback: json['fallback'] == true || json['fallback'] == 1,
      radiusKm: NearbyPlace._num(json['radius_km']) ?? 5,
      count: (NearbyPlace._num(json['count']) ?? places.length).toInt(),
      results: places,
      skippedTables: skipped is List
          ? skipped.map((e) => e.toString()).toList()
          : const [],
    );
  }
}
