// Helpers for the free-text addresses the CMS sends.

/// Place names too general to tell places apart: the country, KL itself
/// and the states. Skipped when looking for a short location, unless
/// nothing more specific is left.
const _generalPlaces = {
  'malaysia',
  'kuala lumpur',
  'wilayah persekutuan',
  'wilayah persekutuan kuala lumpur',
  'federal territory of kuala lumpur',
  'w.p. kuala lumpur',
  'wp kuala lumpur',
  'selangor',
  'selangor darul ehsan',
  'johor',
  'kedah',
  'kelantan',
  'melaka',
  'malacca',
  'negeri sembilan',
  'pahang',
  'penang',
  'pulau pinang',
  'perak',
  'perlis',
  'sabah',
  'sarawak',
  'terengganu',
  'putrajaya',
  'labuan',
};

/// The most specific area named in [address]: "Jalan Alor, Bukit Bintang,
/// 50200 Kuala Lumpur" gives "Bukit Bintang". Reads the comma-separated
/// parts from the end, skips postcodes, numbered parts ("Lot 3", "No. 12")
/// and general places (KL, states, Malaysia). Falls back to the last
/// general place other than Malaysia ("Kuala Lumpur"), else ''.
String shortLocationOf(String address) {
  final text = address.trim();
  if (text.isEmpty || text.startsWith('http')) return '';

  final parts = text
      .split(RegExp(r'[,\n]'))
      .map((p) => p.replaceAll(RegExp(r'\b\d{5}\b'), '').trim())
      .map((p) => p.replaceAll(RegExp(r'\.$'), '').trim())
      .where((p) => p.isNotEmpty)
      .toList();

  String? general;
  for (final part in parts.reversed) {
    final lower = part.toLowerCase();
    if (_generalPlaces.contains(lower)) {
      if (lower != 'malaysia') general ??= part;
      continue;
    }
    if (RegExp(r'\d').hasMatch(part)) continue;
    return part;
  }
  return general ?? '';
}
