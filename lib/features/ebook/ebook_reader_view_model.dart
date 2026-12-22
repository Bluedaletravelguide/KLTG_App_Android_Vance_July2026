import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/models/ebook_item.dart';
import 'package:kltheguide/data/repositories/ebook_file_repository.dart';
import 'package:kltheguide/data/services/analytics_service.dart';
import 'package:kltheguide/data/services/ebook_file_loader.dart';
import 'package:pdfrx/pdfrx.dart';

enum ReaderStatus { loading, ready, error }

/// The reader (design 22): opens [book], tracks the page, enforces the
/// guest preview and, when the guest signs in mid-book, reloads the full
/// file and stays on the same page.
///
/// [isSignedIn] and [authChanges] come from `AuthViewModel`.
class EbookReaderViewModel extends ChangeNotifier {
  EbookReaderViewModel({
    required this.book,
    required EbookFileRepository files,
    required AnalyticsService analytics,
    required bool Function() isSignedIn,
    required Listenable authChanges,
  })  : _files = files,
        _analytics = analytics,
        _isSignedIn = isSignedIn,
        _authChanges = authChanges {
    _wasSignedIn = isSignedIn();
    _authChanges.addListener(_onAuthChanged);
  }

  final EbookItem book;
  final EbookFileRepository _files;
  final AnalyticsService _analytics;
  final bool Function() _isSignedIn;
  final Listenable _authChanges;
  bool _wasSignedIn = false;
  bool _disposed = false;

  ReaderStatus _status = ReaderStatus.loading;
  double? _progress = 0;
  String? _errorMessage;
  EbookDocument? _doc;
  int _currentPage = 1;
  int _generation = 0;
  bool _upgrading = false;
  double? _upgradeProgress;
  String? _upgradeError;
  bool _signInFromReader = false;
  int? _limitLoggedForPage;

  ReaderStatus get status => _status;

  /// 0..1 while loading; null when the size is unknown.
  double? get progress => _progress;
  String? get errorMessage => _errorMessage;
  PdfDocument? get document => _doc?.document;

  /// Bumped when the document is swapped (preview -> full): the view makes
  /// a new page controller at [currentPage].
  int get generation => _generation;

  /// 1-based.
  int get currentPage => _currentPage;
  int get pageCount => _doc?.document.pages.length ?? 0;

  /// Pages that may be shown: all, or the guest preview.
  int get readablePages {
    final limit = _doc?.appPageLimit;
    return limit == null ? pageCount : (limit < pageCount ? limit : pageCount);
  }

  bool get isPreview => _doc?.isPreview ?? false;
  bool get isAtPreviewEnd => isPreview && _currentPage >= readablePages;

  /// "12 / 20" for a guest, "12 / 132" for a member.
  String get pageIndicator => '$_currentPage / $readablePages';

  /// 0..1 saved on the device; the full file keeps downloading in the
  /// background after the first pages show.
  ValueListenable<double>? get savedFraction => _doc?.savedFraction;

  /// Reloading as the full book after sign-in.
  bool get isUpgrading => _upgrading;
  double? get upgradeProgress => _upgradeProgress;

  /// Set once when the full book couldn't load after sign-in; read with
  /// [takeUpgradeError].
  String? takeUpgradeError() {
    final e = _upgradeError;
    _upgradeError = null;
    return e;
  }

  // -------------------------------------------------------------- Open

  Future<void> open() async {
    _status = ReaderStatus.loading;
    _progress = 0;
    _errorMessage = null;
    _notify();
    final signedIn = _isSignedIn();
    final result = await _files.open(
      book,
      signedIn: signedIn,
      onProgress: (fraction) {
        _progress = fraction;
        _notify();
      },
    );
    if (_disposed) {
      if (result case Ok(:final value)) unawaited(value.close());
      return;
    }
    switch (result) {
      case Ok(:final value):
        _setDocument(value);
        _status = ReaderStatus.ready;
        _logOpen(value);
      case Error(:final error):
        _status = ReaderStatus.error;
        _errorMessage = _message(error);
    }
    _notify();
  }

  Future<void> retry() => open();

  void _setDocument(EbookDocument doc) {
    final old = _doc;
    _doc = doc;
    _generation++;
    if (_currentPage > readablePages) _currentPage = readablePages;
    if (_currentPage < 1) _currentPage = 1;
    if (old != null) {
      // Let the page widgets switch to the new document before the old one
      // is disposed.
      Future<void>.delayed(const Duration(seconds: 1), old.close);
    }
  }

  // ------------------------------------------------------------- Pages

  /// Call when the visible page changes. True when the "Keep reading for
  /// free" sheet should open (a guest reached the last preview page).
  bool onPageChanged(int page) {
    if (page == _currentPage) return false;
    _currentPage = page;
    _notify();
    return _checkPreviewEnd();
  }

  /// "Next page" on the last readable page: true when the sheet should open.
  bool onNextAtEnd() => isAtPreviewEnd;

  bool _checkPreviewEnd() {
    if (!isAtPreviewEnd) return false;
    if (_limitLoggedForPage != _currentPage) {
      _limitLoggedForPage = _currentPage;
      _analytics.logEbookPreviewLimit(
        ebookId: _bookId,
        title: book.title,
        category: book.category,
        page: _currentPage,
      );
    }
    return true;
  }

  // ----------------------------------------------------- Sign-in upgrade

  /// The guest started signing in from the reader's sheet.
  void signInStarted() => _signInFromReader = true;

  void _onAuthChanged() {
    final signedIn = _isSignedIn();
    if (signedIn == _wasSignedIn) return;
    _wasSignedIn = signedIn;
    if (!signedIn || !isPreview || _status != ReaderStatus.ready) return;
    if (_signInFromReader) {
      _signInFromReader = false;
      _analytics.logEbookReaderSignIn(
        ebookId: _bookId,
        title: book.title,
        category: book.category,
      );
    }
    unawaited(_upgradeToFull());
  }

  Future<void> _upgradeToFull() async {
    if (_upgrading) return;
    _upgrading = true;
    _upgradeProgress = 0;
    _notify();
    final result = await _files.open(
      book,
      signedIn: true,
      onProgress: (fraction) {
        _upgradeProgress = fraction;
        _notify();
      },
    );
    _upgrading = false;
    if (_disposed) {
      if (result case Ok(:final value)) unawaited(value.close());
      return;
    }
    switch (result) {
      case Ok(:final value):
        _setDocument(value);
        _logOpen(value);
      case Error(:final error):
        _upgradeError = _message(error);
    }
    _notify();
  }

  // ----------------------------------------------------------- Helpers

  String get _bookId => '${book.id ?? book.title}';

  void _logOpen(EbookDocument doc) => _analytics.logEbookOpen(
        ebookId: _bookId,
        title: book.title,
        category: book.category,
        access: doc.isPreview ? 'preview' : 'full',
        source: doc.viaFallback ? 'url' : 'api',
        fromCache: doc.fromCache,
      );

  static String _message(Exception error) => switch (error) {
        EbookFileException(:final message) => message,
        PdfException() => 'This book could not be opened.',
        _ => 'Could not open this book. Please try again.',
      };

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _authChanges.removeListener(_onAuthChanged);
    final doc = _doc;
    _doc = null;
    if (doc != null) unawaited(doc.close());
    super.dispose();
  }
}
