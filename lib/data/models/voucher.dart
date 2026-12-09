/// A promotional voucher (`fetch_vouchers` API action).
///
/// Successor of `VoucherData` in `voucher.dart`.
class Voucher {
  const Voucher({
    required this.code,
    required this.title,
    required this.image,
    required this.expiryDate,
  });

  /// The voucher's identifier, also used to detect newly published vouchers.
  final String code;
  final String title;
  final String image;
  final String expiryDate;

  factory Voucher.fromJson(Map<String, dynamic> json) => Voucher(
        code: (json['voucher'] ?? '').toString(),
        title: (json['voucher_title'] ?? '').toString(),
        image: (json['voucher_image'] ?? '').toString(),
        expiryDate: (json['voucher_expiry_date'] ?? '').toString(),
      );
}
