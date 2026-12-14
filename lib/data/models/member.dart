import 'package:kltheguide/core/json.dart';

/// A signed-in app member: the `member` object of the `appAuth*` API
/// actions.
class Member {
  const Member({
    this.id = '',
    this.signupSource = '',
    required this.displayName,
    required this.firstName,
    required this.initials,
    required this.email,
    required this.picture,
    required this.profileCompleted,
    required this.ageGroup,
    required this.country,
    required this.state,
    required this.interests,
    required this.newsletterOptIn,
    required this.hasNewNews,
  });

  /// The server's member id (`members.id`), used as the analytics user
  /// id. Empty if the server doesn't send it.
  final String id;

  /// How the account was created (`members.signup_source`); empty if the
  /// server doesn't send it.
  final String signupSource;

  final String displayName;
  final String firstName;
  final String initials;
  final String email;

  /// Avatar URL; empty when the member has none.
  final String picture;
  final bool profileCompleted;
  final String ageGroup;
  final String country;
  final String state;
  final List<String> interests;
  final bool newsletterOptIn;
  final bool hasNewNews;

  factory Member.fromJson(JsonMap json) => Member(
        id: jsonString(json, 'id'),
        signupSource: jsonString(json, 'signup_source'),
        displayName: jsonString(json, 'display_name'),
        firstName: jsonString(json, 'first_name'),
        initials: jsonString(json, 'initials'),
        email: jsonString(json, 'email'),
        picture: jsonString(json, 'picture'),
        profileCompleted: jsonBool(json['profile_completed']),
        ageGroup: jsonString(json, 'age_group'),
        country: jsonString(json, 'country'),
        state: jsonString(json, 'state'),
        interests: json['interests'] is List
            ? (json['interests'] as List)
                .where((e) => e != null)
                .map((e) => e.toString())
                .toList()
            : const [],
        newsletterOptIn: jsonBool(json['newsletter_opt_in']),
        hasNewNews: jsonBool(json['has_new_news']),
      );

  @override
  String toString() => 'Member($email, $displayName)';
}
