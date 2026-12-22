import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:kltheguide/core/json.dart';
import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/models/auth_session.dart';
import 'package:kltheguide/data/services/api_client.dart';
import 'package:kltheguide/data/services/api_exception.dart';
import 'package:kltheguide/data/services/token_storage.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

/// The user closed the Google account picker or the Apple sign-in sheet.
/// Not an error to show.
class AuthCancelledException implements Exception {
  const AuthCancelledException();

  @override
  String toString() => 'AuthCancelledException';
}

/// What `appAuthResendVerify` did.
enum ResendVerifyStatus {
  /// A new verification email is on its way.
  sent,

  /// The email was verified in the meantime; nothing was sent.
  alreadyVerified,
}

/// Member accounts: registration, email and Google sign-in, the current
/// member, profile updates and sign-out (`appAuth*` API actions).
///
/// Owns the auth token: saves it to [TokenStorage] and hands it to
/// [ApiClient] on sign-in, and clears both on sign-out or on any 401 answer
/// to a request that carried it. [sessionExpired] reports the latter.
class AuthRepository {
  AuthRepository({
    required ApiClient apiClient,
    required TokenStorage tokenStorage,
    GoogleSignIn? googleSignIn,
    String? device,
  })  : _api = apiClient,
        _storage = tokenStorage,
        _google = googleSignIn ?? GoogleSignIn.instance,
        _device = device ?? defaultTargetPlatform.name {
    _unauthorizedSub = _api.unauthorized.listen((_) => _expireSession());
  }

  /// Web client ID of the Google Cloud project, required on Android to get
  /// an ID token the backend can verify. Pass with
  /// `--dart-define=GOOGLE_SERVER_CLIENT_ID=xxx.apps.googleusercontent.com`.
  static const String googleServerClientId =
      String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID');

  /// iOS client ID. Optional: may instead be set as `GIDClientID` in
  /// ios/Runner/Info.plist. Pass with `--dart-define=GOOGLE_IOS_CLIENT_ID=...`.
  static const String googleIosClientId =
      String.fromEnvironment('GOOGLE_IOS_CLIENT_ID');

  final ApiClient _api;
  final TokenStorage _storage;
  final GoogleSignIn _google;
  final String _device;
  late final StreamSubscription<void> _unauthorizedSub;
  final StreamController<void> _sessionExpired =
      StreamController<void>.broadcast();
  Future<void>? _googleInit;

  /// Fires when the stored token was rejected by the server (HTTP 401) and
  /// has been cleared.
  Stream<void> get sessionExpired => _sessionExpired.stream;

  /// Whether a token is loaded. Call [restoreToken] first at launch.
  bool get hasToken => _api.hasAuthToken;

  /// Loads the saved token into [ApiClient]. Returns whether one exists.
  Future<bool> restoreToken() async {
    final token = await _storage.read();
    _api.authToken = token;
    return token != null;
  }

  Future<Result<AuthSession>> register({
    required String email,
    required String password,
    required String displayName,
  }) =>
      _signIn({
        'appAuthRegister': 'true',
        'email': email.trim(),
        'password': password,
        'display_name': displayName.trim(),
        'device': _device,
      });

  Future<Result<AuthSession>> login({
    required String email,
    required String password,
  }) =>
      _signIn({
        'appAuthLogin': 'true',
        'email': email.trim(),
        'password': password,
        'device': _device,
      });

  /// Shows Google's account picker, then exchanges the account's ID token
  /// for a session. A closed picker gives [AuthCancelledException].
  Future<Result<AuthSession>> loginWithGoogle() async {
    switch (await _googleIdToken()) {
      case Ok(:final value):
        return _signIn({
          'appAuthGoogle': 'true',
          'id_token': value,
          'device': _device,
        });
      case Error(:final error):
        return Result.error(error);
    }
  }

  /// Whether Sign in with Apple is offered: iOS only for now (not web, and
  /// not Android, which would need Apple's web flow).
  static bool get supportsAppleSignIn =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  /// Shows Apple's sign-in sheet, then exchanges the identity token for a
  /// session. A closed sheet gives [AuthCancelledException].
  ///
  /// A fresh random nonce is generated per attempt: its SHA-256 goes to
  /// Apple (and comes back inside the identity token), the raw value goes
  /// to the backend, which hashes it and compares. Apple sends the name
  /// only on the first sign-in, so `given_name`/`family_name` are often
  /// empty.
  Future<Result<AuthSession>> loginWithApple() async {
    if (!supportsAppleSignIn) {
      return const Result.error(ApiException(ApiErrorKind.server,
          'Sign in with Apple is not available on this device.'));
    }
    final rawNonce = _generateNonce();
    final AuthorizationCredentialAppleID credential;
    try {
      credential = await SignInWithApple.getAppleIDCredential(
        scopes: const [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: sha256.convert(utf8.encode(rawNonce)).toString(),
      );
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) {
        return const Result.error(AuthCancelledException());
      }
      debugPrint('Apple sign-in failed: $e');
      return Result.error(ApiException(
          ApiErrorKind.server, 'Apple sign-in failed: ${e.message}',
          cause: e));
    } on Exception catch (e) {
      // SignInWithAppleNotSupportedException, credential errors,
      // PlatformException.
      debugPrint('Apple sign-in failed: $e');
      return Result.error(ApiException(
          ApiErrorKind.server, 'Apple sign-in failed.',
          cause: e));
    }

    final identityToken = credential.identityToken;
    if (identityToken == null || identityToken.isEmpty) {
      return const Result.error(ApiException(
          ApiErrorKind.server, 'Apple did not return an identity token.'));
    }
    return _signIn({
      'appAuthApple': 'true',
      'identity_token': identityToken,
      'nonce': rawNonce,
      'given_name': credential.givenName ?? '',
      'family_name': credential.familyName ?? '',
      'device': _device,
    });
  }

  /// The current member and whether to prompt for the profile. A 401
  /// clears the token.
  Future<Result<AuthSession>> me() => _authed({'appAuthMe': 'true'});

  /// Asks the server to email a password reset link (`appAuthForgotPassword`).
  /// The server answers the same whether or not an account exists; the
  /// value is its message, if any. The link opens a page on the website.
  Future<Result<String?>> forgotPassword(String email) async {
    final result = await _send(
      {'appAuthForgotPassword': 'true', 'email': email.trim()},
      sendToken: false,
    );
    return result.map((json) {
      final message = json['message']?.toString();
      return (message == null || message.isEmpty) ? null : message;
    });
  }

  /// Sends the verification email again (`appAuthResendVerify`). Fails with
  /// HTTP 429 (and the server's message) if one was sent in the last two
  /// minutes; a 401 clears the token.
  Future<Result<ResendVerifyStatus>> resendVerification() async {
    if (!hasToken) {
      return const Result.error(ApiException(
          ApiErrorKind.http, 'Please sign in first.',
          statusCode: 401));
    }
    final result = await _send({'appAuthResendVerify': 'true'});
    if (result case Error(:final error)
        when error is ApiException && error.isUnauthorized) {
      await _expireSession();
    }
    return result.map((json) => jsonBool(json['already_verified'])
        ? ResendVerifyStatus.alreadyVerified
        : ResendVerifyStatus.sent);
  }

  Future<Result<AuthSession>> updateProfile({
    required String displayName,
    required String ageGroup,
    required String country,
    required String state,
    required List<String> interests,
    required bool newsletter,
  }) =>
      _authed(
        {
          'appAuthProfile': 'true',
          'display_name': displayName.trim(),
          'age_group': ageGroup,
          'country': country,
          'state': state,
          'newsletter': newsletter ? '1' : '0',
        },
        listFields: {'interests': interests},
      );

  /// Signs out on the server, then clears the token and the Google session
  /// whatever the server answered: the member is signed out locally either
  /// way.
  Future<Result<void>> logout() async {
    Result<void> result = const Result.ok(null);
    if (hasToken) {
      final response = await _send({'appAuthLogout': 'true'});
      if (response case Error(:final error)) result = Result.error(error);
    }
    await _signOutLocally();
    return result;
  }

  /// Deletes the member's account for good (`appAuthDeleteAccount`).
  /// [password] is required by the server only when the member has one
  /// (`has_password`). On success the token and the Google session are
  /// cleared.
  ///
  /// The server answers HTTP 401 both for a wrong password and for a dead
  /// session. A wrong password must not sign the member out, so the 401 is
  /// not reported as an expired session; instead the session is checked
  /// with `appAuthMe`, which clears the token if it really is dead. After a
  /// 401, [hasToken] therefore tells the two cases apart.
  Future<Result<void>> deleteAccount({
    String? password,
    bool unsubscribeNewsletter = false,
  }) async {
    if (!hasToken) {
      return const Result.error(ApiException(
          ApiErrorKind.http, 'Please sign in first.',
          statusCode: 401));
    }
    final result = await _send({
      'appAuthDeleteAccount': 'true',
      'confirm': 'DELETE',
      if (password != null && password.isNotEmpty) 'password': password,
      if (unsubscribeNewsletter) 'unsubscribe_newsletter': '1',
    }, reportUnauthorized: false);
    switch (result) {
      case Ok():
        await _signOutLocally();
        return const Result.ok(null);
      case Error(:final error):
        if (error is ApiException && error.isUnauthorized) {
          if (password == null || password.isEmpty) {
            // No password was checked: the session itself was rejected.
            await _expireSession();
          } else {
            await me();
          }
        }
        return Result.error(error);
    }
  }

  void dispose() {
    _unauthorizedSub.cancel();
    _sessionExpired.close();
  }

  // --- internals ---

  /// Register/login: sent without any old token; saves the new one.
  Future<Result<AuthSession>> _signIn(Map<String, String> fields) async {
    final result =
        (await _send(fields, sendToken: false)).map(AuthSession.fromJson);
    if (result case Ok(:final value)) {
      final token = value.token;
      if (token == null) {
        return const Result.error(ApiException(
            ApiErrorKind.badResponse, 'Sign-in response had no token'));
      }
      await _saveToken(token);
    }
    return result;
  }

  /// Calls needing a session. Saves a rotated token if the server sends one.
  Future<Result<AuthSession>> _authed(
    Map<String, String> fields, {
    Map<String, List<String>> listFields = const {},
  }) async {
    if (!hasToken) {
      return const Result.error(ApiException(
          ApiErrorKind.http, 'Please sign in first.',
          statusCode: 401));
    }
    final result = (await _send(fields, listFields: listFields))
        .map(AuthSession.fromJson);
    switch (result) {
      case Ok(:final value) when value.token != null:
        await _saveToken(value.token!);
      case Error(:final error) when error is ApiException && error.isUnauthorized:
        await _expireSession();
      default:
        break;
    }
    return result;
  }

  /// POSTs and checks the `{"ok":...}` envelope. A failure carries the
  /// server's `error` message as-is, and the HTTP status.
  Future<Result<JsonMap>> _send(
    Map<String, String> fields, {
    Map<String, List<String>> listFields = const {},
    bool sendToken = true,
    bool reportUnauthorized = true,
  }) async {
    final raw = await _api.postRaw(fields,
        listFields: listFields,
        sendToken: sendToken,
        reportUnauthorized: reportUnauthorized);
    final ApiResponse response;
    switch (raw) {
      case Ok(:final value):
        response = value;
      case Error(:final error):
        return Result.error(error);
    }

    final decoded = ApiClient.decodeJson(response.body).valueOrNull;
    final json = decoded is Map ? decoded.cast<String, dynamic>() : null;
    final serverMessage = json?['error']?.toString();

    if (response.isSuccess && json != null && jsonBool(json['ok'])) {
      return Result.ok(json);
    }
    return Result.error(ApiException(
      response.isSuccess ? ApiErrorKind.server : ApiErrorKind.http,
      (serverMessage != null && serverMessage.isNotEmpty)
          ? serverMessage
          : json == null
              ? 'Unexpected response from server (HTTP ${response.statusCode}).'
              : 'Request failed (HTTP ${response.statusCode}).',
      statusCode: response.statusCode,
    ));
  }

  Future<Result<String>> _googleIdToken() async {
    if (googleServerClientId.isEmpty) {
      return const Result.error(ApiException(ApiErrorKind.server,
          'Google sign-in is not configured (GOOGLE_SERVER_CLIENT_ID).'));
    }
    try {
      await (_googleInit ??= _google.initialize(
        serverClientId: googleServerClientId,
        clientId: (defaultTargetPlatform == TargetPlatform.iOS &&
                googleIosClientId.isNotEmpty)
            ? googleIosClientId
            : null,
      ));
      if (!_google.supportsAuthenticate()) {
        return const Result.error(ApiException(ApiErrorKind.server,
            'Google sign-in is not supported on this platform.'));
      }
      final account = await _google.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        return const Result.error(ApiException(
            ApiErrorKind.server, 'Google did not return an ID token.'));
      }
      return Result.ok(idToken);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return const Result.error(AuthCancelledException());
      }
      debugPrint('Google sign-in failed: $e');
      // A failed initialize must be retried on the next attempt.
      if (e.code == GoogleSignInExceptionCode.clientConfigurationError ||
          e.code == GoogleSignInExceptionCode.providerConfigurationError) {
        _googleInit = null;
      }
      return Result.error(ApiException(ApiErrorKind.server,
          'Google sign-in failed: ${e.description ?? e.code.name}'));
    } on Exception catch (e) {
      debugPrint('Google sign-in failed: $e');
      return Result.error(ApiException(
          ApiErrorKind.server, 'Google sign-in failed.',
          cause: e));
    }
  }

  /// A random nonce from a cryptographically secure generator.
  static String _generateNonce([int length = 32]) {
    const charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(length, (_) => charset[random.nextInt(charset.length)])
        .join();
  }

  Future<void> _saveToken(String token) async {
    _api.authToken = token;
    await _storage.save(token);
  }

  Future<void> _clearToken() async {
    _api.authToken = null;
    await _storage.clear();
  }

  /// Clears the token and the Google session (sign-out, deleted account).
  Future<void> _signOutLocally() async {
    await _clearToken();
    if (_googleInit != null) {
      try {
        await _google.signOut();
      } on Exception catch (e) {
        debugPrint('Google signOut failed: $e');
      }
    }
  }

  /// Clears a rejected token and announces it, once per token.
  Future<void> _expireSession() async {
    if (!hasToken) return;
    await _clearToken();
    if (!_sessionExpired.isClosed) _sessionExpired.add(null);
  }
}
