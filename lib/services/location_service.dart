import 'package:geolocator/geolocator.dart';

/// Why the user's location couldn't be obtained, with a friendly message.
class LocationFailure implements Exception {
  final String message;
  const LocationFailure(this.message);

  @override
  String toString() => message;
}

/// One-shot location lookup for "near me" search. Permission is requested
/// here — i.e. only when the user actually runs a "near me" search, never on
/// app launch.
class LocationService {
  static Future<Position> getCurrentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationFailure(
          'Location is turned off. Turn on GPS to see places near you.');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw const LocationFailure(
          'Location permission was denied, so we can\'t show places near you.');
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationFailure(
          'Location access is blocked. Enable it in your phone\'s Settings to search near you.');
    }

    try {
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 15),
      );
    } catch (_) {
      // Weak GPS fix (e.g. indoors): a recent last-known position is still
      // plenty accurate for a 5 km radius.
      final last = await Geolocator.getLastKnownPosition();
      if (last != null) return last;
      throw const LocationFailure(
          'We couldn\'t get your location. Please try again.');
    }
  }
}
