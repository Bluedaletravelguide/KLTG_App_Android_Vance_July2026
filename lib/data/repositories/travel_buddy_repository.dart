import 'dart:convert';

import 'package:kltheguide/core/json.dart';
import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/models/travel_buddy_reply.dart';
import 'package:kltheguide/data/services/api_client.dart';
import 'package:kltheguide/data/services/api_exception.dart';
import 'package:kltheguide/data/services/response_cache.dart';

/// The Travel Buddy chat: the AI answer endpoint and the offline Q&A rows
/// used by the local keyword-matching fallback.
///
/// Replaces `fetchTravelBuddyAI` and `fetchRawList('appTravelBuddyQA')` in
/// `services/api_service.dart`.
class TravelBuddyRepository {
  TravelBuddyRepository({
    required ApiClient apiClient,
    required ResponseCache cache,
  })  : _api = apiClient,
        _cache = cache;

  final ApiClient _api;
  final ResponseCache _cache;

  static const _qaAction = 'appTravelBuddyQA';

  /// The Q&A rows for the offline fallback. Cached for offline use.
  Future<Result<List<JsonMap>>> getQuestionsAndAnswers() {
    return _cache.readThrough<List<JsonMap>>(
      key: _qaAction, // same key as the old fetchRawList
      fetch: () async {
        final result = await _api.post({_qaAction: 'true'});
        return result.map(jsonObjectList);
      },
      encode: jsonEncode,
      decode: (raw) => jsonObjectList(jsonDecode(raw)),
    );
  }

  /// Asks the AI-backed Travel Buddy, with the recent conversation [history]
  /// for context. An empty answer counts as a failure, so the caller falls
  /// back to the local engine.
  Future<Result<TravelBuddyReply>> ask(
    String message,
    List<TravelBuddyMessage> history,
  ) async {
    final result = await _api.post({
      'appTravelBuddyAI': 'true',
      'message': message,
      'history': jsonEncode([for (final m in history) m.toJson()]),
    }, timeout: const Duration(seconds: 25));

    switch (result) {
      case Error(:final error):
        return Result.error(error);
      case Ok(:final value):
        final JsonMap json;
        try {
          json = jsonObject(value, 'appTravelBuddyAI');
        } on FormatException catch (e) {
          return Result.error(e);
        }
        if (json.containsKey('error')) {
          return Result.error(ApiException(
              ApiErrorKind.server, 'appTravelBuddyAI error: ${json['error']}'));
        }
        final answer = jsonString(json, 'answer');
        if (answer.isEmpty) {
          return const Result.error(
              ApiException(ApiErrorKind.server, 'Empty Travel Buddy answer'));
        }
        final replies = json['quickReplies'];
        return Result.ok(TravelBuddyReply(
          answer: answer,
          quickReplies: replies is List
              ? replies.map((e) => e.toString()).toList()
              : const [],
        ));
    }
  }
}
