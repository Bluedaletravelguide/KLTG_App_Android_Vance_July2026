import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/models/auth_session.dart';
import 'package:kltheguide/data/models/member.dart';
import 'package:kltheguide/data/repositories/auth_repository.dart';
import 'package:kltheguide/data/repositories/bookmark_repository.dart';
import 'package:kltheguide/data/repositories/device_settings_repository.dart';
import 'package:kltheguide/data/services/analytics_service.dart';
import 'package:kltheguide/data/services/api_exception.dart';
import 'package:kltheguide/data/services/sign_in_method_store.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';
import 'package:kltheguide/features/profile/profile_page.dart';
import 'package:kltheguide/generated/l10n.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Member _member({bool completed = true, bool newsletter = false}) => Member(
      displayName: 'Aisyah Rahman',
      firstName: 'Aisyah',
      initials: 'AR',
      email: 'aisyah@example.com',
      picture: '',
      profileCompleted: completed,
      ageGroup: completed ? '25_34' : '',
      country: completed ? 'Malaysia' : '',
      state: completed ? 'Selangor' : '',
      interests: completed ? const ['food'] : const [],
      newsletterOptIn: newsletter,
      hasNewNews: false,
    );

class _FakeAuthRepository extends Fake implements AuthRepository {
  _FakeAuthRepository(this.member);

  Member member;
  int logouts = 0;
  Map<String, Object>? sent;
  bool failProfile = false;

  AuthSession get _session => AuthSession(
      token: 't', member: member, profileCompleted: true, showProfile: false);

  @override
  Stream<void> get sessionExpired => const Stream.empty();

  @override
  Future<Result<AuthSession>> loginWithGoogle() async => Result.ok(_session);

  @override
  Future<Result<AuthSession>> updateProfile({
    required String displayName,
    required String ageGroup,
    required String country,
    required String state,
    required List<String> interests,
    required bool newsletter,
  }) async {
    sent = {
      'display_name': displayName,
      'age_group': ageGroup,
      'country': country,
      'state': state,
      'interests': interests,
      'newsletter': newsletter,
    };
    if (failProfile) {
      return const Result.error(ApiException(
          ApiErrorKind.http, 'Please check the highlighted fields.',
          statusCode: 422));
    }
    member = _member(newsletter: newsletter);
    return Result.ok(_session);
  }

  @override
  Future<Result<void>> logout() async {
    logouts++;
    return const Result.ok(null);
  }
}

void main() {
  late _FakeAuthRepository repo;
  late AuthViewModel auth;

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'bookmarks': [jsonEncode({'id': '1', 'title': 'A post'})],
      'show_promo_popups': false,
    });
    repo = _FakeAuthRepository(_member());
    auth = AuthViewModel(repo, methodStore: SignInMethodStore())
      ..continueAsGuest();
  });

  Future<void> pump(WidgetTester tester,
      {Brightness brightness = Brightness.light}) async {
    tester.view.physicalSize = const Size(360, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: auth),
        Provider(create: (_) => BookmarkRepository()),
        Provider(create: (_) => const DeviceSettingsRepository()),
      ],
      child: MaterialApp(
        theme: ThemeData(brightness: brightness),
        localizationsDelegates: const [
          S.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: S.delegate.supportedLocales,
        home: const ProfilePage(),
      ),
    ));
    await tester.pumpAndSettle();
  }

  /// Profile's guest card opens the Sign In screen; Google there signs in
  /// and closes it.
  Future<void> signIn(WidgetTester tester) async {
    await tester.tap(find.text('Sign in or join free'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();
  }

  testWidgets('guest: sign-in card, Dark mode and Settings only',
      (tester) async {
    await pump(tester);
    expect(find.text('Sign in or join free'), findsOneWidget);
    expect(find.text('Dark mode'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('KL Weekly Newsletter'), findsNothing);
    expect(find.text('Log out'), findsNothing);
    expect(find.text('Points history'), findsNothing);

    // Guests can open Settings; no Delete account for them.
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('Privacy settings'), findsOneWidget);
    expect(find.text('Push Notifications'), findsOneWidget);
    final promo = tester.widget<Switch>(find.descendant(
        of: find.widgetWithText(ListTile, 'Promotional Popups'),
        matching: find.byType(Switch)));
    expect(promo.value, isFalse); // the saved value
    expect(find.text('Delete account'), findsNothing);
    expect(find.text('Light'), findsNothing);
    expect(find.text('Accent Color'), findsNothing);
  });

  testWidgets('member layout; dark switch follows the theme', (tester) async {
    await pump(tester, brightness: Brightness.dark);
    await signIn(tester);

    expect(find.text('Aisyah Rahman'), findsOneWidget);
    expect(find.text('aisyah@example.com'), findsOneWidget);
    expect(find.text('0 pts · 0 Stamps'), findsOneWidget);
    expect(find.text('Saved places (1)'), findsOneWidget);
    expect(find.text('My Trip itinerary'), findsOneWidget);
    expect(find.text('Points history'), findsNothing);
    final dark = tester.widget<Switch>(find.descendant(
        of: find.widgetWithText(ListTile, 'Dark mode'),
        matching: find.byType(Switch)));
    expect(dark.value, isTrue);

    expect(find.text('KL Weekly Newsletter'), findsNothing);
    expect(find.byType(Checkbox), findsNothing);
    // Order: Dark mode, Settings, then Log out.
    double y(String t) => tester.getTopLeft(find.text(t)).dy;
    expect(y('Dark mode'), lessThan(y('Settings')));
    expect(y('Settings'), lessThan(y('Log out')));

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    final delete = tester
        .widget<ListTile>(find.widgetWithText(ListTile, 'Delete account'));
    expect(delete.enabled, isTrue);
    expect(find.text('Coming soon'), findsNothing);

    await tester.tap(find.text('Delete account'));
    await tester.pumpAndSettle();
    expect(find.text('Delete my account'), findsOneWidget);
    expect(find.text('Also stop the KL Weekly Newsletter'), findsOneWidget);
    expect(
        find.text('You can also delete your account on the web'), findsOneWidget);
  });

  testWidgets('header card opens Edit profile; log out with confirm',
      (tester) async {
    await pump(tester);
    await signIn(tester);
    expect(auth.signInMethod, AuthMethod.google);

    await tester.tap(find.text('Aisyah Rahman'));
    await tester.pumpAndSettle();
    expect(find.text('Age group'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(repo.logouts, 0);

    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Log out'));
    await tester.pumpAndSettle();
    expect(repo.logouts, 1);
    expect(auth.isGuest, isTrue);
    expect(find.text('Sign in or join free'), findsOneWidget);
  });
}
