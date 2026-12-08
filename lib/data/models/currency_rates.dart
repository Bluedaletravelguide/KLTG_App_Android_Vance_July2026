/// Currencies offered first in the converter.
const List<String> commonCurrencyCodes = [
  'USD', 'EUR', 'GBP', 'SGD', 'AUD', 'CNY', 'JPY', 'THB', 'IDR', 'INR',
];

/// Parses an open.er-api.com `latest/MYR` response into
/// "1 MYR = X of that currency" rates. Throws if the API reports an error.
Map<String, double> parseRatesFromMyr(Map<String, dynamic> decoded) {
  if (decoded['result'] != 'success') {
    throw Exception('Currency API returned an error');
  }
  final rates = (decoded['rates'] as Map).cast<String, dynamic>();
  return rates.map((code, value) => MapEntry(code, (value as num).toDouble()));
}
