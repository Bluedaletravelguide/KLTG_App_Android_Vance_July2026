import 'package:flutter_test/flutter_test.dart';
import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/services/api_exception.dart';
import 'package:kltheguide/data/services/response_cache.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const failure = ApiException(ApiErrorKind.network, 'offline');
  int parse(Object? json) => json as int;

  late ResponseCache cache;
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    cache = ResponseCache();
  });

  Stream<Result<int>> run(Result<Object?> network,
          {Duration maxAge = const Duration(hours: 1)}) =>
      cache.cacheFirst(
        key: 'k',
        maxAge: maxAge,
        fetch: () async => network,
        parse: parse,
      );

  test('no cache, network ok: emits fresh once and saves it', () async {
    expect(await run(const Result.ok(1)).toList(),
        [isA<Ok<int>>().having((r) => r.value, 'value', 1)]);
    await Future<void>.delayed(Duration.zero); // let the save finish
    final again = await run(const Result.error(failure)).toList();
    expect(again, [isA<Ok<int>>().having((r) => r.value, 'value', 1)]);
    expect(cache.isServingCachedContent.value, isTrue);
  });

  test('cache then fresh', () async {
    await run(const Result.ok(1)).toList();
    await Future<void>.delayed(Duration.zero);
    final values = await run(const Result.ok(2)).toList();
    expect(values.map((r) => (r as Ok<int>).value), [1, 2]);
    expect(cache.isServingCachedContent.value, isFalse);
  });

  test('both fail: emits the error', () async {
    final values = await run(const Result.error(failure)).toList();
    expect(values, [isA<Error<int>>()]);
  });

  test('expired cache is ignored', () async {
    await run(const Result.ok(1)).toList();
    await Future<void>.delayed(Duration.zero);
    final values =
        await run(const Result.error(failure), maxAge: Duration.zero)
            .toList();
    expect(values, [isA<Error<int>>()]);
  });

  test('unparseable response is an error and is not saved', () async {
    expect(await run(const Result.ok('nope')).toList(), [isA<Error<int>>()]);
    await Future<void>.delayed(Duration.zero);
    expect(await run(const Result.error(failure)).toList(),
        [isA<Error<int>>()]);
  });

  test('both fail with fallback: emits the fallback', () async {
    final values = await cache
        .cacheFirst<int>(
          key: 'k',
          maxAge: const Duration(hours: 1),
          fetch: () async => const Result.error(failure),
          parse: parse,
          fallback: () => 42,
        )
        .toList();
    expect(values.map((r) => (r as Ok<int>).value), [42]);
  });
}
