import 'package:kltheguide/core/json.dart';
import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/models/currency_rates.dart';
import 'package:kltheguide/data/services/api_client.dart';

/// Exchange rates from open.er-api.com (free, no key).
///
/// Replaces `CurrencyService` in `services/currency_service.dart`.
class CurrencyRepository {
  CurrencyRepository({required ApiClient apiClient}) : _api = apiClient;

  final ApiClient _api;

  static final _ratesUri = Uri.parse('https://open.er-api.com/v6/latest/MYR');

  /// Rates as "1 MYR = X of that currency", keyed by currency code.
  Future<Result<Map<String, double>>> getRatesFromMyr() async {
    final result =
        await _api.getJson(_ratesUri, timeout: const Duration(seconds: 10));
    return result
        .map((decoded) => parseRatesFromMyr(jsonObject(decoded, 'Currency API')));
  }
}
