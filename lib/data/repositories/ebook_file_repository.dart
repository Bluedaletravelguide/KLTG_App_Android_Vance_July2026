import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:kltheguide/core/config/ebook_config.dart';
import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/models/ebook_item.dart';
import 'package:kltheguide/data/services/api_client.dart';
import 'package:kltheguide/data/services/ebook_file_loader.dart';
import 'package:kltheguide/data/services/ebook_file_store.dart';
import 'package:pdfrx/pdfrx.dart';

/// An open e-book, ready for the reader. Call [close] when done.
class EbookDocument {
  EbookDocument._(this._file, {required this.viaFallback, this.appPageLimit, this.previewPages});

  final OpenedEbookFile _file;

  /// Came from the old `content` URL because the server has no
  /// `appEbookFile`.
  final bool viaFallback;

  /// Pages a guest may read when the app must enforce the limit itself
  /// (fallback: the file is the full book). Null when no limit applies
  /// here (members, or the server already sent a preview copy).
  final int? appPageLimit;

  /// The guest preview length (from the server or `appEbook`).
  final int? previewPages;

  PdfDocument get document => _file.document;

  /// The server sent a preview copy (a guest), not the full book.
  bool get isPreviewCopy => _file.isPreviewCopy;

  /// The reader limits the guest to a preview, either way.
  bool get isPreview => isPreviewCopy || appPageLimit != null;

  bool get fromCache => _file.fromCache;
  ValueListenable<double> get savedFraction => _file.savedFraction;

  Future<void> close() => _file.close();
}

/// Opens e-book PDFs: through `appEbookFile` (POST `id`, with the member's
/// token when signed in; guests get the server's preview copy), or, when
/// the server has no `appEbookFile`, from the book's `content` URL with
/// the guest limit enforced by the app. Files are cached on the device
/// ([EbookFileStore]), so a book opened once opens offline.
class EbookFileRepository {
  EbookFileRepository({
    required ApiClient apiClient,
    required EbookFileStore store,
    EbookFileLoader? loader,
  })  : _api = apiClient,
        _store = store,
        _loader = loader ?? EbookFileLoader(store: store);

  final ApiClient _api;
  final EbookFileStore _store;
  final EbookFileLoader _loader;

  /// Opens [book] for a member ([signedIn]) or a guest. [onProgress] gets
  /// 0..1 while the first pages load (null when the size is unknown).
  Future<Result<EbookDocument>> open(
    EbookItem book, {
    required bool signedIn,
    void Function(double? fraction)? onProgress,
  }) async {
    try {
      final id = book.id;
      if (id != null) {
        try {
          return Result.ok(await _openViaApi(book, id, signedIn, onProgress));
        } on EbookFileUnavailable catch (e) {
          debugPrint('EbookFileRepository: appEbookFile unavailable ($e), '
              'using the content URL');
        } on EbookFileChanged {
          return Result.ok(await _openViaApi(book, id, signedIn, onProgress));
        }
      }
      if (!book.canRead) {
        return const Result.error(
            EbookFileException('This book has no e-book edition.'));
      }
      return Result.ok(await _openViaUrl(book, signedIn, onProgress));
    } on Exception catch (e) {
      return Result.error(e);
    } catch (e) {
      return Result.error(EbookFileException('Could not open this book: $e'));
    }
  }

  Future<EbookDocument> _openViaApi(
    EbookItem book,
    int id,
    bool signedIn,
    void Function(double?)? onProgress,
  ) async {
    final member = signedIn && _api.hasAuthToken;
    final token = _api.authToken;
    final remote = EbookRemote.post(
      _api.baseUri,
      {
        'appEbookFile': '1',
        'id': '$id',
        if (member) 'token': token!,
      },
      headers: {if (member) 'Authorization': 'Bearer $token'},
    );
    final key = 'b$id';
    final kind = member ? EbookFileKind.full : EbookFileKind.preview;

    final cached = await _loader.openCached(
      await _store.slot(kind, key),
      remote: remote,
      expectedSize: kind == EbookFileKind.full ? book.fileSize : null,
    );
    final file = cached ??
        await _loader.openRemote(
          remote: remote,
          expectPreview: !member,
          sizeHint: member ? book.fileSize : null,
          slotFor: (isPreview) => _store.slot(
              isPreview ? EbookFileKind.preview : EbookFileKind.full, key),
          onProgress: onProgress,
        );
    return EbookDocument._(
      file,
      viaFallback: false,
      previewPages: file.previewPages ?? book.previewPages,
    );
  }

  Future<EbookDocument> _openViaUrl(
    EbookItem book,
    bool signedIn,
    void Function(double?)? onProgress,
  ) async {
    final uri = Uri.parse(book.pdfUrl);
    final remote = EbookRemote.get(uri);
    // The public file is the full book: one copy serves guests and members.
    final key = 'u${sha1.convert(utf8.encode(book.pdfUrl)).toString().substring(0, 20)}';
    final slot = await _store.slot(EbookFileKind.full, key);
    final file = await _loader.openCached(slot,
            remote: remote, expectedSize: book.fileSize) ??
        await _loader.openRemote(
          remote: remote,
          expectPreview: false,
          sizeHint: book.fileSize,
          slotFor: (_) async => slot,
          onProgress: onProgress,
        );
    final previewPages = book.previewPages ?? EbookConfig.fallbackPreviewPages;
    return EbookDocument._(
      file,
      viaFallback: true,
      previewPages: previewPages,
      appPageLimit: signedIn ? null : previewPages,
    );
  }
}
