import 'dart:io';

import 'package:url_launcher/url_launcher.dart';

/// Opens a place in the device's Maps app.
///
/// Prefers an explicit maps link from the API (e.g. `locationurl`). If there
/// is none, or the stored value is a plain address rather than a URL, it
/// falls back to a Maps search for that address — Apple Maps on iOS, Google
/// Maps (app if installed, otherwise browser) everywhere else.
class MapsService {
  static bool _isUrl(String value) {
    final uri = Uri.tryParse(value.trim());
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https' || uri.scheme == 'geo');
  }

  static Future<bool> open({String address = '', String mapsUrl = ''}) async {
    final candidates = <Uri>[];
    if (mapsUrl.trim().isNotEmpty && _isUrl(mapsUrl)) {
      candidates.add(Uri.parse(mapsUrl.trim()));
    }
    // Some rows store the link in the address field itself.
    if (address.trim().isNotEmpty && _isUrl(address)) {
      candidates.add(Uri.parse(address.trim()));
    }
    final query = address.trim();
    if (query.isNotEmpty && !_isUrl(query)) {
      final encoded = Uri.encodeComponent(query);
      if (Platform.isIOS) {
        candidates.add(Uri.parse('https://maps.apple.com/?q=$encoded'));
      } else {
        candidates.add(Uri.parse('geo:0,0?q=$encoded'));
      }
      candidates.add(Uri.parse(
          'https://www.google.com/maps/search/?api=1&query=$encoded'));
    }

    for (final uri in candidates) {
      try {
        if (await launchUrl(uri, mode: LaunchMode.externalApplication)) {
          return true;
        }
      } catch (_) {
        // Try the next candidate.
      }
    }
    return false;
  }

  /// The text to show for a location: the address if it's human-readable,
  /// otherwise empty (a raw URL isn't a useful thing to display).
  static String displayAddress(String address) =>
      _isUrl(address) ? '' : address.trim();
}
