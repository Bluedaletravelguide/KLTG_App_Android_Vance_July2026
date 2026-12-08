/// The outcome of an operation that can fail: either [Ok] with a value or
/// [Error] with the [Exception] that caused the failure.
///
/// Repositories return a [Result] instead of throwing, so callers handle
/// both outcomes with an exhaustive `switch`:
///
/// ```dart
/// switch (await repository.getVouchers()) {
///   case Ok(:final value):
///     show(value);
///   case Error(:final error):
///     showError(error);
/// }
/// ```
///
/// Note: [Error] shadows `dart:core`'s `Error` in any library that imports
/// this file. Use `core.Error` (with `import 'dart:core' as core;`) if you need
/// the original.
sealed class Result<T> {
  const Result();

  const factory Result.ok(T value) = Ok<T>;

  const factory Result.error(Exception error) = Error<T>;
}

/// A successful [Result] holding [value].
final class Ok<T> extends Result<T> {
  const Ok(this.value);

  final T value;

  @override
  String toString() => 'Result<$T>.ok($value)';
}

/// A failed [Result] holding the [error] that caused the failure.
final class Error<T> extends Result<T> {
  const Error(this.error);

  final Exception error;

  @override
  String toString() => 'Result<$T>.error($error)';
}

extension ResultExtensions<T> on Result<T> {
  /// The value if this is [Ok], otherwise null.
  T? get valueOrNull => switch (this) {
        Ok(:final value) => value,
        Error() => null,
      };

  /// Transforms the value of an [Ok] result; an [Error] passes through.
  ///
  /// Meant for parsing decoded JSON into models: if [transform] throws (for
  /// example a cast fails on an unexpected response shape), the result
  /// becomes an [Error] instead of the exception escaping. Throwables that
  /// are not [Exception]s, such as `TypeError`, are wrapped in a
  /// [FormatException].
  Result<R> map<R>(R Function(T value) transform) {
    switch (this) {
      case Ok(:final value):
        try {
          return Result.ok(transform(value));
        } on Exception catch (e) {
          return Result.error(e);
        } catch (e) {
          return Result.error(FormatException('Unexpected data: $e'));
        }
      case Error(:final error):
        return Result.error(error);
    }
  }
}
