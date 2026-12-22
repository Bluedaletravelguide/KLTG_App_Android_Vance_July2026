import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:kltheguide/core/config/ebook_config.dart';
import 'package:path_provider/path_provider.dart';

/// Which copy of a book a cached file holds. Guest previews and members'
/// full files live in separate folders, so signing out never leaves a
/// guest reading a member's file.
enum EbookFileKind { preview, full }

/// What is saved about one cached PDF: its size, which blocks of it are on
/// disk (a bitmap, so a half-downloaded book resumes where it stopped),
/// the server's ETag and when it was last opened (for LRU eviction).
class EbookFileMeta {
  EbookFileMeta({
    required this.size,
    required this.blockSize,
    required this.blocks,
    required this.lastOpened,
    this.etag,
    this.previewPages,
  });

  factory EbookFileMeta.empty({
    required int size,
    required int blockSize,
    String? etag,
    int? previewPages,
  }) {
    final count = (size + blockSize - 1) ~/ blockSize;
    return EbookFileMeta(
      size: size,
      blockSize: blockSize,
      blocks: Uint8List((count + 7) >> 3),
      lastOpened: DateTime.now().millisecondsSinceEpoch,
      etag: etag,
      previewPages: previewPages,
    );
  }

  final int size;
  final int blockSize;
  final Uint8List blocks;
  final String? etag;

  /// `X-Ebook-Preview-Pages` of a preview copy.
  final int? previewPages;
  int lastOpened;

  int get blockCount => (size + blockSize - 1) ~/ blockSize;

  bool isCached(int block) => (blocks[block >> 3] & (1 << (block & 7))) != 0;

  void markCached(int block) => blocks[block >> 3] |= 1 << (block & 7);

  void markAllCached() {
    for (var b = 0; b < blockCount; b++) {
      markCached(b);
    }
  }

  int blockLength(int block) {
    final start = block * blockSize;
    final end = start + blockSize;
    return (end > size ? size : end) - start;
  }

  int get cachedBytes {
    var total = 0;
    for (var b = 0; b < blockCount; b++) {
      if (isCached(b)) total += blockLength(b);
    }
    return total;
  }

  bool get isComplete {
    for (var b = 0; b < blockCount; b++) {
      if (!isCached(b)) return false;
    }
    return true;
  }

  double get cachedFraction => size == 0 ? 0 : cachedBytes / size;

  Map<String, Object?> toJson() => {
        'size': size,
        'blockSize': blockSize,
        'blocks': base64Encode(blocks),
        'lastOpened': lastOpened,
        'etag': etag,
        'previewPages': previewPages,
      };

  static EbookFileMeta? fromJson(Object? json) {
    if (json is! Map) return null;
    final size = json['size'];
    final blockSize = json['blockSize'];
    final blocks = json['blocks'];
    if (size is! int || blockSize is! int || blocks is! String) return null;
    if (size <= 0 || blockSize <= 0) return null;
    final Uint8List bits;
    try {
      bits = base64Decode(blocks);
    } on FormatException {
      return null;
    }
    final count = (size + blockSize - 1) ~/ blockSize;
    if (bits.length != (count + 7) >> 3) return null;
    return EbookFileMeta(
      size: size,
      blockSize: blockSize,
      blocks: bits,
      lastOpened: json['lastOpened'] is int ? json['lastOpened'] as int : 0,
      etag: json['etag'] is String ? json['etag'] as String : null,
      previewPages:
          json['previewPages'] is int ? json['previewPages'] as int : null,
    );
  }
}

/// One cached book: `<kind>/<key>.pdf` plus `<key>.json` ([EbookFileMeta]).
class EbookFileSlot {
  EbookFileSlot._(this.kind, this.key, Directory dir)
      : pdf = File('${dir.path}/$key.pdf'),
        _metaFile = File('${dir.path}/$key.json');

  final EbookFileKind kind;
  final String key;
  final File pdf;
  final File _metaFile;

  String get id => '${kind.name}/$key';

  /// The saved meta, or null when nothing (usable) is cached.
  Future<EbookFileMeta?> readMeta() async {
    try {
      if (!await _metaFile.exists() || !await pdf.exists()) return null;
      return EbookFileMeta.fromJson(jsonDecode(await _metaFile.readAsString()));
    } catch (e) {
      debugPrint('EbookFileStore: unreadable meta for $id: $e');
      return null;
    }
  }

  /// Saves [meta] (via a temp file, so a crash never leaves half a file).
  Future<void> writeMeta(EbookFileMeta meta) async {
    final tmp = File('${_metaFile.path}.tmp');
    await tmp.writeAsString(jsonEncode(meta.toJson()), flush: true);
    await tmp.rename(_metaFile.path);
  }

  Future<void> delete() async {
    for (final f in [pdf, _metaFile]) {
      try {
        if (await f.exists()) await f.delete();
      } catch (e) {
        debugPrint('EbookFileStore: could not delete ${f.path}: $e');
      }
    }
  }
}

/// The on-device cache of downloaded e-books, at most [maxBytes] in all.
/// When over, the least recently opened books not currently open are
/// removed first.
class EbookFileStore {
  EbookFileStore({
    Future<Directory> Function()? rootDirectory,
    this.maxBytes = EbookConfig.fileCacheMaxBytes,
  }) : _rootDirectory = rootDirectory ?? _defaultRoot;

  final Future<Directory> Function() _rootDirectory;
  final int maxBytes;
  final Map<String, int> _open = {};

  /// Application support, not the temp dir: the OS doesn't clear it behind
  /// the reader's back, and this class keeps it bounded.
  static Future<Directory> _defaultRoot() async =>
      Directory('${(await getApplicationSupportDirectory()).path}/ebook_cache');

  Future<EbookFileSlot> slot(EbookFileKind kind, String key) async {
    final dir = Directory('${(await _rootDirectory()).path}/${kind.name}');
    if (!await dir.exists()) await dir.create(recursive: true);
    return EbookFileSlot._(kind, _safeKey(key), dir);
  }

  /// Marks [slot] as open: [trim] leaves it alone until [release].
  void retain(EbookFileSlot slot) =>
      _open[slot.id] = (_open[slot.id] ?? 0) + 1;

  void release(EbookFileSlot slot) {
    final n = (_open[slot.id] ?? 1) - 1;
    n <= 0 ? _open.remove(slot.id) : _open[slot.id] = n;
  }

  /// Removes least recently opened books until the cache fits [maxBytes].
  Future<void> trim() async {
    try {
      final entries = <({EbookFileSlot slot, int bytes, int lastOpened})>[];
      var total = 0;
      for (final kind in EbookFileKind.values) {
        final dir = Directory('${(await _rootDirectory()).path}/${kind.name}');
        if (!await dir.exists()) continue;
        await for (final f in dir.list()) {
          if (f is! File || !f.path.endsWith('.json')) continue;
          final name = f.uri.pathSegments.last;
          final slot =
              EbookFileSlot._(kind, name.substring(0, name.length - 5), dir);
          final meta = await slot.readMeta();
          if (meta == null) {
            await slot.delete();
            continue;
          }
          final bytes = meta.cachedBytes;
          total += bytes;
          entries.add((slot: slot, bytes: bytes, lastOpened: meta.lastOpened));
        }
      }
      if (total <= maxBytes) return;
      entries.sort((a, b) => a.lastOpened.compareTo(b.lastOpened));
      for (final e in entries) {
        if (total <= maxBytes) break;
        if (_open.containsKey(e.slot.id)) continue;
        await e.slot.delete();
        total -= e.bytes;
      }
    } catch (e) {
      debugPrint('EbookFileStore: trim failed: $e');
    }
  }

  static String _safeKey(String key) =>
      key.replaceAll(RegExp(r'[^A-Za-z0-9_\-]'), '_');
}
