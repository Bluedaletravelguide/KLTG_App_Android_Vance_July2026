import 'dart:convert';

/// What is wrong with a new password.
enum PasswordProblem { empty, tooShort, tooLong }

/// Client-side checks matching the server's `appAuthRegister` rules, so
/// most mistakes are caught before a request.
abstract final class AuthValidators {
  static const minPasswordLength = 8;

  /// The server rejects passwords over 72 bytes (bcrypt's limit), counted
  /// in UTF-8 bytes, not characters.
  static const maxPasswordBytes = 72;

  static const maxEmailLength = 255;

  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  static bool isValidEmail(String value) {
    final email = value.trim();
    return email.length <= maxEmailLength && _email.hasMatch(email);
  }

  static PasswordProblem? checkNewPassword(String password) {
    if (password.isEmpty) return PasswordProblem.empty;
    if (password.characters < minPasswordLength) return PasswordProblem.tooShort;
    if (utf8.encode(password).length > maxPasswordBytes) {
      return PasswordProblem.tooLong;
    }
    return null;
  }
}

extension on String {
  /// Length in user-visible characters (runes), not UTF-16 units.
  int get characters => runes.length;
}
