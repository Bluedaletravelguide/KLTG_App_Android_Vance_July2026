import 'package:flutter/material.dart';
import 'package:kltheguide/generated/l10n.dart';
import 'package:kltheguide/home_page_v2.dart';
import 'package:kltheguide/services/maps_service.dart';

/// Tappable "map pin + address" row for content detail cards. Tapping opens
/// the location in the device's Maps app via [MapsService].
class LocationDetailRow extends StatelessWidget {
  /// Human-readable address / area from the API (`location`).
  final String address;

  /// Optional direct maps link from the API (`locationurl`).
  final String mapsUrl;

  const LocationDetailRow({
    super.key,
    required this.address,
    this.mapsUrl = '',
  });

  bool get hasData => address.trim().isNotEmpty || mapsUrl.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    if (!hasData) return const SizedBox.shrink();
    final palette = HomePalette.of(context);
    final shown = MapsService.displayAddress(address);
    final label = shown.isNotEmpty ? shown : 'Open in Maps';

    return Semantics(
      button: true,
      label: '${S.of(context).location}: $label. Opens in Maps',
      child: Material(
        color: palette.accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () async {
            final ok = await MapsService.open(address: address, mapsUrl: mapsUrl);
            if (!ok && context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Could not open Maps.')),
              );
            }
          },
          child: ConstrainedBox(
            // Keeps the touch target at least 48dp tall.
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Row(
                children: [
                  Icon(Icons.location_on, size: 20, color: palette.accent),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.3,
                        color: palette.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(Icons.map_outlined, size: 18, color: palette.accent),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
