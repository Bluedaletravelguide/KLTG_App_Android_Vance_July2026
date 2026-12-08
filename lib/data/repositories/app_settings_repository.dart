import 'package:kltheguide/core/json.dart';
import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/services/api_client.dart';

/// App-wide remote settings (`appAdsSettings`): `desiredVersion` and
/// `desiredBuildNumber` for the update check, and `admobrandomswitch` for
/// interstitial ads.
///
/// Replaces `fetchAdsSettings` in `services/api_service.dart` (used by
/// `main.dart` and `services/ad_coordinator.dart`).
class AppSettingsRepository {
  AppSettingsRepository({required ApiClient apiClient}) : _api = apiClient;

  final ApiClient _api;

  Future<Result<JsonMap>>? _pending;

  /// Fetched once per session and shared between callers. A failed request
  /// is not remembered, so the next call tries again.
  Future<Result<JsonMap>> getRemoteSettings() async {
    final pending = _pending ??= _load();
    final result = await pending;
    if (result is Error && identical(_pending, pending)) _pending = null;
    return result;
  }

  Future<Result<JsonMap>> _load() async {
    final result = await _api.post({'appAdsSettings': 'appAdsSettings'});
    return result.map((decoded) => jsonObject(decoded, 'appAdsSettings'));
  }
}
