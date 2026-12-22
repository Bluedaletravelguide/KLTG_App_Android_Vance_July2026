import 'package:kltheguide/core/json.dart';

/// One row of the member's points ledger (`appPointsHistory` items).
///
/// Points are only ever awarded by the server; the app just reads them.
class PointsEntry {
  const PointsEntry({
    required this.source,
    required this.amount,
    required this.createdAt,
  });

  /// What the points were for, as a server key such as `daily_checkin`
  /// (`[a-z_]`, up to 32 chars). Map it to a label in the UI; unknown keys
  /// should get a generic label.
  final String source;

  /// Points added (positive) or taken away (negative).
  final int amount;

  /// When the points were awarded, or null if the server sent none.
  /// Parsed from ISO 8601 with offset (Malaysia time), so it is in UTC
  /// internally: use `.toLocal()` to show it.
  final DateTime? createdAt;

  factory PointsEntry.fromJson(JsonMap json) => PointsEntry(
        source: jsonString(json, 'source'),
        amount: _toInt(json['amount']),
        createdAt: DateTime.tryParse(jsonString(json, 'created_at')),
      );

  @override
  String toString() => 'PointsEntry($source, $amount, $createdAt)';
}

/// One page of `appPointsHistory`: newest entries first, plus the current
/// balance.
class PointsHistoryPage {
  const PointsHistoryPage({
    required this.balance,
    required this.items,
    required this.hasMore,
    required this.offset,
  });

  final int balance;
  final List<PointsEntry> items;

  /// Whether another page exists after this one.
  final bool hasMore;

  /// The offset this page was requested with.
  final int offset;

  /// The offset to request the next page with.
  int get nextOffset => offset + items.length;

  factory PointsHistoryPage.fromJson(JsonMap json, {required int offset}) {
    if (!json.containsKey('balance') || json['items'] is! List) {
      throw const FormatException('Points history had an unexpected shape');
    }
    return PointsHistoryPage(
      balance: parseBalance(json),
      items: jsonObjectList(json['items']).map(PointsEntry.fromJson).toList(),
      hasMore: jsonBool(json['has_more']),
      offset: offset,
    );
  }

  /// Reads `balance` from an `appPointsBalance` or `appPointsHistory`
  /// answer. Throws [FormatException] when it is missing or not a number,
  /// so a bad answer is an error, never a made-up 0.
  static int parseBalance(JsonMap json) {
    final value = json['balance'];
    final parsed = value is num ? value.toInt() : int.tryParse('$value');
    if (parsed == null) {
      throw const FormatException('Points balance missing or not a number');
    }
    return parsed;
  }
}

int _toInt(Object? value) =>
    value is num ? value.toInt() : int.tryParse('$value') ?? 0;
