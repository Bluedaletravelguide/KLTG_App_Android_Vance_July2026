import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kltheguide/data/services/ebook_file_loader.dart';
import 'package:kltheguide/data/services/ebook_file_store.dart';
import 'package:pdfrx/pdfrx.dart';

class _FakeDoc extends Fake implements PdfDocument {
  _FakeDoc(this.onDispose);
  final void Function()? onDispose;

  @override
  Future<void> dispose() async => onDispose?.call();
}

/// Reads like pdfium does on open: the tail (xref) first, then the start.
class _FakeOpener extends PdfOpener {
  final List<Uint8List> reads = [];
  String? openedFile;

  @override
  Future<PdfDocument> openFile(String path) async {
    openedFile = path;
    return _FakeDoc(null);
  }

  @override
  Future<PdfDocument> openCustom({
    required FutureOr<int> Function(Uint8List, int, int) read,
    required int fileSize,
    required String sourceName,
    void Function()? onDispose,
  }) async {
    for (final (pos, len) in [(fileSize - 700, 700), (0, 300)]) {
      final buffer = Uint8List(len);
      final n = await read(buffer, pos, len);
      reads.add(Uint8List.sublistView(buffer, 0, n));
    }
    return _FakeDoc(onDispose);
  }
}

void main() {
  late Directory root;
  late EbookFileStore store;
  final data = Uint8List.fromList(List.generate(10500, (i) => i % 251));

  setUp(() async {
    root = await Directory.systemTemp.createTemp('ebook_loader_test');
    store = EbookFileStore(rootDirectory: () async => root);
  });

  tearDown(() async {
    if (await root.exists()) await root.delete(recursive: true);
  });

  /// Serves [data] with Range support, like `appEbookFile`.
  MockClient rangeServer({List<String>? log}) => MockClient((request) async {
        final range = request.headers['Range'];
        log?.add(range ?? 'full');
        final m = RegExp(r'bytes=(\d+)-(\d*)').firstMatch(range ?? '');
        if (m == null) {
          return http.Response.bytes(data, 200,
              headers: {'content-type': 'application/pdf'});
        }
        final from = int.parse(m.group(1)!);
        final to = m.group(2)!.isEmpty
            ? data.length - 1
            : int.parse(m.group(2)!).clamp(0, data.length - 1);
        return http.Response.bytes(data.sublist(from, to + 1), 206, headers: {
          'content-type': 'application/pdf',
          'content-range': 'bytes $from-$to/${data.length}',
          'x-ebook-access': 'preview',
          'x-ebook-preview-pages': '20',
          'etag': '"v1"',
        });
      });

  EbookRemote remote() => EbookRemote.post(
      Uri.parse('https://x.test/f.php'), {'appEbookFile': '1', 'id': '9'});

  Future<void> waitSaved(OpenedEbookFile file) async {
    final deadline = DateTime.now().add(const Duration(seconds: 5));
    while (file.savedFraction.value < 1) {
      if (DateTime.now().isAfter(deadline)) fail('not fully saved');
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    // Let the last meta write finish.
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }

  test('range server: opens from a few blocks, then saves the whole file',
      () async {
    final opener = _FakeOpener();
    final log = <String>[];
    final loader = EbookFileLoader(
      store: store,
      httpClient: () => rangeServer(log: log),
      blockSize: 1000,
      fillChunkBlocks: 3,
      opener: opener,
    );

    final file = await loader.openRemote(
      remote: remote(),
      expectPreview: false,
      slotFor: (isPreview) => store.slot(
          isPreview ? EbookFileKind.preview : EbookFileKind.full, 'b9'),
    );

    // The server said "preview", so it went to the preview folder.
    expect(file.isPreviewCopy, isTrue);
    expect(file.previewPages, 20);
    // pdfium's reads got the right bytes.
    expect(opener.reads[0], data.sublist(data.length - 700));
    expect(opener.reads[1], data.sublist(0, 300));
    // Opening needed only the first block and the tail, not the whole file.
    expect(log.first, 'bytes=0-999');
    expect(log[1], 'bytes=9000-9999');

    await waitSaved(file);
    expect(await file.slot.pdf.readAsBytes(), data);
    final meta = await file.slot.readMeta();
    expect(meta!.isComplete, isTrue);
    await file.close();

    // Reopening is offline: a complete copy opens from the file.
    final offline = EbookFileLoader(
      store: store,
      httpClient: () => MockClient((_) => throw const SocketException('off')),
      opener: opener,
    );
    final again = await offline.openCached(
        await store.slot(EbookFileKind.preview, 'b9'),
        remote: remote());
    expect(again, isNotNull);
    expect(again!.fromCache, isTrue);
    expect(opener.openedFile, endsWith('b9.pdf'));
    await again.close();
  });

  test('server without range support: downloads it all with progress',
      () async {
    final opener = _FakeOpener();
    final progress = <double?>[];
    final loader = EbookFileLoader(
      store: store,
      httpClient: () => MockClient((_) async => http.Response.bytes(data, 200,
          headers: {'content-type': 'application/pdf'})),
      blockSize: 1000,
      opener: opener,
    );
    final file = await loader.openRemote(
      remote: EbookRemote.get(Uri.parse('https://x.test/book.pdf')),
      expectPreview: false,
      slotFor: (_) => store.slot(EbookFileKind.full, 'u1'),
      onProgress: progress.add,
    );
    expect(file.isPreviewCopy, isFalse);
    expect(progress.last, 1.0);
    expect(await file.slot.pdf.readAsBytes(), data);
    expect((await file.slot.readMeta())!.isComplete, isTrue);
    await file.close();
  });

  test('partial copy resumes and fetches only the missing blocks', () async {
    final opener = _FakeOpener();
    final slot = await store.slot(EbookFileKind.full, 'b7');
    // Blocks 0 and 10 (the tail) already on disk.
    final raf = await slot.pdf.open(mode: FileMode.write);
    await raf.setPosition(0);
    await raf.writeFrom(data.sublist(0, 1000));
    await raf.setPosition(10000);
    await raf.writeFrom(data.sublist(10000));
    await raf.close();
    await slot.writeMeta(EbookFileMeta.empty(
        size: data.length, blockSize: 1000, etag: '"v1"')
      ..markCached(0)
      ..markCached(10));

    final log = <String>[];
    final loader = EbookFileLoader(
      store: store,
      httpClient: () => rangeServer(log: log),
      blockSize: 1000,
      fillChunkBlocks: 3,
      opener: opener,
    );
    final file = await loader.openCached(slot, remote: remote());
    expect(file, isNotNull);
    expect(file!.fromCache, isFalse);
    // Block 9 (part of the 700-byte tail read) was the only one fetched to open.
    expect(log.first, 'bytes=9000-9999');
    await waitSaved(file);
    expect(log, isNot(contains('bytes=0-999')));
    expect(await slot.pdf.readAsBytes(), data);
    await file.close();
  });
}
