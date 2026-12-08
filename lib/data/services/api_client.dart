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
  Future<Result<ApiResponse>> postRaw(
    Map<String, String> fields, {
    Duration? timeout,
  }) {
    return _guard(
      () => _http.post(baseUri, headers: defaultHeaders, body: fields),
      timeout,
    );
  }

  /// POSTs a multipart form (form [fields] plus file uploads) and returns the
  /// raw response whatever its status. Uploads default to a 60s timeout.
  Future<Result<ApiResponse>> postMultipart(
    Map<String, String> fields, {
    List<http.MultipartFile> files = const [],
    Duration timeout = const Duration(seconds: 60),
  }) {
    final request = http.MultipartRequest('POST', baseUri)
      ..headers.addAll(defaultHeaders)
      ..fields.addAll(fields)
      ..files.addAll(files);
    return _guard(
      () async => http.Response.fromStream(await _http.send(request)),
      timeout,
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
  void close() => _http.close();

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
    Duration? timeout,
  ) async {
    try {
      final res = await send().timeout(timeout ?? defaultTimeout);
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
