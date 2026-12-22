import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/models/auth_session.dart';
import 'package:kltheguide/data/models/member.dart';
import 'package:kltheguide/data/models/profile_options.dart';
import 'package:kltheguide/data/repositories/auth_repository.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';
import 'package:kltheguide/features/profile/edit_profile_page.dart';
import 'package:kltheguide/features/profile/edit_profile_view_model.dart';
import 'package:kltheguide/generated/l10n.dart';
import 'package:provider/provider.dart';

Member _member({
  String ageGroup = '',
  String country = '',
  String state = '',
  List<String> interests = const [],
  bool newsletter = false,
}) =>
    Member(
      displayName: 'Aisyah',
      firstName: 'Aisyah',
      initials: 'A',
      email: 'a@example.com',
      picture: '',
      profileCompleted: ageGroup.isNotEmpty,
      ageGroup: ageGroup,
      country: country,
      state: state,
      interests: interests,
      newsletterOptIn: newsletter,
      hasNewNews: false,
    );

/// Signed in as [member]; records what the profile form sends.
class _FakeAuthRepository extends Fake implements AuthRepository {
  _FakeAuthRepository(this.member);

  Member member;
  Map<String, Object>? sent;

  AuthSession get _session => AuthSession(
      token: 't', member: member, profileCompleted: true, showProfile: false);

  @override
  Stream<void> get sessionExpired => const Stream.empty();

  @override
  Future<bool> restoreToken() async => true;

  @override
  Future<Result<AuthSession>> me() async => Result.ok(_session);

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
    member = _member(
        ageGroup: ageGroup,
        country: country,
        state: state,
        interests: interests,
        newsletter: newsletter);
    return Result.ok(_session);
  }
}

/// The PHP list [name] from backend/countries.php: values, or keys of a
/// `key => label` array.
List<String> _php(String name, {bool keys = false}) {
  final php = File('backend/countries.php').readAsStringSync();
  final body = RegExp('const $name = \\[(.*?)\\];', dotAll: true)
      .firstMatch(php)!
      .group(1)!;
  final pattern = keys ? RegExp(r"'([^']*)'\s*=>") : RegExp(r"'([^']*)'");
  return pattern.allMatches(body).map((m) => m.group(1)!).toList();
}

void main() {
  test('lists match backend/countries.php', () {
    expect(kProfileTopCountries, _php('KLB_TOP_COUNTRIES'));
    expect(kProfileCountries, _php('KLB_COUNTRIES'));
    expect(kProfileMalaysianStates, _php('KLB_MY_STATES'));
    expect(kProfileAgeGroups.keys, _php('KLB_AGE_GROUPS', keys: true));
    expect(kProfileInterests.keys, _php('KLB_INTERESTS', keys: true));
    // The members.age_group enum.
    expect(kProfileAgeGroups.keys,
        ['below_18', '18_24', '25_34', '35_44', '45_plus']);
    expect(kProfileCountries, contains(kProfileMalaysia));
  });

  group('EditProfileViewModel', () {
    Future<(EditProfileViewModel, _FakeAuthRepository)> make(
        Member member) async {
      final repo = _FakeAuthRepository(member);
      final auth = AuthViewModel(repo);
      await auth.checkSession();
      return (EditProfileViewModel(auth: auth, member: auth.member), repo);
    }

    test('starts from the member, dropping values the server refuses',
        () async {
      final (vm, _) = await make(_member(
        ageGroup: '18_24',
        country: 'Malaysia',
        state: 'Pulau Pinang', // the app's checkout spelling: not accepted
        interests: ['food', 'golf', 'nightlife'],
        newsletter: true,
      ));
      expect(vm.ageGroup, '18_24');
      expect(vm.country, 'Malaysia');
      expect(vm.state, '');
      expect(vm.interests, {'food', 'nightlife'});
      expect(vm.newsletter, isTrue);
      expect(vm.validate(), isEmpty);

      final (empty, _) = await make(_member(country: 'Narnia'));
      expect(empty.country, '');
      expect(empty.validate(), {ProfileField.ageGroup, ProfileField.country});
    });

    test('saves what the server expects', () async {
      final (vm, repo) = await make(_member());
      vm.displayName = '   ';
      expect(await vm.save(), isFalse);
      expect(vm.fieldErrors, {
        ProfileField.displayName,
        ProfileField.ageGroup,
        ProfileField.country,
      });
      expect(repo.sent, isNull);

      vm
        ..displayName = '  Aisyah   Rahman '
        ..setAgeGroup('25_34')
        ..setCountry('Malaysia')
        ..setMalaysianState('Penang')
        ..toggleInterest('nightlife')
        ..toggleInterest('food');
      expect(await vm.save(), isTrue);
      expect(repo.sent, {
        'display_name': 'Aisyah Rahman',
        'age_group': '25_34',
        'country': 'Malaysia',
        'state': 'Penang',
        'interests': ['food', 'nightlife'], // server order
        'newsletter': false,
      });

      // Another country: no state sent.
      vm
        ..setCountry('Singapore')
        ..setNewsletter(true);
      expect(vm.state, '');
      await vm.save();
      expect(repo.sent!['state'], '');
      expect(repo.sent!['newsletter'], isTrue);
    });
  });

  testWidgets('form: errors, country search, state for Malaysia, save',
      (tester) async {
    tester.view.physicalSize = const Size(360, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = _FakeAuthRepository(_member());
    final auth = AuthViewModel(repo);
    bool? popped;

    await tester.pumpWidget(ChangeNotifierProvider.value(
      value: auth,
      child: MaterialApp(
        localizationsDelegates: const [
          S.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: S.delegate.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async =>
                popped = await Navigator.of(context).push(EditProfilePage.route()),
            child: const Text('open'),
          ),
        ),
      ),
    ));
    await auth.checkSession();
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Please choose your age group'), findsOneWidget);
    expect(find.text('Please select your country'), findsWidgets);
    expect(repo.sent, isNull);

    await tester.tap(find.text('25–34'));
    await tester.tap(find.text('Please select your country').first);
    await tester.pumpAndSettle();
    await tester.enterText(
        find.widgetWithText(TextField, 'Search countries'), 'malay');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Malaysia'));
    await tester.pumpAndSettle();
    expect(find.text('State (optional)'), findsOneWidget);

    await tester.tap(find.text('Food'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(popped, isTrue);
    expect(repo.sent!['country'], 'Malaysia');
    expect(repo.sent!['state'], '');
    expect(repo.sent!['interests'], ['food']);
  });
}
