import 'package:kltheguide/core/json.dart';
import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/models/points_entry.dart';
import 'package:kltheguide/data/services/api_client.dart';
import 'package:kltheguide/data/services/api_exception.dart';

/// The signed-in member's points: balance and history
/// (`appPointsBalance`, `appPointsHistory`). Read-only: points are only
/// awarded by the server.
///
/// Needs a session: the token is attached by [ApiClient]. Without one, calls
/// fail with a 401 [ApiException] and nothing is sent. A 401 from the
/// server is announced by [ApiClient.unauthorized], which `AuthRepository`
/// handles (clears the token, reports the expired session).
///
/// Not cached: the server answers `no-store`, and a stale balance must not
/// be shown as current.
class PointsRepository {
  PointsRepository({required ApiClient apiClient}) : _api = apiClient;

  /// Largest page the server returns (`KLA_POINTS_HISTORY_MAX`).
  static const int maxPageSize = 50;
  static const int defaultPageSize = 20;

  final ApiClient _api;

  /// The member's current points balance.
  Future<Result<int>> getBalance() async =>
      (await _send({'appPointsBalance': 'true'}))
          .map(PointsHistoryPage.parseBalance);

  /// One page of the member's points history, newest first. Pass
  /// [PointsHistoryPage.nextOffset] as [offset] for the next page while
  /// [PointsHistoryPage.hasMore] is true. [limit] is kept within 1–50.
  Future<Result<PointsHistoryPage>> getHistory({
    int limit = defaultPageSize,
    int offset = 0,
  }) async {
    final safeOffset = offset < 0 ? 0 : offset;
    final result = await _send({
      'appPointsHistory': 'true',
      'limit': '${limit.clamp(1, maxPageSize)}',
      'offset': '$safeOffset',
    });
    return result
        .map((json) => PointsHistoryPage.fromJson(json, offset: safeOffset));
  }

  /// POSTs with the token and checks the `{"ok": ...}` envelope. A failure
  /// carries the server's `error` message as-is, and the HTTP status.
  Future<Result<JsonMap>> _send(Map<String, String> fields) async {
    if (!_api.hasAuthToken) {
      return const Result.error(ApiException(
          ApiErrorKind.http, 'Please sign in first.',
          statusCode: 401));
    }
    final ApiResponse response;
    switch (await _api.postRaw(fields)) {
      case Ok(:final value):
        response = value;
      case Error(:final error):
        return Result.error(error);
    }

    final decoded = ApiClient.decodeJson(response.body).valueOrNull;
    final json = decoded is Map ? decoded.cast<String, dynamic>() : null;
    final serverMessage = json?['error']?.toString();

    if (response.isSuccess && json != null && jsonBool(json['ok'])) {
      return Result.ok(json);
    }
    return Result.error(ApiException(
      response.isSuccess ? ApiErrorKind.server : ApiErrorKind.http,
      (serverMessage != null && serverMessage.isNotEmpty)
          ? serverMessage
          : json == null
              ? 'Unexpected response from server (HTTP ${response.statusCode}).'
              : 'Request failed (HTTP ${response.statusCode}).',
      statusCode: response.statusCode,
    ));
  }
}
