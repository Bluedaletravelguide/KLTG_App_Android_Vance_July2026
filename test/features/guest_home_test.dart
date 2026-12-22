import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/models/auth_session.dart';
import 'package:kltheguide/data/models/member.dart';
import 'package:kltheguide/data/repositories/auth_repository.dart';
import 'package:kltheguide/data/services/api_exception.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';
import 'package:kltheguide/features/auth/sign_in_sheet.dart';
import 'package:kltheguide/features/home/widgets/guest_home_sections.dart';
import 'package:kltheguide/generated/l10n.dart';
import 'package:provider/provider.dart';

const _member = Member(
  displayName: 'Aisyah',
  firstName: 'Aisyah',
  initials: 'A',
  email: 'a@example.com',
  picture: '',
  profileCompleted: true,
  ageGroup: '',
  country: '',
  state: '',
  interests: [],
  newsletterOptIn: false,
  hasNewNews: false,
);

/// Google sign-in answers with whatever [next] completes with.
class _FakeAuthRepository extends Fake implements AuthRepository {
  Completer<Result<AuthSession>> next = Completer();

  @override
  Stream<void> get sessionExpired => const Stream.empty();

  @override
  Future<Result<AuthSession>> loginWithGoogle() => next.future;
}

Widget _app(AuthViewModel auth, Widget child,
        {double textScale = 1}) =>
    ChangeNotifierProvider.value(
      value: auth,
      child: MaterialApp(
        localizationsDelegates: const [
          S.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: S.delegate.supportedLocales,
        home: MediaQuery.withClampedTextScaling(
          minScaleFactor: textScale,
          maxScaleFactor: textScale,
          child: Scaffold(body: child),
        ),
      ),
    );

void main() {
  late _FakeAuthRepository repo;
  late AuthViewModel auth;

  setUp(() {
    repo = _FakeAuthRepository();
    auth = AuthViewModel(repo)..continueAsGuest();
  });

  testWidgets('guest sections fit 320 wide with 1.5x text', (tester) async {
    tester.view.physicalSize = const Size(320, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app(
      auth,
      SingleChildScrollView(child: Column(children: [
        GuestHero(greeting: 'Good afternoon, Explorer', weather: null,
            onSearch: (_) {}),
        GuestPassportCard(onSignIn: () {}),
        GuestPreviewGrid(items: [
          for (final locked in [false, true, true, true])
            GuestPreviewItem(icon: Icons.lock, title: 'Locked E-Books',
                status: 'Sign in to unlock', locked: locked, onTap: () {}),
        ]),
        GuestEbookCard(coverUrl: '', onOpen: () {}),
      ])),
      textScale: 1.5,
    ));

    expect(tester.takeException(), isNull);
    expect(find.text('Guest Mode'), findsOneWidget);
    // Sign-in goes through the Sign In screen; e-books are free.
    expect(find.text('Sign in or join free'), findsOneWidget);
    expect(find.text('Read e-books'), findsOneWidget);
    expect(find.text('Continue with Google'), findsNothing);
  });

  Future<void> openSheet(WidgetTester tester) async {
    // Made inside the test's fake-async zone, so completing it reaches
    // the widgets.
    repo.next = Completer();
    await tester.pumpWidget(_app(
      auth,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showSignInSheet(context, feature: 'Vouchers'),
          child: const Text('open'),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Sign in free to unlock Vouchers.'), findsOneWidget);
  }

  testWidgets('sheet: Google sign-in success closes it', (tester) async {
    await openSheet(tester);
    await tester.tap(find.text('Continue with Google'));
    await tester.pump();
    expect(auth.isLoading, isTrue);

    repo.next.complete(const Result.ok(AuthSession(
        token: 't', member: _member, profileCompleted: true,
        showProfile: false)));
    await tester.pumpAndSettle();
    expect(auth.isAuthenticated, isTrue);
    expect(find.text('Sign in to unlock'), findsNothing);
  });

  testWidgets('sheet: failure shows the error and stays open',
      (tester) async {
    await openSheet(tester);
    await tester.tap(find.text('Continue with Google'));
    await tester.pump();
    repo.next.complete(const Result.error(
        ApiException(ApiErrorKind.network, 'offline')));
    await tester.pumpAndSettle();
    expect(auth.isGuest, isTrue);
    expect(find.text('No internet connection. Please try again.'),
        findsOneWidget);

    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(find.text('Sign in to unlock'), findsNothing);
  });
}
