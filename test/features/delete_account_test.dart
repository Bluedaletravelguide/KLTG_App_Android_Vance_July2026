import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kltheguide/data/repositories/auth_repository.dart';
import 'package:kltheguide/data/services/api_client.dart';
import 'package:kltheguide/data/services/token_storage.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';
import 'package:kltheguide/features/settings/delete_account_view_model.dart';

class _MemoryTokenStorage extends TokenStorage {
  String? token = 'old-token';

  @override
  Future<String?> read() async => token;

  @override
  Future<void> save(String token) async => this.token = token;

  @override
  Future<void> clear() async => token = null;
}

Map<String, Object?> _me({bool hasPassword = true}) => {
      'ok': true,
      'member': {
        'id': '7',
        'email': 'aisyah@example.com',
        'display_name': 'Aisyah',
        'has_password': hasPassword,
        'email_verified': true,
      },
    };

void main() {
  group('Delete account', () {
    late _MemoryTokenStorage storage;
    late AuthRepository repository;
    late AuthViewModel auth;
    late List<Map<String, String>> requests;
    // Answers to appAuthDeleteAccount and appAuthMe: (status, body).
    late (int, Object?) deleteAnswer;
    late (int, Object?) meAnswer;
    late bool hasPassword;
    var expiredEvents = 0;

    setUp(() async {
      storage = _MemoryTokenStorage();
      requests = [];
      hasPassword = true;
      meAnswer = (200, null);
      deleteAnswer = (200, {'ok': true});
      expiredEvents = 0;
      final api = ApiClient(
        httpClient: MockClient((request) async {
          final fields = Uri.splitQueryString(request.body);
          requests.add(fields);
          final (status, body) = fields.containsKey('appAuthDeleteAccount')
              ? deleteAnswer
              : meAnswer;
          return http.Response(
              jsonEncode(body ?? _me(hasPassword: hasPassword)), status);
        }),
      );
      repository = AuthRepository(apiClient: api, tokenStorage: storage);
      repository.sessionExpired.listen((_) => expiredEvents++);
      auth = AuthViewModel(repository);
      await auth.checkSession();
      requests.clear();
    });

    test('success sends the fields, clears the token, becomes guest',
        () async {
      final vm = DeleteAccountViewModel(auth)..setUnsubscribeNewsletter(true);
      expect(vm.needsPassword, isTrue);

      final outcome = await vm.delete(password: 'secret123');

      expect(outcome, DeleteAccountOutcome.deleted);
      expect(requests.single['confirm'], 'DELETE');
      expect(requests.single['password'], 'secret123');
      expect(requests.single['unsubscribe_newsletter'], '1');
      expect(storage.token, isNull);
      expect(repository.hasToken, isFalse);
      expect(auth.isGuest, isTrue);
      expect(auth.member, isNull);
    });

    test('newsletter unchecked: the field is not sent', () async {
      await DeleteAccountViewModel(auth).delete(password: 'secret123');
      expect(requests.single.containsKey('unsubscribe_newsletter'), isFalse);
    });

    test('wrong password keeps the member signed in', () async {
      deleteAnswer = (401, {'ok': false, 'error': 'Incorrect password.'});
      final vm = DeleteAccountViewModel(auth);

      final outcome = await vm.delete(password: 'wrong');
      await pumpEventQueue();

      expect(outcome, DeleteAccountOutcome.wrongPassword);
      expect(vm.failure, DeleteAccountOutcome.wrongPassword);
      expect(auth.isAuthenticated, isTrue);
      expect(storage.token, 'old-token');
      expect(expiredEvents, 0);
      // The session was checked with appAuthMe.
      expect(requests.last.containsKey('appAuthMe'), isTrue);
    });

    test('401 with a dead session signs out', () async {
      deleteAnswer = (401, {'ok': false, 'error': 'Please sign in.'});
      meAnswer = (401, {'ok': false, 'error': 'Please sign in.'});

      final outcome =
          await DeleteAccountViewModel(auth).delete(password: 'secret123');
      await pumpEventQueue();

      expect(outcome, DeleteAccountOutcome.sessionExpired);
      expect(auth.isGuest, isTrue);
      expect(storage.token, isNull);
    });

    test('account without a password sends no password', () async {
      hasPassword = false;
      await auth.refreshMember();
      requests.clear();
      final vm = DeleteAccountViewModel(auth);
      expect(vm.needsPassword, isFalse);

      final outcome = await vm.delete(password: 'ignored');

      expect(outcome, DeleteAccountOutcome.deleted);
      expect(requests.single.containsKey('password'), isFalse);
    });

    test('server error keeps the member and its message', () async {
      deleteAnswer = (200, {'ok': false, 'error': 'Try again later.'});
      final vm = DeleteAccountViewModel(auth);

      final outcome = await vm.delete(password: 'secret123');

      expect(outcome, DeleteAccountOutcome.failed);
      expect(vm.failureMessage, 'Try again later.');
      expect(auth.isAuthenticated, isTrue);
    });
  });
}
