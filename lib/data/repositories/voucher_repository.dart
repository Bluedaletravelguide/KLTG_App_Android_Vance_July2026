import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/models/voucher.dart';
import 'package:kltheguide/data/services/api_client.dart';

/// Promotional vouchers.
///
/// Replaces `fetchVouchers` in `voucher.dart` (also called from `main.dart`
/// for the new-voucher popup).
class VoucherRepository {
  VoucherRepository({required ApiClient apiClient}) : _api = apiClient;

  final ApiClient _api;

  /// All current vouchers. Not cached, as before.
  Future<Result<List<Voucher>>> getVouchers() async {
    final result = await _api.post({'fetch_vouchers': 'true'});
    return result.map((decoded) {
      if (decoded is! List) {
        throw const FormatException('fetch_vouchers returned an unexpected shape');
      }
      return decoded
          .whereType<Map>()
          .map((e) => Voucher.fromJson(e.cast<String, dynamic>()))
          .toList();
    });
  }
}
