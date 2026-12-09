import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:kltheguide/data/models/currency_rates.dart';

// commonCurrencyCodes and the rate parsing moved to
// data/models/currency_rates.dart (shared with CurrencyRepository);
// re-exported so existing imports keep working.
export 'package:kltheguide/data/models/currency_rates.dart'
    show commonCurrencyCodes;

// open.er-api.com is a free, keyless currency-rate API (same "no signup"
// tier open-meteo already uses for weather in this app).
const String _kCurrencyApiUrl = 'https://open.er-api.com/v6/latest/MYR';

class CurrencyService {
  // Rate is "1 MYR = X of that currency".
  static Future<Map<String, double>> fetchRatesFromMYR() async {
    final res = await http.get(Uri.parse(_kCurrencyApiUrl)).timeout(const Duration(seconds: 10));
    if (res.statusCode != 200) {
      throw Exception('Currency request failed: ${res.statusCode}');
    }
    return parseRates(jsonDecode(res.body) as Map<String, dynamic>);
  }

  static Map<String, double> parseRates(Map<String, dynamic> decoded) =>
      parseRatesFromMyr(decoded);
}
