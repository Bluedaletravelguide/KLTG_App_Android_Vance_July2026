import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/models/auth_session.dart';
import 'package:kltheguide/data/models/member.dart';
import 'package:kltheguide/data/repositories/auth_repository.dart';
import 'package:kltheguide/data/services/api_exception.dart';
import 'package:kltheguide/data/services/mail_app_service.dart';
import 'package:kltheguide/features/auth/auth_flow.dart';
import 'package:kltheguide/features/auth/auth_validators.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';
import 'package:kltheguide/features/auth/forgot_password_view_model.dart';
import 'package:kltheguide/features/auth/verify_email_view_model.dart';
import 'package:kltheguide/features/home/widgets/verify_email_banner.dart';
import 'package:kltheguide/generated/l10n.dart';
import 'package:provider/provider.dart';

Member _member({bool verified = true, bool hasPassword = true}) => Member(
      displayName: 'Aisyah Rahman',
      firstName: 'Aisyah',
      initials: 'AR',
      email: 'aisyah@example.com',
      picture: '',
      profileCompleted: false,
      ageGroup: '',
      country: '',
      state: '',
      interests: const [],
      newsletterOptIn: false,
      hasNewNews: false,
      emailVerified: verified,
      hasPassword: hasPassword,
    );

AuthSession _session({bool isNew = false, Member? member}) => AuthSession(
      token: 't',
      member: member ?? _member(),
      profileCompleted: false,
      showProfile: false,
      isNew: isNew,
    );

ApiException _http(int status, String message) =>
    ApiException(ApiErrorKind.http, message, statusCode: status);

class _FakeAuthRepository extends Fake implements AuthRepository {
  Result<AuthSession> registerResult = Result.ok(_session(isNew: true));
  Result<AuthSession> loginResult = Result.ok(_session());
  Result<AuthSession> googleResult = Result.ok(_session());
  Result<AuthSession> meResult = Result.ok(_session());
  Result<ResendVerifyStatus> resendResult =
      const Result.ok(ResendVerifyStatus.sent);
  Result<String?> forgotResult = const Result.ok(null);
  int forgotCalls = 0;

  @override
  Stream<void> get sessionExpired => const Stream.empty();

  @override
  Future<Result<AuthSession>> register({
    required String email,
    required String password,
    required String displayName,
  }) async =>
      registerResult;

  @override
  Future<Result<AuthSession>> login(
          {required String email, required String password}) async =>
      loginResult;

  @override
  Future<Result<AuthSession>> loginWithGoogle() async => googleResult;

  @override
  Future<Result<AuthSession>> me() async => meResult;

  @override
  Future<Result<ResendVerifyStatus>> resendVerification() async =>
      resendResult;

  @override
  Future<Result<String?>> forgotPassword(String email) async {
    forgotCalls++;
    return forgotResult;
  }
}

class _FakeMailApp extends Fake implements MailAppService {
  _FakeMailApp({this.available = true});

  final bool available;
  int opened = 0;

  @override
  Future<bool> canOpen() async => available;

  @override
  Future<bool> open() async {
    opened++;
    return available;
  }
}

void main() {
  group('models', () {
    test('is_new, email_verified and has_password are read', () {
      final session = AuthSession.fromJson({
        'ok': true,
        'token': 'abc',
        'is_new': true,
        'member': {
          'first_name': 'Aisyah',
          'email_verified': false,
          'has_password': true,
        },
      });
      expect(session.isNew, isTrue);
      expect(session.member.emailVerified, isFalse);
      expect(session.member.hasPassword, isTrue);
      expect(session.member.needsEmailVerification, isTrue);
    });

    test('missing fields never ask anyone to verify', () {
      final session = AuthSession.fromJson({
        'ok': true,
        'member': {'first_name': 'A'},
      });
      expect(session.isNew, isFalse);
      expect(session.member.emailVerified, isTrue);
      expect(session.member.needsEmailVerification, isFalse);
    });

    test('Google-only accounts are not asked to verify', () {
      expect(_member(verified: false, hasPassword: false)
          .needsEmailVerification, isFalse);
    });
  });

  group('AuthFailure', () {
    test('classifies server answers', () {
      expect(AuthFailure.from(_http(409, 'This email is already registered.'))!
          .kind, AuthFailureKind.emailTaken);
      expect(AuthFailure.from(_http(401,
              'This account uses Google sign-in. Please continue with Google.'))!
          .kind, AuthFailureKind.usesGoogle);
      expect(AuthFailure.from(_http(401, 'Incorrect email or password.'))!.kind,
          AuthFailureKind.wrongCredentials);
      expect(
          AuthFailure.from(
                  const ApiException(ApiErrorKind.network, 'socket'))!
              .kind,
          AuthFailureKind.offline);
      final other = AuthFailure.from(_http(422, 'Please enter a valid email.'))!;
      expect(other.kind, AuthFailureKind.other);
      expect(other.message, 'Please enter a valid email.');
      expect(AuthFailure.from(const AuthCancelledException()), isNull);
    });
  });

  group('validators', () {
    test('email', () {
      expect(AuthValidators.isValidEmail(' a@b.co '), isTrue);
      expect(AuthValidators.isValidEmail('a@b'), isFalse);
      expect(AuthValidators.isValidEmail('a b@c.com'), isFalse);
    });

    test('password: 8 characters to 72 bytes', () {
      expect(AuthValidators.checkNewPassword(''), PasswordProblem.empty);
      expect(AuthValidators.checkNewPassword('1234567'),
          PasswordProblem.tooShort);
      expect(AuthValidators.checkNewPassword('12345678'), isNull);
      expect(AuthValidators.checkNewPassword('a' * 72), isNull);
      expect(AuthValidators.checkNewPassword('a' * 73),
          PasswordProblem.tooLong);
      // 30 characters, 90 bytes.
      expect(AuthValidators.checkNewPassword('密' * 30),
          PasswordProblem.tooLong);
    });
  });

  group('AuthViewModel', () {
    late _FakeAuthRepository repo;
    late AuthViewModel auth;

    setUp(() {
      repo = _FakeAuthRepository();
      auth = AuthViewModel(repo)..continueAsGuest();
    });

    test('a new account asks for Welcome once', () async {
      await auth.register(email: 'a@b.co', password: '12345678',
          displayName: 'A');
      expect(auth.pendingWelcome, isTrue);
      expect(auth.takePendingWelcome(), isTrue);
      expect(auth.takePendingWelcome(), isFalse);
    });

    test('signing in to an existing account does not', () async {
      await auth.loginWithGoogle();
      expect(auth.isAuthenticated, isTrue);
      expect(auth.pendingWelcome, isFalse);
    });

    test('Google sign-up (is_new) asks for Welcome', () async {
      repo.googleResult = Result.ok(_session(isNew: true));
      await auth.loginWithGoogle();
      expect(auth.pendingWelcome, isTrue);
    });

    test('verify banner: shown, then dismissed for the session', () async {
      repo.loginResult = Result.ok(_session(member: _member(verified: false)));
      await auth.login(email: 'a@b.co', password: '12345678');
      expect(auth.showVerifyBanner, isTrue);

      auth.dismissVerifyBanner();
      expect(auth.showVerifyBanner, isFalse);
    });

    test('resume reloads only while verification is pending', () async {
      repo.loginResult = Result.ok(_session(member: _member(verified: false)));
      await auth.login(email: 'a@b.co', password: '12345678');
      repo.meResult = Result.ok(_session(member: _member(verified: true)));
      await auth.onAppResumed();
      expect(auth.showVerifyBanner, isFalse);
      expect(auth.member!.emailVerified, isTrue);
    });

    test('resend: 429 keeps the server message', () async {
      repo.loginResult = Result.ok(_session(member: _member(verified: false)));
      await auth.login(email: 'a@b.co', password: '12345678');
      repo.resendResult =
          Result.error(_http(429, 'Please wait 2 minutes before resending.'));
      final (outcome, message) = await auth.resendVerification();
      expect(outcome, ResendVerifyOutcome.tooSoon);
      expect(message, 'Please wait 2 minutes before resending.');
    });

    test('resend: already verified reloads the member', () async {
      repo.loginResult = Result.ok(_session(member: _member(verified: false)));
      await auth.login(email: 'a@b.co', password: '12345678');
      repo.resendResult = const Result.ok(ResendVerifyStatus.alreadyVerified);
      repo.meResult = Result.ok(_session(member: _member(verified: true)));
      final (outcome, _) = await auth.resendVerification();
      expect(outcome, ResendVerifyOutcome.alreadyVerified);
      expect(auth.showVerifyBanner, isFalse);
    });
  });

  group('email verification after sign-up', () {
    late _FakeAuthRepository repo;
    late AuthViewModel auth;

    setUp(() {
      repo = _FakeAuthRepository()
        ..registerResult =
            Result.ok(_session(isNew: true, member: _member(verified: false)));
      auth = AuthViewModel(repo)..continueAsGuest();
    });

    Future<void> register() => auth.register(
        email: 'aisyah@example.com', password: '12345678', displayName: 'A');

    test('an unverified email sign-up asks to verify, once', () async {
      await register();
      expect(auth.takePendingEmailVerification(), isTrue);
      expect(auth.takePendingEmailVerification(), isFalse);
      expect(auth.pendingWelcome, isTrue);
    });

    test('Google sign-ups and email sign-ins never ask', () async {
      repo.googleResult = Result.ok(_session(
          isNew: true, member: _member(verified: false, hasPassword: false)));
      await auth.loginWithGoogle();
      expect(auth.pendingEmailVerification, isFalse);
      expect(auth.pendingWelcome, isTrue);

      repo.loginResult = Result.ok(_session(member: _member(verified: false)));
      await auth.login(email: 'a@b.co', password: '12345678');
      expect(auth.pendingEmailVerification, isFalse);
    });

    test('checkEmailVerified reports and keeps the reloaded member', () async {
      await register();
      repo.meResult = Result.ok(_session(member: _member(verified: false)));
      expect((await auth.checkEmailVerified()).$1,
          VerifyCheckOutcome.notVerified);
      expect(auth.showVerifyBanner, isTrue);

      repo.meResult = Result.error(
          const ApiException(ApiErrorKind.network, 'offline'));
      final (outcome, message) = await auth.checkEmailVerified();
      expect(outcome, VerifyCheckOutcome.failed);
      expect(message, 'No internet connection. Please try again.');

      repo.meResult = Result.ok(_session(member: _member(verified: true)));
      expect((await auth.checkEmailVerified()).$1, VerifyCheckOutcome.verified);
      expect(auth.showVerifyBanner, isFalse);
    });

    test('ViewModel: "I\'ve verified", cooldown and 429', () async {
      await register();
      var now = DateTime(2026, 12, 16, 10);
      final mail = _FakeMailApp();
      final vm = VerifyEmailViewModel(auth, mail, clock: () => now);
      addTearDown(vm.dispose);
      await Future<void>.delayed(Duration.zero);

      expect(vm.email, 'aisyah@example.com');
      expect(vm.canOpenMailApp, isTrue);
      // Registration just sent the email: resend waits two minutes.
      expect(vm.canResend, isFalse);
      expect(vm.resendRemaining, const Duration(minutes: 2));

      repo.meResult = Result.ok(_session(member: _member(verified: false)));
      await vm.checkVerified();
      expect(vm.notVerifiedYet, isTrue);
      expect(vm.verified, isFalse);

      now = now.add(const Duration(minutes: 2));
      expect(vm.canResend, isTrue);
      repo.resendResult =
          Result.error(_http(429, 'Please wait 2 minutes before resending.'));
      final (outcome, message) = await vm.resend();
      expect(outcome, ResendVerifyOutcome.tooSoon);
      expect(message, 'Please wait 2 minutes before resending.');
      expect(vm.canResend, isFalse);

      repo.meResult = Result.ok(_session(member: _member(verified: true)));
      await vm.checkVerified();
      expect(vm.verified, isTrue);
    });

    test('ViewModel: resume continues quietly; no mail app hides the button',
        () async {
      await register();
      final vm = VerifyEmailViewModel(auth, _FakeMailApp(available: false));
      addTearDown(vm.dispose);
      await Future<void>.delayed(Duration.zero);
      expect(vm.canOpenMailApp, isFalse);

      repo.meResult = Result.ok(_session(member: _member(verified: false)));
      await vm.onAppResumed();
      expect(vm.notVerifiedYet, isFalse);

      repo.meResult = Result.ok(_session(member: _member(verified: true)));
      await vm.onAppResumed();
      expect(vm.verified, isTrue);
    });

    test('ViewModel: a reload elsewhere that finds it verified continues',
        () async {
      await register();
      final vm = VerifyEmailViewModel(auth, _FakeMailApp());
      addTearDown(vm.dispose);
      repo.meResult = Result.ok(_session(member: _member(verified: true)));
      await auth.refreshMemberQuietly();
      expect(vm.verified, isTrue);
    });
  });

  group('ForgotPasswordViewModel', () {
    test('sent state and two-minute resend', () async {
      final repo = _FakeAuthRepository();
      var now = DateTime(2026, 12, 15, 10);
      final vm = ForgotPasswordViewModel(repo, clock: () => now);
      addTearDown(vm.dispose);

      expect(await vm.send(' a@b.co '), isTrue);
      expect(vm.sent, isTrue);
      expect(vm.email, 'a@b.co');
      expect(vm.canResend, isFalse);
      expect(vm.resendRemaining, const Duration(minutes: 2));

      now = now.add(const Duration(seconds: 119));
      expect(vm.canResend, isFalse);
      now = now.add(const Duration(seconds: 1));
      expect(vm.canResend, isTrue);
      expect(await vm.resend(), isTrue);
      expect(repo.forgotCalls, 2);
      expect(vm.canResend, isFalse);
    });

    test('a failure stays on the form', () async {
      final repo = _FakeAuthRepository()
        ..forgotResult = Result.error(_http(422, 'Please enter a valid email.'));
      final vm = ForgotPasswordViewModel(repo);
      addTearDown(vm.dispose);
      expect(await vm.send('x@y.z'), isFalse);
      expect(vm.sent, isFalse);
      expect(vm.failure!.message, 'Please enter a valid email.');
    });
  });

  group('screens', () {
    late _FakeAuthRepository repo;
    late AuthViewModel auth;

    setUp(() {
      repo = _FakeAuthRepository();
      auth = AuthViewModel(repo)..continueAsGuest();
    });

    Future<void> pumpHost(WidgetTester tester, {Widget? body}) async {
      tester.view.physicalSize = const Size(400, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: auth),
          Provider<AuthRepository>.value(value: repo),
        ],
        child: MaterialApp(
          localizationsDelegates: const [
            S.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: S.delegate.supportedLocales,
          home: Scaffold(
            body: body ??
                Builder(
                  builder: (context) => TextButton(
                    onPressed: () => showSignIn(context),
                    child: const Text('open'),
                  ),
                ),
          ),
        ),
      ));
    }

    Future<void> openSignIn(WidgetTester tester) async {
      await pumpHost(tester);
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    Future<void> openCreateAccount(WidgetTester tester) async {
      await openSignIn(tester);
      await tester.tap(find.text('Continue with email'));
      await tester.pumpAndSettle();
    }

    Future<void> fillCreateAccount(WidgetTester tester) async {
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'Aisyah Rahman');
      await tester.enterText(fields.at(1), 'aisyah@example.com');
      await tester.enterText(fields.at(2), 'klpassport2026');
      await tester.tap(find.text('Create account'));
      await tester.pumpAndSettle();
    }

    testWidgets('Sign In: honest copy, no Apple on Android', (tester) async {
      await openSignIn(tester);
      expect(find.text('Free for everyone visiting KL'), findsOneWidget);
      expect(find.textContaining('45,000'), findsNothing);
      expect(find.textContaining('points'), findsNothing);
      expect(find.text('Coming soon'), findsNWidgets(2));
      expect(find.text('Sign in with Apple'), findsNothing);
      expect(find.text('Continue with Google'), findsOneWidget);
      expect(find.text('Explore as guest'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Explore as guest closes Sign In', (tester) async {
      await openSignIn(tester);
      await tester.tap(find.text('Explore as guest'));
      await tester.pumpAndSettle();
      expect(find.text('open'), findsOneWidget);
      expect(auth.isGuest, isTrue);
    });

    testWidgets('Create account: validation before any request',
        (tester) async {
      await openCreateAccount(tester);
      await tester.tap(find.text('Create account'));
      await tester.pumpAndSettle();
      expect(find.text('Please enter your name.'), findsOneWidget);
      expect(find.text('Enter a valid email address.'), findsOneWidget);
      expect(find.text('Use at least 8 characters.'), findsOneWidget);
      expect(auth.isGuest, isTrue);
    });

    testWidgets('Create account: 409 banner with Sign in', (tester) async {
      repo.registerResult = Result.error(_http(409,
          'This email is already registered. Please log in or continue with Google.'));
      await openCreateAccount(tester);
      await fillCreateAccount(tester);
      expect(find.text('This email is already registered.'), findsOneWidget);

      await tester.tap(find.widgetWithText(TextButton, 'Sign in'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);
      // The email carries over.
      expect(find.text('aisyah@example.com'), findsOneWidget);
    });

    testWidgets('Create account: new account shows Welcome, then Home',
        (tester) async {
      await openCreateAccount(tester);
      await fillCreateAccount(tester);
      expect(auth.isAuthenticated, isTrue);
      expect(find.text('Selamat Datang, Aisyah!'), findsOneWidget);
      expect(find.textContaining('pts'), findsNothing);
      expect(find.textContaining('e-books unlocked'), findsNothing);
      expect(find.textContaining('syncs'), findsNothing);

      await tester.tap(find.text('Start exploring'));
      await tester.pumpAndSettle();
      expect(find.text('open'), findsOneWidget);
    });

    testWidgets('Email sign-in: wrong password and Google-only account',
        (tester) async {
      await openCreateAccount(tester);
      await tester.tap(find.text('Already have an account? Sign in'));
      await tester.pumpAndSettle();

      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'aisyah@example.com');
      await tester.enterText(fields.at(1), 'wrongpass');

      repo.loginResult =
          Result.error(_http(401, 'Incorrect email or password.'));
      await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
      await tester.pumpAndSettle();
      expect(find.text('Incorrect email or password.'), findsOneWidget);
      expect(find.text('Continue with Google'), findsOneWidget);

      repo.loginResult = Result.error(_http(401,
          'This account uses Google sign-in. Please continue with Google.'));
      await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
      await tester.pumpAndSettle();
      expect(find.text('This account uses Google sign-in.'), findsOneWidget);
      // One in the banner, one below the form.
      expect(find.text('Continue with Google'), findsNWidgets(2));

      // Existing account: no Welcome, every auth screen closes.
      await tester.tap(find.text('Continue with Google').first);
      await tester.pumpAndSettle();
      expect(auth.isAuthenticated, isTrue);
      expect(find.text('open'), findsOneWidget);
    });

    testWidgets('Forgot password: success state with countdown',
        (tester) async {
      await openCreateAccount(tester);
      await tester.tap(find.text('Already have an account? Sign in'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Forgot password?'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'a@b.co');
      await tester.tap(find.text('Send reset link'));
      await tester.pump();
      expect(find.text('Check your inbox'), findsOneWidget);
      expect(find.text('Resend link in 2:00'), findsOneWidget);
      expect(find.textContaining('If an account exists for a@b.co'),
          findsOneWidget);

      await tester.tap(find.text('Back to sign in'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);
    });

    testWidgets('verify banner: resend 429 shows the server message',
        (tester) async {
      repo.loginResult = Result.ok(_session(member: _member(verified: false)));
      await auth.login(email: 'a@b.co', password: '12345678');
      repo.resendResult =
          Result.error(_http(429, 'Please wait before resending.'));
      await pumpHost(tester, body: const VerifyEmailBanner());

      expect(find.text('Please verify your email — check your inbox.'),
          findsOneWidget);
      await tester.tap(find.text('Resend'));
      await tester.pumpAndSettle();
      expect(find.text('Please wait before resending.'), findsOneWidget);

      await tester.tap(find.byTooltip('Dismiss'));
      await tester.pumpAndSettle();
      expect(find.text('Please verify your email — check your inbox.'),
          findsNothing);
    });

    testWidgets('Email sign-up: Verify, then Welcome once verified',
        (tester) async {
      repo.registerResult =
          Result.ok(_session(isNew: true, member: _member(verified: false)));
      await openCreateAccount(tester);
      await fillCreateAccount(tester);

      expect(find.text('Verify your email'), findsOneWidget);
      expect(find.textContaining('aisyah@example.com'), findsOneWidget);
      expect(find.text('Selamat Datang, Aisyah!'), findsNothing);
      expect(find.textContaining('Resend email in'), findsOneWidget);

      repo.meResult = Result.ok(_session(member: _member(verified: false)));
      await tester.tap(find.text("I've verified"));
      await tester.pumpAndSettle();
      expect(
          find.text('Not verified yet — check your inbox and spam folder.'),
          findsOneWidget);

      repo.meResult = Result.ok(_session(member: _member(verified: true)));
      await tester.tap(find.text("I've verified"));
      await tester.pumpAndSettle();
      expect(find.text('Verify your email'), findsNothing);
      expect(find.text('Selamat Datang, Aisyah!'), findsOneWidget);

      await tester.tap(find.text('Start exploring'));
      await tester.pumpAndSettle();
      expect(find.text('open'), findsOneWidget);
    });

    testWidgets('Email sign-up: Skip for now goes Home with the banner',
        (tester) async {
      repo.registerResult =
          Result.ok(_session(isNew: true, member: _member(verified: false)));
      await openCreateAccount(tester);
      await fillCreateAccount(tester);
      await tester.tap(find.text('Skip for now'));
      await tester.pumpAndSettle();
      expect(find.text('open'), findsOneWidget);
      expect(find.text('Selamat Datang, Aisyah!'), findsNothing);
      expect(auth.showVerifyBanner, isTrue);
    });

    testWidgets('Banner: I\'ve verified shows "Email verified ✓"',
        (tester) async {
      repo.loginResult = Result.ok(_session(member: _member(verified: false)));
      await auth.login(email: 'a@b.co', password: '12345678');
      await pumpHost(tester, body: const VerifyEmailBanner());

      repo.meResult = Result.ok(_session(member: _member(verified: false)));
      await tester.tap(find.text("I've verified"));
      await tester.pumpAndSettle();
      expect(
          find.text('Not verified yet — check your inbox and spam folder.'),
          findsOneWidget);

      repo.meResult = Result.ok(_session(member: _member(verified: true)));
      await tester.tap(find.text("I've verified"));
      await tester.pumpAndSettle();
      expect(find.text('Email verified ✓'), findsOneWidget);
      expect(find.text('Please verify your email — check your inbox.'),
          findsNothing);
    });
  });
}
