import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:kltheguide/core/config/ebook_config.dart';
import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/models/ebook_item.dart';
import 'package:kltheguide/data/repositories/ebook_repository.dart';

/// The E-Book tab's two modes (segmented control).
enum EbookMode { readFree, buyPrint }

/// A "Read free" section: one category's readable books.
class EbookSection {
  const EbookSection({required this.category, required this.books});

  final EbookCategory category;
  final List<EbookItem> books;
}

/// One category's load state.
class _CategoryState {
  List<EbookItem>? items;
  Exception? error;
  bool loading = true;
}

/// The E-Book tab (designs 15 and 15b): every category from [EbookConfig]
/// loaded cache-first and in parallel, so sections appear as they arrive.
class EbookLibraryViewModel extends ChangeNotifier {
  EbookLibraryViewModel({
    required EbookRepository repository,
    List<EbookCategory> categories = EbookConfig.categories,
  })  : _repository = repository,
        _categories = categories;

  final EbookRepository _repository;
  final List<EbookCategory> _categories;
  final Map<String, _CategoryState> _states = {};
  final List<StreamSubscription<Result<List<EbookItem>>>> _subscriptions = [];
  bool _disposed = false;

  EbookMode _mode = EbookMode.readFree;
  EbookMode get mode => _mode;

  void setMode(EbookMode mode) {
    if (mode == _mode) return;
    _mode = mode;
    notifyListeners();
  }

  // ------------------------------------------------------------- Loading

  void load() {
    _cancel();
    for (final category in _categories) {
      final state = _states.putIfAbsent(category.code, _CategoryState.new)
        ..loading = true
        ..error = null;
      _subscriptions.add(_repository.watchEbooks(category.code).listen(
        (result) {
          switch (result) {
            case Ok(:final value):
              state
                ..items = value
                ..error = null;
            case Error(:final error):
              state.error = error;
          }
          _notify();
        },
        onDone: () {
          state.loading = false;
          _notify();
        },
      ));
    }
    _notify();
  }

  Future<void> refresh() async {
    load();
    // Let the pull-to-refresh spinner run until the network answers.
    while (!_disposed && isLoading) {
      await Future<void>.delayed(const Duration(milliseconds: 150));
    }
  }

  /// Some category is still waiting for the network.
  bool get isLoading => _states.values.any((s) => s.loading);

  /// Nothing to show yet and still loading.
  bool get isInitialLoading => !hasAnyData && isLoading;

  bool get hasAnyData => _states.values.any((s) => s.items != null);

  /// Every category failed and nothing was saved: show the error view.
  bool get hasError =>
      !isLoading &&
      !hasAnyData &&
      _states.values.any((s) => s.error != null);

  // ----------------------------------------------------------- Read free

  List<EbookItem> _readable(String code) => [
        for (final item in _states[code]?.items ?? const <EbookItem>[])
          if (item.canRead) item,
      ];

  /// The hero: the newest readable book of [EbookConfig.primaryCategory]
  /// (highest `ebook_year_published`, then highest `id`; see
  /// [EbookItem.newestOf]).
  EbookItem? get latestEdition =>
      EbookItem.newestOf(_readable(EbookConfig.primaryCategory));

  /// One section per category with readable books, in config order. The
  /// hero book isn't repeated in its section.
  List<EbookSection> get readSections {
    final hero = latestEdition;
    return [
      for (final category in _categories)
        if (_readable(category.code).where((b) => !identical(b, hero))
            case final books when books.isNotEmpty)
          EbookSection(category: category, books: books.toList()),
    ];
  }

  /// The guest preview length for the strip: what `appEbook` sends (the
  /// most common value across books), or the config fallback only when no
  /// book has one.
  int get previewPages {
    final counts = <int, int>{};
    for (final s in _states.values) {
      for (final item in s.items ?? const <EbookItem>[]) {
        final n = item.previewPages;
        if (n != null) counts[n] = (counts[n] ?? 0) + 1;
      }
    }
    if (counts.isEmpty) return EbookConfig.fallbackPreviewPages;
    return counts.entries.reduce((a, b) => b.value > a.value ? b : a).key;
  }

  // ----------------------------------------------------------- Buy print

  /// Print books, all categories: in stock first (config order, then server
  /// order), sold out after. Titles never sold in print are left out.
  List<EbookItem> get printBooks {
    final inStock = <EbookItem>[];
    final soldOut = <EbookItem>[];
    for (final category in _categories) {
      for (final item in _states[category.code]?.items ?? const <EbookItem>[]) {
        if (EbookConfig.excludedPrintTitles.contains(item.title.trim())) {
          continue;
        }
        (item.inStock ? inStock : soldOut).add(item);
      }
    }
    return [...inStock, ...soldOut];
  }

  /// The "Latest" badge: the newest print book that can be bought (same
  /// rule as [latestEdition]).
  EbookItem? get latestPrint =>
      EbookItem.newestOf(printBooks.where((b) => b.inStock));

  // ------------------------------------------------------------- Helpers

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  void _cancel() {
    for (final s in _subscriptions) {
      s.cancel();
    }
    _subscriptions.clear();
  }

  @override
  void dispose() {
    _disposed = true;
    _cancel();
    super.dispose();
  }
}
