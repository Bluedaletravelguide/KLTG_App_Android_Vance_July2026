import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/models/auth_session.dart';
import 'package:kltheguide/data/models/member.dart';
import 'package:kltheguide/data/repositories/auth_repository.dart';
import 'package:kltheguide/data/services/launch_flow_store.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';
import 'package:kltheguide/features/onboarding/first_launch_sign_in.dart';
import 'package:kltheguide/features/onboarding/launch_flow_view_model.dart';
import 'package:kltheguide/features/onboarding/splash_page.dart';
import 'package:kltheguide/generated/l10n.dart';
import 'package:kltheguide/theme/app_theme.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

AuthSession _session() => AuthSession(
      token: 't',
      member: Member(
        displayName: 'Aisyah Rahman',
        firstName: 'Aisyah',
        initials: 'AR',
        email: 'aisyah@example.com',
        picture: '',
        profileCompleted: true,
        ageGroup: '',
        country: '',
        state: '',
        interests: const [],
        newsletterOptIn: false,
        hasNewNews: false,
      ),
      profileCompleted: true,
      showProfile: false,
      isNew: false,
    );

class _FakeAuthRepository extends Fake implements AuthRepository {
  _FakeAuthRepository({this.hasSavedToken = false});

  final bool hasSavedToken;

  @override
  Stream<void> get sessionExpired => const Stream.empty();

  @override
  Future<bool> restoreToken() async => hasSavedToken;

  @override
  Future<Result<AuthSession>> me() async => Result.ok(_session());

  @override
  Future<Result<void>> logout() async => const Result.ok(null);
}

Widget _app({
  required Widget home,
  required LaunchFlowViewModel launch,
  required AuthViewModel auth,
  ThemeMode themeMode = ThemeMode.light,
}) =>
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: launch),
        ChangeNotifierProvider.value(value: auth),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: themeMode,
        localizationsDelegates: const [
          S.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: S.delegate.supportedLocales,
        home: home,
      ),
    );

void main() {
  group('LaunchFlowStore', () {
    test('fresh install: onboarding and Sign In both due', () async {
      SharedPreferences.setMockInitialValues({});
      final state = await LaunchFlowStore().read();
      expect(state.seenOnboarding, isFalse);
      expect(state.signInPromptDone, isFalse);
    });

    test('update from the old app: onboarding skipped, Sign In due',
        () async {
      SharedPreferences.setMockInitialValues({'has_seen_onboarding': true});
      final launch = await LaunchFlowViewModel.load(LaunchFlowStore());
      expect(launch.isFirstLaunch, isFalse);
      expect(launch.signInPromptPending, isTrue);
    });

    test('old app used before it had onboarding counts as an update',
        () async {
      SharedPreferences.setMockInitialValues({
        'seen_voucher_ids': <String>['V1'],
      });
      final launch = await LaunchFlowViewModel.load(LaunchFlowStore());
      expect(launch.isFirstLaunch, isFalse);
    });

    test('done flags persist; log out makes Sign In due again', () async {
      SharedPreferences.setMockInitialValues({});
      final store = LaunchFlowStore();
      final launch = await LaunchFlowViewModel.load(store);
      await launch.completeOnboarding();
      await launch.completeSignInPrompt();

      var again = await LaunchFlowViewModel.load(store);
      expect(again.isFirstLaunch, isFalse);
      expect(again.signInPromptPending, isFalse);

      final auth = AuthViewModel(
        _FakeAuthRepository(hasSavedToken: true),
        launchFlowStore: store,
      );
      await auth.checkSession();
      await auth.logout();

      again = await LaunchFlowViewModel.load(store);
      expect(again.isFirstLaunch, isFalse);
      expect(again.signInPromptPending, isTrue);
    });
  });

  group('Begin page and onboarding', () {
    late LaunchFlowViewModel launch;
    late AuthViewModel auth;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      launch = await LaunchFlowViewModel.load(LaunchFlowStore());
      auth = AuthViewModel(_FakeAuthRepository())..continueAsGuest();
    });

    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('Begin your KL journey -> onboarding slides (${mode.name})',
          (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(_app(
            home: const SplashPage(),
            launch: launch,
            auth: auth,
            themeMode: mode));
        await tester.pumpAndSettle();

        expect(find.text('KL The Guide'), findsOneWidget);
        expect(find.text('The Ultimate Kuala Lumpur Companion'),
            findsOneWidget);
        expect(find.text('kltheguide.com.my'), findsOneWidget);
        expect(find.byIcon(Icons.language), findsOneWidget);

        // No timer: it waits for the button.
        await tester.pump(const Duration(seconds: 5));
        expect(find.byType(SplashPage), findsOneWidget);

        await tester.tap(find.text('Begin your KL journey'));
        await tester.pumpAndSettle();

        expect(find.text('Discover KL like a local'), findsOneWidget);
        expect(find.text('Slide 1 of 3'), findsWidgets);
        expect(find.text('Skip'), findsOneWidget);

        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
        expect(find.text('Plan your days in KL'), findsOneWidget);

        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
        expect(find.text('Read the guide, ask Travel Buddy'), findsOneWidget);
        expect(find.text('Get started'), findsOneWidget);

        // Only features that exist today.
        for (final word in ['stamp', 'point', 'quiz', 'reward', 'How many days']) {
          expect(find.textContaining(word), findsNothing, reason: word);
        }
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('small phone with large text: no overflow', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
          _app(home: const SplashPage(), launch: launch, auth: auth));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Begin your KL journey'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('Back on slide 2 goes to slide 1', (tester) async {
      await tester.pumpWidget(
          _app(home: const SplashPage(), launch: launch, auth: auth));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Begin your KL journey'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Discover KL like a local'), findsOneWidget);
    });
  });

  group('FirstLaunchSignIn', () {
    Future<(LaunchFlowViewModel, AuthViewModel)> pumpShellStandIn(
      WidgetTester tester, {
      required bool savedToken,
      Map<String, Object> prefs = const {},
    }) async {
      SharedPreferences.setMockInitialValues(prefs);
      final launch = await LaunchFlowViewModel.load(LaunchFlowStore());
      final auth = AuthViewModel(_FakeAuthRepository(hasSavedToken: savedToken));
      tester.view.physicalSize = const Size(400, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_app(
        launch: launch,
        auth: auth,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                await FirstLaunchSignIn.showIfPending(context);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('launch checks')));
                }
              },
              child: const Text('shell'),
            ),
          ),
        ),
      ));
      await auth.checkSession();
      return (launch, auth);
    }

    testWidgets('guest: Sign In once, then the launch checks', (tester) async {
      final (launch, auth) = await pumpShellStandIn(tester,
          savedToken: false, prefs: {'has_seen_onboarding': true});
      await tester.tap(find.text('shell'));
      await tester.pumpAndSettle();

      expect(find.text('Explore as guest'), findsOneWidget);
      expect(find.text('launch checks'), findsNothing);

      await tester.tap(find.text('Explore as guest'));
      await tester.pumpAndSettle();

      expect(find.text('shell'), findsOneWidget);
      expect(find.text('launch checks'), findsOneWidget);
      expect(auth.isGuest, isTrue);
      expect(launch.signInPromptPending, isFalse);
      final next = await LaunchFlowStore().read();
      expect(next.signInPromptDone, isTrue);
    });

    testWidgets('already signed in: no Sign In screen', (tester) async {
      final (launch, _) = await pumpShellStandIn(tester,
          savedToken: true, prefs: {'has_seen_onboarding': true});
      await tester.tap(find.text('shell'));
      await tester.pumpAndSettle();

      expect(find.text('Explore as guest'), findsNothing);
      expect(find.text('launch checks'), findsOneWidget);
      expect(launch.signInPromptPending, isFalse);
    });

    testWidgets('later launches: nothing shown', (tester) async {
      await pumpShellStandIn(tester, savedToken: false, prefs: {
        'has_seen_onboarding': true,
        'sign_in_prompt_done': true,
      });
      await tester.tap(find.text('shell'));
      await tester.pumpAndSettle();

      expect(find.text('Explore as guest'), findsNothing);
      expect(find.text('launch checks'), findsOneWidget);
    });
  });
}
