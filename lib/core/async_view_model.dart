import 'package:flutter/foundation.dart';
import 'package:kltheguide/core/result.dart';

/// Where an [AsyncViewModel] is in its load cycle.
enum AsyncStatus {
  /// [AsyncViewModel.load] has not been called yet.
  idle,

  /// A load is running. [AsyncViewModel.data] may still hold the previous
  /// value (during a refresh).
  loading,

  /// The last load succeeded; [AsyncViewModel.data] holds its value.
  data,

  /// The last load failed; [AsyncViewModel.error] says why.
  /// [AsyncViewModel.data] may still hold an earlier value.
  error,
}

/// Base for view models that load one value of type [T], with loading,
/// error and data states. The successor of `ApiFutureView`: a page renders
/// a spinner, retry prompt, empty view or content from this model instead of
/// from a `FutureBuilder`.
///
/// Subclasses implement [fetch], usually by calling a repository:
///
/// ```dart
/// class ShopViewModel extends AsyncViewModel<List<JsonMap>> {
///   ShopViewModel(this._places);
///   final PlaceRepository _places;
///
///   @override
///   Future<Result<List<JsonMap>>> fetch() => _places.getListings('appShop');
///
///   @override
///   bool isEmptyData(List<JsonMap> data) => data.isEmpty;
/// }
/// ```
///
/// Create it with `ChangeNotifierProvider(create: (_) => ShopViewModel(...)
/// ..load())` and listen with `context.watch` or a `Consumer`.
abstract class AsyncViewModel<T> extends ChangeNotifier {
  AsyncViewModel({ValueListenable<bool>? cachedContentFlag})
      : _cachedContentFlag = cachedContentFlag;

  /// Pass `ResponseCache.isServingCachedContent` to have
  /// [isShowingCachedContent] report when a load fell back to saved content.
  final ValueListenable<bool>? _cachedContentFlag;

  AsyncStatus _status = AsyncStatus.idle;
  T? _data;
  bool _hasData = false;
  Exception? _error;
  bool _isShowingCachedContent = false;
  int _generation = 0;
  bool _disposed = false;

  AsyncStatus get status => _status;

  /// The most recent successfully loaded value, kept through later loads
  /// and errors. Check [hasData] first: null may be a valid value of [T].
  T? get data => _data;
  bool get hasData => _hasData;

  /// Why the last load failed; null unless [status] is [AsyncStatus.error].
  Exception? get error => _error;

  bool get isLoading => _status == AsyncStatus.loading;
  bool get hasError => _status == AsyncStatus.error;

  /// True when the loaded data is empty, as decided by [isEmptyData].
  bool get isEmpty => _hasData && isEmptyData(_data as T);

  /// True when the current [data] came from the offline cache, not the
  /// network. Only tracked when a `cachedContentFlag` was passed.
  bool get isShowingCachedContent => _isShowingCachedContent;

  /// Loads the value. Implemented by subclasses; must not throw.
  @protected
  Future<Result<T>> fetch();

  /// Whether a loaded value counts as "nothing here". Override for list
  /// data; defaults to never empty.
  @protected
  bool isEmptyData(T data) => false;

  /// Runs [fetch] and updates the state. Calling it again while a load is
  /// running starts a new load; the older one's answer is ignored.
  Future<void> load() async {
    final generation = ++_generation;
    _status = AsyncStatus.loading;
    _error = null;
    notifyListeners();

    final result = await fetch();
    if (_disposed || generation != _generation) return;

    switch (result) {
      case Ok(:final value):
        _data = value;
        _hasData = true;
        _status = AsyncStatus.data;
        _isShowingCachedContent = _cachedContentFlag?.value ?? false;
      case Error(:final error):
        _error = error;
        _status = AsyncStatus.error;
    }
    notifyListeners();
  }

  /// Reloads, keeping the current [data] visible while loading.
  Future<void> refresh() => load();

  /// Same as [load]; named for the retry button of an error view.
  Future<void> retry() => load();

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
