/// A decoded JSON object.
typedef JsonMap = Map<String, dynamic>;

/// Reads [key] from [json] as a string; missing or null values become ''.
String jsonString(JsonMap json, String key) => (json[key] ?? '').toString();

/// Casts a decoded JSON value to a list of objects, dropping anything that
/// is not an object. Returns an empty list when [decoded] is not a list.
List<JsonMap> jsonObjectList(Object? decoded) => decoded is List
    ? decoded.whereType<Map>().map((e) => e.cast<String, dynamic>()).toList()
    : <JsonMap>[];

/// Casts a decoded JSON value to an object, or throws [FormatException].
JsonMap jsonObject(Object? decoded, String what) {
  if (decoded is Map) return decoded.cast<String, dynamic>();
  throw FormatException('$what returned an unexpected shape');
}

/// Reads a JSON boolean the PHP backend may send as `true`, `1` or `"1"`.
bool jsonBool(Object? value) => switch (value) {
      bool b => b,
      num n => n != 0,
      String s => s == '1' || s.toLowerCase() == 'true',
      _ => false,
    };
