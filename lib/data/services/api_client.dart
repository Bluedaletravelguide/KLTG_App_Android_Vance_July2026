import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/services/api_exception.dart';

/// The raw answer to a request: status code and body, not yet decoded.
class ApiResponse {
  const ApiResponse(this.statusCode, this.body);

  final int statusCode;
  final String body;

  bool get isSuccess => statusCode >= 200 && statusCode < 300;
}

/// The one place the app makes HTTP calls.
///
/// The backend is a single PHP endpoint ([defaultBaseUrl]) that takes
/// form-encoded POST fields and picks the handler from the field name, for
/// example `{'appShop': 'true'}`. [getJson] covers the third-party JSON APIs
/// (weather, currency rates, Blogger).
///
/// Auth: when [authToken] is set, every backend request ([post], [postRaw],
/// [postMultipart]) carries it as an `Authorization: Bearer` header and as a
/// `token` POST field (some hosts strip the header). [getJson] never sends
/// it, as it calls third-party APIs. A 401 answer to a request that carried
/// the token is announced on [unauthorized].
///
/// No method throws: every failure (no connection, timeout, non-2xx status,
/// malformed JSON) comes back as a `Result.error` holding an [ApiException].
///
/// Replaces the HTTP code in `services/api_service.dart`,
/// `services/weather_service.dart`, `services/currency_service.dart`,
/// `voucher.dart` (`fetchVouchers`), `blog_page.dart` (`_fetchBlogPage`) and
/// `basket_checkout_page.dart` (`_submitOrder`).
class ApiClient {
  ApiClient({
    http.Client? httpClient,
    Uri? baseUri,
    this.defaultTimeout = const Duration(seconds: 15),
  })  : _http = httpClient ?? http.Client(),
        baseUri = baseUri ?? Uri.parse(defaultBaseUrl);

  static const String defaultBaseUrl =
      'https://www.kltheguide.com.my/admin/functions.php';

  static const Map<String, String> defaultHeaders = {
    'Accept': 'application/json',
  };

  final http.Client _http;
  final Uri baseUri;
  final Duration defaultTimeout;

  final StreamController<void> _unauthorized =
      StreamController<void>.broadcast();

  /// The signed-in member's token, attached to backend requests while set.
  /// Kept in step with secure storage by `AuthRepository`.
  String? authToken;

  bool get hasAuthToken => authToken != null && authToken!.isNotEmpty;

  /// Fires when a request that carried [authToken] was answered with
  /// HTTP 401, meaning the session has expired or was revoked.
  Stream<void> get unauthorized => _unauthorized.stream;

  /// POSTs form [fields] to the backend and decodes the JSON response.
  /// A non-2xx status is an error.
  Future<Result<Object?>> post(
    Map<String, String> fields, {
    Duration? timeout,
  }) async {
    final response = await postRaw(fields, timeout: timeout);
    return switch (response) {
      Ok(:final value) => _decodeChecked(value),
      Error(:final error) => Result.error(error),
    };
  }

  /// POSTs form [fields] and returns the raw response whatever its status,
  /// for callers that read the body of a non-2xx response or that do not
  /// expect JSON back.
  ///
  /// [listFields] are sent as repeated `name[]=value` pairs, the form PHP
  /// reads as an array. Pass `sendToken: false` for calls that must not
  /// carry the current token (sign-in and registration).
  ///
  /// Pass `reportUnauthorized: false` for calls where a 401 means something
  /// else than an expired session (a wrong password when deleting the
  /// account), so it is not announced on [unauthorized].
  Future<Result<ApiResponse>> postRaw(
    Map<String, String> fields, {
    Map<String, List<String>> listFields = const {},
    bool sendToken = true,
    bool reportUnauthorized = true,
    Duration? timeout,
  }) {
    final withToken = sendToken && hasAuthToken;
    final allFields = withToken ? {...fields, 'token': authToken!} : fields;
    final headers = _headers(withToken);
    final Object body;
    if (listFields.isEmpty) {
      body = allFields;
    } else {
      headers['Content-Type'] =
          'application/x-www-form-urlencoded; charset=utf-8';
      body = _encodeForm(allFields, listFields);
    }
    return _guard(
      () => _http.post(baseUri, headers: headers, body: body),
      timeout,
      tokenSent: withToken && reportUnauthorized,
    );
  }

  /// POSTs a multipart form (form [fields] plus file uploads) and returns the
  /// raw response whatever its status. Uploads default to a 60s timeout.
  Future<Result<ApiResponse>> postMultipart(
    Map<String, String> fields, {
    List<http.MultipartFile> files = const [],
    Duration timeout = const Duration(seconds: 60),
  }) {
    final withToken = hasAuthToken;
    final request = http.MultipartRequest('POST', baseUri)
      ..headers.addAll(_headers(withToken))
      ..fields.addAll(fields)
      ..files.addAll(files);
    if (withToken) request.fields['token'] = authToken!;
    return _guard(
      () async => http.Response.fromStream(await _http.send(request)),
      timeout,
      tokenSent: withToken,
    );
  }

  /// GETs an absolute [uri] (a third-party API) and decodes the JSON
  /// response. A non-2xx status is an error.
  Future<Result<Object?>> getJson(Uri uri, {Duration? timeout}) async {
    final response = await _guard(
      () => _http.get(uri, headers: defaultHeaders),
      timeout,
    );
    return switch (response) {
      Ok(:final value) => _decodeChecked(value),
      Error(:final error) => Result.error(error),
    };
  }

  /// Decodes [body] as JSON, tolerating a leading byte-order mark and
  /// surrounding whitespace, which the PHP backend sometimes emits.
  static Result<Object?> decodeJson(String body) {
    final normalized = body.replaceFirst('﻿', '').trim();
    try {
      return Result.ok(jsonDecode(normalized));
    } on FormatException catch (e) {
      return Result.error(ApiException(
        ApiErrorKind.badResponse,
        'Response is not valid JSON',
        cause: e,
      ));
    }
  }

  /// Closes the underlying HTTP client. Called when the provider is disposed.
  void close() {
    _http.close();
    _unauthorized.close();
  }

  Map<String, String> _headers(bool withToken) => {
        ...defaultHeaders,
        if (withToken) 'Authorization': 'Bearer $authToken',
      };

  static String _encodeForm(
    Map<String, String> fields,
    Map<String, List<String>> listFields,
  ) {
    String enc(String v) => Uri.encodeQueryComponent(v);
    return [
      for (final e in fields.entries) '${enc(e.key)}=${enc(e.value)}',
      for (final e in listFields.entries)
        for (final v in e.value) '${enc('${e.key}[]')}=${enc(v)}',
    ].join('&');
  }

  Result<Object?> _decodeChecked(ApiResponse response) {
    if (!response.isSuccess) {
      return Result.error(ApiException(
        ApiErrorKind.http,
        'Request failed',
        statusCode: response.statusCode,
      ));
    }
    return decodeJson(response.body);
  }

  Future<Result<ApiResponse>> _guard(
    Future<http.Response> Function() send,
    Duration? timeout, {
    bool tokenSent = false,
  }) async {
    try {
      final res = await send().timeout(timeout ?? defaultTimeout);
      if (tokenSent && res.statusCode == 401 && !_unauthorized.isClosed) {
        _unauthorized.add(null);
      }
      return Result.ok(ApiResponse(res.statusCode, res.body));
    } on TimeoutException catch (e) {
      return Result.error(
          ApiException(ApiErrorKind.timeout, 'Request timed out', cause: e));
    } on http.ClientException catch (e) {
      return Result.error(
          ApiException(ApiErrorKind.network, e.message, cause: e));
    } on Exception catch (e) {
      // SocketException, HandshakeException and other I/O failures.
      return Result.error(
          ApiException(ApiErrorKind.network, e.toString(), cause: e));
    }
  }
}
