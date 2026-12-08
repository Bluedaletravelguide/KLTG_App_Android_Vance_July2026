/// Why an [ApiException] happened, so the UI can choose what to show (for
/// example an "offline" message for [network] and [timeout]).
enum ApiErrorKind {
  /// No connection, DNS failure, connection reset and similar.
  network,

  /// The request did not finish within its timeout.
  timeout,

  /// The server answered with a non-2xx status code.
  http,

  /// The response body was not the JSON shape that was expected.
  badResponse,

  /// The server answered, but reported a failure in its response body.
  server,
}

/// A failed API call. Returned inside a `Result.error`, never thrown out of
/// `ApiClient` or a repository.
class ApiException implements Exception {
  const ApiException(
    this.kind,
    this.message, {
    this.statusCode,
    this.cause,
  });

  final ApiErrorKind kind;
  final String message;

  /// The HTTP status code, when the server answered.
  final int? statusCode;

  /// The underlying exception, if any.
  final Object? cause;

  bool get isConnectivityProblem =>
      kind == ApiErrorKind.network || kind == ApiErrorKind.timeout;

  @override
  String toString() {
    final status = statusCode != null ? ' (HTTP $statusCode)' : '';
    return 'ApiException.${kind.name}$status: $message';
  }
}
