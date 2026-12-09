import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:kltheguide/core/json.dart';
import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/services/api_client.dart';

/// The server answered and refused the order; [message] says why and can be
/// shown to the user.
class OrderRejectedException implements Exception {
  const OrderRejectedException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// The upload finished but the response could not be read, so the order
/// may or may not have been recorded. The user should check their email
/// before trying again, to avoid a duplicate order.
class OrderUnconfirmedException implements Exception {
  const OrderUnconfirmedException();

  @override
  String toString() =>
      'The order may have been received. Check your email before trying again.';
}

/// One line of a basket checkout.
typedef OrderLine = ({int ebookId, int quantity});

/// Book orders with an uploaded payment receipt.
///
/// Replaces `submitOrder` in `services/api_service.dart` and `_submitOrder`
/// with `_decodeCheckoutResponse` in `basket_checkout_page.dart`.
class OrderRepository {
  OrderRepository({required ApiClient apiClient}) : _api = apiClient;

  final ApiClient _api;

  static const _bookOrderFallback =
      'We could not record your order. Please try again or contact us.';

  /// Single-product order (`appBookOrder`), used by `checkout_page.dart`.
  /// Returns the server's confirmation message.
  Future<Result<String>> submitBookOrder({
    required String name,
    required String email,
    required String phone,
    required String address,
    required String product,
    required int quantity,
    required double unitPrice,
    required String receiptPath,
  }) async {
    final http.MultipartFile receipt;
    try {
      receipt = await http.MultipartFile.fromPath('receipt', receiptPath);
    } on Exception catch (e) {
      return Result.error(e);
    }

    final result = await _api.postMultipart({
      'appBookOrder': '1',
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'product': product,
      'quantity': quantity.toString(),
      'unit_price': unitPrice.toStringAsFixed(2),
    }, files: [receipt]);

    switch (result) {
      case Error(:final error):
        return Result.error(error);
      case Ok(value: final response):
        final body = ApiClient.decodeJson(response.body).valueOrNull;
        final json = body is Map ? body.cast<String, dynamic>() : null;
        final message = json?['message']?.toString() ?? _bookOrderFallback;
        if (response.statusCode == 200 && json?['success'] == true) {
          return Result.ok(message);
        }
        return Result.error(OrderRejectedException(message));
    }
  }

  /// Multi-book basket order (`appCheckout`), used by
  /// `basket_checkout_page.dart`. Returns the server's confirmation message.
  ///
  /// Fails with [OrderUnconfirmedException] when the response cannot be read
  /// and with [OrderRejectedException] when the server refused the order.
  Future<Result<String>> submitBasketCheckout({
    required List<OrderLine> lines,
    required String name,
    required String email,
    required String phone,
    required String address,
    required String state,
    required String postcode,
    required List<int> receiptBytes,
    required String receiptFilename,
  }) async {
    if (lines.any((line) => line.ebookId <= 0)) {
      return const Result.error(
          OrderRejectedException('A basket item is missing its book ID.'));
    }

    final result = await _api.postMultipart({
      'appCheckout': 'true',
      'items': jsonEncode([
        for (final line in lines)
          {'ebook_id': line.ebookId, 'quantity': line.quantity},
      ]),
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'state': state,
      'postcode': postcode,
    }, files: [
      http.MultipartFile.fromBytes('receipt', receiptBytes,
          filename: receiptFilename),
    ]);

    switch (result) {
      case Error(:final error):
        return Result.error(error);
      case Ok(value: final response):
        final json = _decodeCheckoutResponse(response.body);
        if (json == null) {
          return const Result.error(OrderUnconfirmedException());
        }
        if (json['success'] != true) {
          return Result.error(OrderRejectedException(
            (json['message'] ??
                    json['error'] ??
                    'Order submission failed (HTTP ${response.statusCode}).')
                .toString(),
          ));
        }
        return Result.ok(
          (json['message'] ?? 'Your order was submitted successfully.')
              .toString(),
        );
    }
  }

  // The checkout handler can print PHP notices around its JSON answer. Try
  // the whole body first, then any {"success": ...} object found inside it.
  static JsonMap? _decodeCheckoutResponse(String body) {
    final normalized = body.replaceFirst('﻿', '').trim();
    final candidates = <String>[normalized];
    final responseObjects = RegExp(
      r'\{[^{}]*"success"\s*:\s*(?:true|false)[^{}]*\}',
      dotAll: true,
    );
    candidates.addAll(
      responseObjects.allMatches(normalized).map((match) => match.group(0)!),
    );

    for (final candidate in candidates) {
      try {
        final decoded = jsonDecode(candidate);
        if (decoded is Map) return decoded.cast<String, dynamic>();
      } on FormatException {
        continue;
      }
    }
    return null;
  }
}
