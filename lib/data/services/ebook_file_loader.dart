import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:kltheguide/data/services/ebook_file_store.dart';
import 'package:pdfrx/pdfrx.dart';

/// Where a PDF comes from: `appEbookFile` (POST form) or a plain file URL
/// (GET, the old `content` link). Both are read with HTTP Range requests.
class EbookRemote {
  const EbookRemote.post(this.uri, this.fields, {this.headers = const {}})
      : method = 'POST';

  const EbookRemote.get(this.uri)
      : method = 'GET',
        fields = const {},
        headers = const {};

  final Uri uri;
  final String method;
  final Map<String, String> fields;
  final Map<String, String> headers;

  http.Request build({int? from, int? to, String? ifRange}) {
    final request = http.Request(method, uri)
      ..headers.addAll(headers)
      ..headers['Accept'] = 'application/pdf, application/json';
    if (from != null) request.headers['Range'] = 'bytes=$from-${to ?? ''}';
    if (ifRange != null) request.headers['If-Range'] = ifRange;
    if (method == 'POST') request.bodyFields = fields;
    return request;
  }
}

/// Opens PDFs with pdfrx. Replaced in tests (no native pdfium there).
class PdfOpener {
  const PdfOpener();

  Future<PdfDocument> openFile(String path) => PdfDocument.openFile(path);

  Future<PdfDocument> openCustom({
    required FutureOr<int> Function(Uint8List buffer, int position, int size)
        read,
    required int fileSize,
    required String sourceName,
    void Function()? onDispose,
  }) =>
      PdfDocument.openCustom(
        read: read,
        fileSize: fileSize,
        sourceName: sourceName,
        onDispose: onDispose,
      );
}

/// The server has no `appEbookFile` (unknown action, or 404): use the
/// book's `content` URL instead.
class EbookFileUnavailable implements Exception {
  const EbookFileUnavailable(this.reason);
  final String reason;

  @override
  String toString() => 'EbookFileUnavailable: $reason';
}

/// Opening or downloading a book failed. [message] is fit to show.
class EbookFileException implements Exception {
  const EbookFileException(this.message, {this.statusCode, this.isNetwork = false});

  final String message;
  final int? statusCode;

  /// No connection or a timeout (as opposed to a server refusal).
  final bool isNetwork;

  @override
  String toString() => 'EbookFileException($statusCode): $message';
}

/// The book changed on the server while part of it was cached.
class EbookFileChanged implements Exception {
  const EbookFileChanged();
}

/// An open PDF and its place in the cache. Call [close] when done.
class OpenedEbookFile {
  OpenedEbookFile._({
    required this.document,
    required this.slot,
    required this.fromCache,
    required ValueListenable<double> savedFraction,
    required Future<void> Function() onClose,
    this.previewPages,
  })  : _savedFraction = savedFraction,
        _onClose = onClose;

  final PdfDocument document;
  final EbookFileSlot slot;

  /// Opened from a complete copy on the device, with no network.
  final bool fromCache;

  /// `X-Ebook-Preview-Pages` (preview copies only).
  final int? previewPages;
  final ValueListenable<double> _savedFraction;
  final Future<void> Function() _onClose;
  bool _closed = false;

  bool get isPreviewCopy => slot.kind == EbookFileKind.preview;

  /// How much of the file is saved on the device, 0..1. Keeps rising while
  /// the rest downloads in the background after the first pages show.
  ValueListenable<double> get savedFraction => _savedFraction;

  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    await _onClose();
  }
}

/// Opens e-book PDFs from the network or the device cache.
///
/// A fresh open asks for the first block with a Range request. If the
/// server answers 206 the document opens at once from the blocks pdfium
/// asks for (so page 1 shows after a few hundred KB, not the whole file),
/// and the rest downloads in the background so the next open works
/// offline. If it answers 200 (no range support) the whole file is
/// downloaded with progress first.
class EbookFileLoader {
  EbookFileLoader({
    required EbookFileStore store,
    http.Client Function()? httpClient,
    this.blockSize = 512 * 1024,
    this.fillChunkBlocks = 8,
    PdfOpener opener = const PdfOpener(),
  })  : _store = store,
        _opener = opener,
        _newClient = httpClient ?? http.Client.new;

  final PdfOpener _opener;

  final EbookFileStore _store;
  final http.Client Function() _newClient;

  /// Unit of caching and of on-demand requests.
  final int blockSize;

  /// Blocks per background request (8 x 512 KB = 4 MB).
  final int fillChunkBlocks;

  static const connectTimeout = Duration(seconds: 20);
  static const idleTimeout = Duration(seconds: 30);

  /// Opens what [slot] has on the device, or null if nothing. A complete
  /// copy opens from the file (offline). A partial one resumes, fetching
  /// missing blocks from [remote].
  ///
  /// [expectedSize]: when the complete copy's size differs, the book was
  /// replaced on the server: the copy is dropped and null returned.
  Future<OpenedEbookFile?> openCached(
    EbookFileSlot slot, {
    required EbookRemote remote,
    int? expectedSize,
  }) async {
    final meta = await slot.readMeta();
    if (meta == null) return null;
    if (expectedSize != null && meta.size != expectedSize) {
      await slot.delete();
      return null;
    }
    meta.lastOpened = DateTime.now().millisecondsSinceEpoch;
    await slot.writeMeta(meta);
    _store.retain(slot);
    try {
      if (meta.isComplete) {
        final document = await _opener.openFile(slot.pdf.path);
        return OpenedEbookFile._(
          document: document,
          slot: slot,
          fromCache: true,
          previewPages: meta.previewPages,
          savedFraction: ValueNotifier(1),
          onClose: () async {
            await document.dispose();
            _store.release(slot);
          },
        );
      }
      final session = await _RangeSession.start(
        slot: slot,
        meta: meta,
        remote: remote,
        client: _newClient(),
        fillChunkBlocks: fillChunkBlocks,
        onComplete: _store.trim,
      );
      return await _openSession(session, fromCache: false);
    } catch (e) {
      _store.release(slot);
      rethrow;
    }
  }

  /// Downloads from [remote]. [slotFor] picks the cache slot once the
  /// server says (`X-Ebook-Access`) whether it sent a preview; when it
  /// doesn't say, [expectPreview] is assumed.
  ///
  /// [onProgress] gets 0..1 while loading, or null when the size is
  /// unknown. Throws [EbookFileUnavailable], [EbookFileException] or
  /// `PdfException`.
  Future<OpenedEbookFile> openRemote({
    required EbookRemote remote,
    required Future<EbookFileSlot> Function(bool isPreview) slotFor,
    required bool expectPreview,
    int? sizeHint,
    void Function(double? fraction)? onProgress,
  }) async {
    final client = _newClient();
    onProgress?.call(0);
    final http.StreamedResponse response;
    try {
      response = await client
          .send(remote.build(from: 0, to: blockSize - 1))
          .timeout(connectTimeout);
    } catch (e) {
      client.close();
      throw _networkError(e);
    }

    final type = (response.headers['content-type'] ?? '').toLowerCase();
    final ok = response.statusCode == 200 || response.statusCode == 206;
    if (!ok || !type.contains('pdf')) {
      final body = await _readSmall(response);
      client.close();
      throw _classify(response.statusCode, type, body);
    }

    final access = response.headers['x-ebook-access']?.toLowerCase();
    final isPreview = access == null ? expectPreview : access == 'preview';
    final previewPages =
        int.tryParse(response.headers['x-ebook-preview-pages'] ?? '');
    final etag = response.headers['etag'];
    final slot = await slotFor(isPreview);
    _store.retain(slot);

    try {
      await slot.delete();
      final total = _totalFromContentRange(response.headers['content-range']);
      if (response.statusCode == 206 && total != null) {
        final meta = EbookFileMeta.empty(
          size: total,
          blockSize: blockSize,
          etag: etag,
          previewPages: previewPages,
        );
        final session = await _RangeSession.start(
          slot: slot,
          meta: meta,
          remote: remote,
          client: client,
          fillChunkBlocks: fillChunkBlocks,
          onComplete: _store.trim,
        );
        void report() => onProgress?.call(session.saved.value);
        session.saved.addListener(report);
        try {
          await session.consume(response.stream, 0);
          return await _openSession(session, fromCache: false);
        } catch (_) {
          await session.close();
          rethrow;
        } finally {
          session.saved.removeListener(report);
        }
      }

      // No range support: the whole file, with progress.
      final size = await _downloadWhole(
        response,
        slot,
        sizeHint: response.contentLength ?? sizeHint,
        onProgress: onProgress,
      );
      client.close();
      final meta = EbookFileMeta.empty(
        size: size,
        blockSize: blockSize,
        etag: etag,
        previewPages: previewPages,
      )..markAllCached();
      await slot.writeMeta(meta);
      unawaited(_store.trim());
      final document = await _opener.openFile(slot.pdf.path);
      return OpenedEbookFile._(
        document: document,
        slot: slot,
        fromCache: false,
        previewPages: previewPages,
        savedFraction: ValueNotifier(1),
        onClose: () async {
          await document.dispose();
          _store.release(slot);
        },
      );
    } catch (e) {
      client.close();
      _store.release(slot);
      rethrow;
    }
  }

  Future<OpenedEbookFile> _openSession(
    _RangeSession session, {
    required bool fromCache,
  }) async {
    final PdfDocument document;
    try {
      document = await _opener.openCustom(
        read: session.read,
        fileSize: session.meta.size,
        sourceName: 'ebook:${session.slot.id}',
        onDispose: () => unawaited(session.close()),
      );
    } catch (e) {
      await session.close();
      rethrow;
    }
    session.startFill();
    return OpenedEbookFile._(
      document: document,
      slot: session.slot,
      fromCache: fromCache,
      previewPages: session.meta.previewPages,
      savedFraction: session.saved,
      onClose: () async {
        await document.dispose();
        await session.close();
        _store.release(session.slot);
      },
    );
  }

  Future<int> _downloadWhole(
    http.StreamedResponse response,
    EbookFileSlot slot, {
    int? sizeHint,
    void Function(double? fraction)? onProgress,
  }) async {
    final sink = slot.pdf.openWrite();
    var received = 0;
    try {
      await for (final chunk in response.stream.timeout(idleTimeout)) {
        sink.add(chunk);
        received += chunk.length;
        onProgress?.call(sizeHint == null || sizeHint <= 0
            ? null
            : math.min(1.0, received / sizeHint));
      }
    } catch (e) {
      await sink.close();
      await slot.delete();
      throw _networkError(e);
    }
    await sink.flush();
    await sink.close();
    if (received == 0) {
      await slot.delete();
      throw const EbookFileException('The server sent an empty file.');
    }
    return received;
  }

  static int? _totalFromContentRange(String? header) {
    if (header == null) return null;
    final m = RegExp(r'bytes\s+\d+-\d+/(\d+)').firstMatch(header);
    return m == null ? null : int.tryParse(m.group(1)!);
  }

  static Future<String> _readSmall(http.StreamedResponse response) async {
    try {
      final bytes = <int>[];
      await for (final chunk in response.stream.timeout(idleTimeout)) {
        bytes.addAll(chunk);
        if (bytes.length > 64 * 1024) break;
      }
      return utf8.decode(bytes, allowMalformed: true).trim();
    } catch (_) {
      return '';
    }
  }

  /// Not a PDF: the endpoint is missing (empty answer to an unknown action,
  /// or a 404) or it refused with `{ok:false, error}`.
  static Exception _classify(int status, String type, String body) {
    final text = body.replaceFirst('\uFEFF', '').trim();
    String? error;
    if (text.startsWith('{')) {
      try {
        final json = jsonDecode(text);
        if (json is Map && json['error'] is String) {
          error = json['error'] as String;
        }
      } on FormatException {
        // Not JSON after all.
      }
    }
    if (status == 404) return EbookFileUnavailable('HTTP 404 ${error ?? ''}');
    if (status == 200 && error == null) {
      return const EbookFileUnavailable('No PDF in the answer');
    }
    if (status == 401) {
      return EbookFileException(
        error ?? 'Your session has expired. Please sign in again.',
        statusCode: status,
      );
    }
    return EbookFileException(
      error ?? 'Could not open this book (error $status).',
      statusCode: status,
    );
  }

  static EbookFileException _networkError(Object e) {
    if (e is EbookFileException) return e;
    debugPrint('EbookFileLoader: $e');
    return const EbookFileException(
      'No connection. Check your internet and try again.',
      isNetwork: true,
    );
  }
}

/// Serialises async work (file reads and writes share one handle).
class _Lock {
  Future<void> _last = Future.value();

  Future<T> run<T>(Future<T> Function() action) {
    final previous = _last;
    final done = Completer<void>();
    _last = done.future;
    return previous.then((_) => action()).whenComplete(done.complete);
  }
}

/// A partly downloaded PDF: serves pdfium's reads from the cached blocks,
/// fetching missing ones on demand, and fills in the rest in the
/// background.
class _RangeSession {
  _RangeSession._({
    required this.slot,
    required this.meta,
    required this.remote,
    required http.Client client,
    required RandomAccessFile file,
    required this.fillChunkBlocks,
    required this.onComplete,
  })  : _client = client,
        _file = file,
        saved = ValueNotifier(meta.cachedFraction);

  static Future<_RangeSession> start({
    required EbookFileSlot slot,
    required EbookFileMeta meta,
    required EbookRemote remote,
    required http.Client client,
    required int fillChunkBlocks,
    required Future<void> Function() onComplete,
  }) async {
    await slot.writeMeta(meta);
    // Append mode opens read/write without truncating; writes go where
    // setPosition puts them.
    final file = await slot.pdf.open(mode: FileMode.append);
    return _RangeSession._(
      slot: slot,
      meta: meta,
      remote: remote,
      client: client,
      file: file,
      fillChunkBlocks: fillChunkBlocks,
      onComplete: onComplete,
    );
  }

  final EbookFileSlot slot;
  final EbookFileMeta meta;
  final EbookRemote remote;
  final int fillChunkBlocks;
  final Future<void> Function() onComplete;
  final http.Client _client;
  final RandomAccessFile _file;
  final ValueNotifier<double> saved;
  final _io = _Lock();
  final Map<int, Future<void>> _onDemand = {};
  bool _closed = false;
  bool _filling = false;

  int get _blockSize => meta.blockSize;

  /// pdfium's read callback.
  Future<int> read(Uint8List buffer, int position, int size) async {
    if (position >= meta.size) return 0;
    final length = math.min(size, meta.size - position);
    final first = position ~/ _blockSize;
    final last = (position + length - 1) ~/ _blockSize;
    for (var b = first; b <= last; b++) {
      if (!meta.isCached(b)) await _ensure(b);
      if (!meta.isCached(b)) {
        throw const EbookFileException(
          'Part of this book could not be downloaded.',
          isNetwork: true,
        );
      }
    }
    return _io.run(() async {
      if (_closed) return 0;
      await _file.setPosition(position);
      return _file.readInto(buffer, 0, length);
    });
  }

  Future<void> _ensure(int block) {
    if (meta.isCached(block)) return Future.value();
    // Block body: returning the removed future would make it wait on itself.
    return _onDemand[block] ??= _fetch(block, 1).whenComplete(() {
      _onDemand.remove(block);
    });
  }

  Future<void> _fetch(int firstBlock, int count) async {
    if (_closed) return;
    final from = firstBlock * _blockSize;
    final to = math.min(meta.size, (firstBlock + count) * _blockSize) - 1;
    final http.StreamedResponse response;
    try {
      response = await _client
          .send(remote.build(from: from, to: to, ifRange: meta.etag))
          .timeout(EbookFileLoader.connectTimeout);
    } catch (e) {
      throw EbookFileLoader._networkError(e);
    }
    if (response.statusCode == 206) {
      await consume(response.stream, from);
      return;
    }
    final type = (response.headers['content-type'] ?? '').toLowerCase();
    if (response.statusCode == 200 && type.contains('pdf')) {
      // The range was ignored: either the file changed (If-Range) or the
      // server doesn't do ranges. Take the whole body if it's the same file.
      final etag = response.headers['etag'];
      final length = response.contentLength;
      final changed = (meta.etag != null && etag != null && etag != meta.etag) ||
          (length != null && length != meta.size);
      if (changed) {
        unawaited(response.stream.drain<void>().catchError((_) {}));
        _closed = true;
        unawaited(slot.delete());
        throw const EbookFileChanged();
      }
      await consume(response.stream, 0);
      return;
    }
    unawaited(response.stream.drain<void>().catchError((_) {}));
    throw EbookFileException(
      'Could not download this book (error ${response.statusCode}).',
      statusCode: response.statusCode,
    );
  }

  /// Saves a response body that starts at [offset] (a block boundary),
  /// block by block as each one completes.
  Future<void> consume(Stream<List<int>> stream, int offset) async {
    final buffer = BytesBuilder(copy: false);
    var block = offset ~/ _blockSize;
    try {
      await for (final chunk in stream.timeout(EbookFileLoader.idleTimeout)) {
        if (_closed) return;
        buffer.add(chunk);
        while (block < meta.blockCount) {
          final need = meta.blockLength(block);
          if (buffer.length < need) break;
          final bytes = buffer.takeBytes();
          if (!meta.isCached(block)) {
            await _save(block, Uint8List.sublistView(bytes, 0, need));
          }
          if (bytes.length > need) buffer.add(Uint8List.sublistView(bytes, need));
          block++;
        }
      }
    } catch (e) {
      if (_closed) return;
      throw EbookFileLoader._networkError(e);
    }
  }

  Future<void> _save(int block, Uint8List bytes) => _io.run(() async {
        if (_closed) return;
        await _file.setPosition(block * _blockSize);
        await _file.writeFrom(bytes);
        meta.markCached(block);
        await slot.writeMeta(meta);
        saved.value = meta.cachedFraction;
      });

  /// Downloads the missing blocks in order, a chunk at a time, until the
  /// file is complete, the session closes or the network fails.
  void startFill() {
    if (_filling || _closed) return;
    _filling = true;
    unawaited(_fill());
  }

  Future<void> _fill() async {
    try {
      while (!_closed) {
        var b = 0;
        while (b < meta.blockCount && meta.isCached(b)) {
          b++;
        }
        if (b >= meta.blockCount) break;
        var count = 1;
        while (count < fillChunkBlocks &&
            b + count < meta.blockCount &&
            !meta.isCached(b + count)) {
          count++;
        }
        final before = meta.cachedBytes;
        await _fetch(b, count);
        if (meta.cachedBytes == before) break; // no progress: stop quietly
      }
      if (!_closed && meta.isComplete) {
        await _io.run(() async => _file.flush());
        await onComplete();
      }
    } catch (e) {
      debugPrint('EbookFileLoader: background download stopped: $e');
    } finally {
      _filling = false;
    }
  }

  Future<void> close() async {
    if (_closed && _fileClosed) return;
    _closed = true;
    _client.close();
    await _io.run(() async {
      if (_fileClosed) return;
      _fileClosed = true;
      try {
        await _file.close();
      } catch (_) {}
    });
  }

  bool _fileClosed = false;
}
