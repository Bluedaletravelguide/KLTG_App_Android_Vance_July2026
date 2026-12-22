import 'package:kltheguide/models/listing_item.dart';

/// A place saved into the trip planner. Denormalized (copies the listing's
/// fields rather than storing a reference) because listings have no stable
/// id to reference — same tradeoff the existing blog bookmarks feature makes.
class TripItem {
  /// Stable id of this entry in the trip (not of the place: the same place
  /// can be in two days). Empty only before TripPlannerService stores the
  /// item: it gives one to new items, and to items saved by older app
  /// versions when the trip is loaded.
  final String id;
  final String title;
  final String imageUrl;
  final String description;
  final String address;
  final String mapsUrl;
  final String hours;
  final String contact;
  final String website;
  final String category;
  // Minutes since midnight (0-1439). Null means the place hasn't been
  // scheduled to a specific time yet — it's just "sometime this day".
  final int? scheduledMinutes;
  // Estimated cost in MYR (the app's home currency). Null means no budget
  // has been entered for this place yet.
  final double? estimatedCost;
  // When to remind the user about this place (a local notification).
  // Null means no reminder.
  final DateTime? reminderAt;

  const TripItem({
    this.id = '',
    required this.title,
    required this.imageUrl,
    required this.category,
    this.description = '',
    this.address = '',
    this.mapsUrl = '',
    this.hours = '',
    this.contact = '',
    this.website = '',
    this.scheduledMinutes,
    this.estimatedCost,
    this.reminderAt,
  });

  static const _keep = Object();

  /// A copy with the given fields changed. The nullable ones are cleared by
  /// passing null explicitly; left out, they are kept.
  TripItem copyWith({
    String? id,
    Object? scheduledMinutes = _keep,
    Object? estimatedCost = _keep,
    Object? reminderAt = _keep,
  }) =>
      TripItem(
        id: id ?? this.id,
        title: title,
        imageUrl: imageUrl,
        category: category,
        description: description,
        address: address,
        mapsUrl: mapsUrl,
        hours: hours,
        contact: contact,
        website: website,
        scheduledMinutes: identical(scheduledMinutes, _keep)
            ? this.scheduledMinutes
            : scheduledMinutes as int?,
        estimatedCost: identical(estimatedCost, _keep)
            ? this.estimatedCost
            : estimatedCost as double?,
        reminderAt: identical(reminderAt, _keep)
            ? this.reminderAt
            : reminderAt as DateTime?,
      );

  TripItem copyWithTime(int? scheduledMinutes) =>
      copyWith(scheduledMinutes: scheduledMinutes);

  TripItem copyWithCost(double? estimatedCost) =>
      copyWith(estimatedCost: estimatedCost);

  factory TripItem.fromListingItem(ListingItem item, {required String category}) {
    return TripItem(
      title: item.title,
      imageUrl: item.imageUrl,
      description: item.description,
      address: item.address,
      mapsUrl: item.mapsUrl,
      hours: item.hours,
      contact: item.contact,
      website: item.website,
      category: category,
    );
  }

  /// Identifies "the same place" for dedupe purposes — title scoped to
  /// category, since listings have no stable id to key off of instead.
  String get dedupeKey => '$category|$title';

  // Same keys as before; 'id' and 'reminderAt' were added later (older
  // versions ignore them, and read stored trips without them).
  Map<String, dynamic> toJson() => {
        if (id.isNotEmpty) 'id': id,
        'title': title,
        'imageUrl': imageUrl,
        'description': description,
        'address': address,
        'mapsUrl': mapsUrl,
        'hours': hours,
        'contact': contact,
        'website': website,
        'category': category,
        'scheduledMinutes': scheduledMinutes,
        'estimatedCost': estimatedCost,
        if (reminderAt != null) 'reminderAt': reminderAt!.toUtc().toIso8601String(),
      };

  factory TripItem.fromJson(Map<String, dynamic> json) => TripItem(
        id: (json['id'] ?? '').toString(),
        title: (json['title'] ?? '').toString(),
        imageUrl: (json['imageUrl'] ?? '').toString(),
        description: (json['description'] ?? '').toString(),
        address: (json['address'] ?? '').toString(),
        mapsUrl: (json['mapsUrl'] ?? '').toString(),
        hours: (json['hours'] ?? '').toString(),
        contact: (json['contact'] ?? '').toString(),
        website: (json['website'] ?? '').toString(),
        category: (json['category'] ?? '').toString(),
        scheduledMinutes: (json['scheduledMinutes'] as num?)?.toInt(),
        estimatedCost: (json['estimatedCost'] as num?)?.toDouble(),
        reminderAt: DateTime.tryParse((json['reminderAt'] ?? '').toString())
            ?.toLocal(),
      );
}
