import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens the device's email app at its inbox (not a new message), e.g. so
/// the user can tap a verification link.
///
/// Android: `ACTION_MAIN` + `CATEGORY_APP_EMAIL` through a platform channel
/// in `MainActivity.kt` (url_launcher can only open `mailto:`, which starts
/// a new message). iOS: the `message://` scheme opens Mail; it is listed in
/// `LSApplicationQueriesSchemes` so it can be checked first. Elsewhere, and
/// when no email app is installed, [canOpen] is false.
class MailAppService {
  const MailAppService();

  static const _channel = MethodChannel('kltheguide/mail_app');
  static final Uri _iosMail = Uri.parse('message://');

  /// Whether an email app can be opened.
  Future<bool> canOpen() async {
    if (kIsWeb) return false;
    try {
      switch (defaultTargetPlatform) {
        case TargetPlatform.android:
          return await _channel.invokeMethod<bool>('canOpenMailApp') ?? false;
        case TargetPlatform.iOS:
          return await canLaunchUrl(_iosMail);
        default:
          return false;
      }
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  /// Opens the email app. Returns whether it opened.
  Future<bool> open() async {
    if (kIsWeb) return false;
    try {
      switch (defaultTargetPlatform) {
        case TargetPlatform.android:
          return await _channel.invokeMethod<bool>('openMailApp') ?? false;
        case TargetPlatform.iOS:
          return await launchUrl(_iosMail,
              mode: LaunchMode.externalApplication);
        default:
          return false;
      }
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}
