import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/models/explore_item.dart';
import 'package:kltheguide/data/repositories/explore_repository.dart';
import 'package:kltheguide/features/explore/explore_catalog.dart';

/// A card in the grid: the item and the source it came from (for the
/// sub-category label).
class ExploreEntry {
  const ExploreEntry(this.item, this.source);

  final ExploreItem item;
  final ExploreSource source;
}

/// What the grid shows for the selected chip.
enum ExploreGridStatus {
  /// Nothing to show yet, still loading: skeletons.
  loading,

  /// Cards to show ([ExploreGridState.isLoadingMore] while other sources of
  /// the chip are still loading).
  ready,

  /// Every source answered and none has anything.
  empty,

  /// Nothing to show: every source failed and nothing was saved.
  error,
}

/// The grid for the selected chip.
class ExploreGridState {
  const ExploreGridState({
    required this.status,
    this.entries = const [],
    this.isLoadingMore = false,
    this.isOffline = false,
  });

  final ExploreGridStatus status;
  final List<ExploreEntry> entries;

  /// Some of the chip's sources are still loading (shown under the cards).
  final bool isLoadingMore;

  /// Some cards are saved content because the network failed.
  final bool isOffline;
}

/// The loading state of one source.
class _SourceState {
  StreamSubscription<Result<ExploreFeed>>? sub;
  List<ExploreItem>? items;
  Exception? error;

  /// True once the source's stream has closed: its last value is final.
  bool done = false;

  /// The current [items] are saved content.
  bool isSaved = false;

  /// Completed when [done] turns true, for pull to refresh.
  Completer<void> finished = Completer<void>();
}

/// Explore's state: the selected tab and chip, and each source's items.
///
/// Sources load lazily: only when a chip that needs them is shown. A chip
/// with several sources ("All", Places Of Worship, ...) loads them in
/// parallel and shows cards as soon as the first answers. Loaded sources
/// are kept, so switching back to a chip is instant.
class ExploreViewModel extends ChangeNotifier {
  ExploreViewModel({
    required ExploreRepository repository,
    ExploreTarget? initial,
  }) : _repository = repository {
    final target = initial ?? const ExploreTarget(ExploreTab.highlights);
    _tab = target.tab;
    _chip = _resolveChip(target);
    _ensureLoaded(_chip.sources);
  }

  final ExploreRepository _repository;
  final Map<String, _SourceState> _sources = {};
  bool _disposed = false;

  late ExploreTab _tab;
  late ExploreChip _chip;

  ExploreTab get tab => _tab;
  ExploreChip get chip => _chip;

  /// The chips to show for [tab]: "All" then the tab's own; empty for a
  /// tab with a single list.
  List<ExploreChip> get chips =>
      _tab.hasChips ? [_tab.allChip, ..._tab.chips] : const [];

  // --------------------------------------------------------- Selection

  /// Shows [tab] on its default chip ("All"), or on the chip [chipId].
  void selectTab(ExploreTab tab, {String? chipId}) =>
      open(ExploreTarget(tab, chipId: chipId));

  /// Shows the chip [chipId] of the current tab.
  void selectChip(String chipId) => open(ExploreTarget(_tab, chipId: chipId));

  /// Shows [target]'s tab and chip (an unknown chip id falls back to the
  /// tab's default chip).
  void open(ExploreTarget target) {
    final chip = _resolveChip(target);
    if (target.tab == _tab && chip.id == _chip.id) return;
    _tab = target.tab;
    _chip = chip;
    _ensureLoaded(chip.sources);
    notifyListeners();
  }

  ExploreChip _resolveChip(ExploreTarget target) {
    final id = target.chipId;
    return (id == null ? null : target.tab.chipById(id)) ??
        target.tab.defaultChip;
  }

  // ----------------------------------------------------------- Loading

  /// Reloads the selected chip's sources (pull to refresh). Cards stay
  /// visible until new ones arrive. Completes when every source has
  /// answered.
  Future<void> refresh() {
    final sources = _chip.sources;
    for (final source in sources) {
      _start(source);
    }
    notifyListeners();
    return Future.wait([
      for (final source in sources) _sources[source.id]!.finished.future,
    ]);
  }

  /// Same as [refresh]; for the error view's button.
  Future<void> retry() => refresh();

  void _ensureLoaded(List<ExploreSource> sources) {
    for (final source in sources) {
      if (!_sources.containsKey(source.id)) _start(source);
    }
  }

  void _start(ExploreSource source) {
    final previous = _sources[source.id];
    previous?.sub?.cancel();
    if (previous != null && !previous.finished.isCompleted) {
      previous.finished.complete();
    }

    // Keep what is shown during a refresh.
    final state = _SourceState()
      ..items = previous?.items
      ..isSaved = previous?.isSaved ?? false;
    _sources[source.id] = state;

    state.sub = _streamFor(source).listen(
      (result) {
        switch (result) {
          case Ok(:final value):
            state.items = value.items;
            state.isSaved = value.isSaved;
            state.error = null;
          case Error(:final error):
            state.error = error;
        }
        _notify();
      },
      onDone: () {
        state.done = true;
        if (!state.finished.isCompleted) state.finished.complete();
        _notify();
      },
    );
  }

  Stream<Result<ExploreFeed>> _streamFor(ExploreSource source) =>
      switch (source.kind) {
        ExploreSourceKind.listing =>
          _repository.watchListings(source.action, category: source.category),
        ExploreSourceKind.highlights => _repository.watchHighlights(),
        ExploreSourceKind.blog => _repository.watchBlogPosts(),
      };

  // -------------------------------------------------------------- Grid

  /// The grid for the selected chip.
  ExploreGridState get grid => gridFor(_chip);

  /// The grid for [chip]: its sources' cards interleaved (one from each
  /// source in turn, so "All" mixes sub-categories), without repeats.
  ExploreGridState gridFor(ExploreChip chip) {
    final states = [
      for (final source in chip.sources) (source, _sources[source.id]),
    ];

    final lists = [
      for (final (source, state) in states)
        [for (final item in state?.items ?? const <ExploreItem>[])
          ExploreEntry(item, source)],
    ];
    final entries = <ExploreEntry>[];
    final seen = <String>{};
    final longest =
        lists.fold<int>(0, (max, l) => l.length > max ? l.length : max);
    for (var i = 0; i < longest; i++) {
      for (final list in lists) {
        if (i >= list.length) continue;
        final entry = list[i];
        if (seen.add(_identity(entry.item))) entries.add(entry);
      }
    }

    final anyPending = states.any((s) => s.$2 == null || !s.$2!.done);
    final isOffline = states.any((s) {
      final state = s.$2;
      // Saved content kept after the network failed, or a refresh that
      // failed over cards already shown.
      return state != null &&
          state.done &&
          (state.isSaved || state.error != null) &&
          (state.items?.isNotEmpty ?? false);
    });

    if (entries.isNotEmpty) {
      return ExploreGridState(
        status: ExploreGridStatus.ready,
        entries: entries,
        isLoadingMore: anyPending,
        isOffline: isOffline,
      );
    }
    if (anyPending) {
      return const ExploreGridState(status: ExploreGridStatus.loading);
    }
    // All answered, nothing to show: empty if any source succeeded.
    final anySucceeded = states.any((s) => s.$2?.items != null);
    return ExploreGridState(
      status:
          anySucceeded ? ExploreGridStatus.empty : ExploreGridStatus.error,
    );
  }

  /// The same place can be listed under two sub-categories.
  static String _identity(ExploreItem item) =>
      '${item.kind.name}|${item.title.toLowerCase()}';

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    for (final state in _sources.values) {
      state.sub?.cancel();
    }
    super.dispose();
  }
}
