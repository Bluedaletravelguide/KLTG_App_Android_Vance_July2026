import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class UrlService {
  static Future<void> launchURL(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      throw 'Could not launch $url';
    }
  }

  /// Opens the dialer with [number] filled in (a `tel:` link, so no
  /// CALL_PHONE permission is needed and nothing is dialled automatically).
  ///
  /// On devices that can't make calls (Wi-Fi tablets, phones without a SIM
  /// or dialer app) the number is copied instead and a message is shown.
  static Future<void> callPhone(BuildContext context, String number) async {
    final digits = number.replaceAll(RegExp(r'[^0-9+]'), '');
    if (digits.isEmpty) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final uri = Uri(scheme: 'tel', path: digits);
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      opened = false;
    }
    if (opened) return;
    await Clipboard.setData(ClipboardData(text: number.trim()));
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(
            "Calling isn't available on this device. Number copied: ${number.trim()}"),
      ));
  }
}
