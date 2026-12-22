import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:kltheguide/data/models/place.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Saved places, in the app's existing bookmarks storage (the one the blog
/// and `BookmarkPage` use): a `bookmarks` string list of JSON entries, each
/// with an `id`, plus a `<id>` bool flag.
///
/// A place entry is [Place.toJson] plus `type: "place"`, its [bookmarkId]
/// as `id`, and its photos as `images: [{url}]` (the blog posts' shape, so
/// `BookmarkPage` can show them like any entry).
class BookmarkRepository {
  BookmarkRepository({Future<SharedPreferences> Function()? preferences})
      : _preferences = preferences ?? SharedPreferences.getInstance;

  final Future<SharedPreferences> Function() _preferences;

  static const _key = 'bookmarks';

  /// Marks a place entry among the bookmarks.
  static const placeType = 'place';

  /// The bookmark id of [place]; prefixed, so it never matches a blog
  /// post's numeric id.
  static String bookmarkId(Place place) => 'place:${place.id}';

  /// Whether [entry] (a decoded bookmark) is a saved place.
  static bool isPlaceEntry(Object? entry) =>
      entry is Map && entry['type'] == placeType;

  static Map<String, Object?> encodePlace(Place place) => {
        ...place.toJson(),
        'images': [
          for (final url in place.images) {'url': url},
        ],
        'type': placeType,
        'id': bookmarkId(place),
      };

  Future<bool> isSaved(Place place) async {
    final id = bookmarkId(place);
    return (await _entries()).any((e) => e['id']?.toString() == id);
  }

  /// Saves or removes [place]; returns whether it is now saved.
  Future<bool> setSaved(Place place, {required bool saved}) async {
    final prefs = await _preferences();
    final id = bookmarkId(place);
    final raw = prefs.getStringList(_key) ?? <String>[];
    final kept = [
      for (final s in raw)
        if (_idOf(s) != id) s,
    ];
    if (saved) kept.add(jsonEncode(encodePlace(place)));
    await prefs.setStringList(_key, kept);
    await prefs.setBool(id, saved);
    return saved;
  }

  /// How many bookmarks are saved (places and blog posts: the Saved page
  /// lists both).
  Future<int> count() async => (await _entries()).length;

  Future<List<Map<String, Object?>>> _entries() async {
    final prefs = await _preferences();
    return [
      for (final s in prefs.getStringList(_key) ?? const <String>[])
        if (_decode(s) case final Map<String, Object?> entry) entry,
    ];
  }

  static String? _idOf(String raw) => _decode(raw)?['id']?.toString();

  static Map<String, Object?>? _decode(String raw) {
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map ? decoded.cast<String, Object?>() : null;
    } on FormatException catch (e) {
      debugPrint('BookmarkRepository: unreadable entry: $e');
      return null;
    }
  }
}
