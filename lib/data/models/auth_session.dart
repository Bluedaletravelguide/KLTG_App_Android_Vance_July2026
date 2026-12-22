import 'package:kltheguide/core/json.dart';
import 'package:kltheguide/data/models/member.dart';

/// A successful `appAuth*` response:
/// `{"ok":true,"token":"...","profile_completed":bool,"show_profile":bool,
/// "is_new":bool,"member":{...}}`.
class AuthSession {
  const AuthSession({
    required this.token,
    required this.member,
    required this.profileCompleted,
    required this.showProfile,
    this.isNew = false,
  });

  /// Null when the response carried no token (for example `appAuthMe`).
  final String? token;
  final Member member;
  final bool profileCompleted;

  /// Whether the app should prompt the member to complete their profile.
  final bool showProfile;

  /// True only when this sign-in just created the account (email, Google
  /// or Apple): the app then shows the Welcome screen once.
  final bool isNew;

  factory AuthSession.fromJson(JsonMap json) {
    final member = Member.fromJson(jsonObject(json['member'], 'member'));
    final token = json['token']?.toString();
    return AuthSession(
      token: (token == null || token.isEmpty) ? null : token,
      member: member,
      profileCompleted: json.containsKey('profile_completed')
          ? jsonBool(json['profile_completed'])
          : member.profileCompleted,
      showProfile: jsonBool(json['show_profile']),
      isNew: jsonBool(json['is_new']),
    );
  }
}
