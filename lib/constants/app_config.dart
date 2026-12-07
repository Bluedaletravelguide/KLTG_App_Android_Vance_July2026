/// App-wide feature switches.
class AppConfig {
  AppConfig._();

  /// "Prefer the physical copy?" popup (purchase_book_popup.dart). When
  /// false, none of its triggers fire: app launch, bottom-tab switches and
  /// new pages. The popup code itself is kept so it can be turned back on.
  static const bool enableBookPopup = false;
}
