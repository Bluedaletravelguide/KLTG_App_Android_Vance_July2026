import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kltheguide/data/services/ebook_file_loader.dart';
import 'package:kltheguide/data/services/ebook_file_store.dart';

void main() {
  late Directory root;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('ebook_store_test');
  });

  tearDown(() async {
    if (await root.exists()) await root.delete(recursive: true);
  });

  group('EbookFileMeta', () {
    test('tracks blocks, bytes and completion', () {
      final meta = EbookFileMeta.empty(size: 2500, blockSize: 1000);
      expect(meta.blockCount, 3);
      expect(meta.isComplete, isFalse);
      meta.markCached(2);
      expect(meta.cachedBytes, 500); // last block is short
      meta
        ..markCached(0)
        ..markCached(1);
      expect(meta.isComplete, isTrue);
      expect(meta.cachedFraction, 1);
    });

    test('survives a JSON round trip', () {
      final meta = EbookFileMeta.empty(
          size: 9000, blockSize: 1000, etag: '"abc"', previewPages: 20)
        ..markCached(4);
      final copy = EbookFileMeta.fromJson(meta.toJson())!;
      expect(copy.size, 9000);
      expect(copy.etag, '"abc"');
      expect(copy.previewPages, 20);
      expect(copy.isCached(4), isTrue);
      expect(copy.isCached(3), isFalse);
    });

    test('rejects broken JSON', () {
      expect(EbookFileMeta.fromJson({'size': 10}), isNull);
      expect(
          EbookFileMeta.fromJson(
              {'size': 10, 'blockSize': 4, 'blocks': 'AAAA'}),
          isNull); // wrong bitmap length
    });
  });

  group('EbookFileStore.trim', () {
    Future<EbookFileSlot> addBook(EbookFileStore store, EbookFileKind kind,
        String key, int size, int lastOpened) async {
      final slot = await store.slot(kind, key);
      await slot.pdf.writeAsBytes(List.filled(size, 0));
      final meta = EbookFileMeta.empty(size: size, blockSize: 100)
        ..markAllCached()
        ..lastOpened = lastOpened;
      await slot.writeMeta(meta);
      return slot;
    }

    test('removes least recently opened books until under the limit',
        () async {
      final store = EbookFileStore(rootDirectory: () async => root, maxBytes: 250);
      final oldest = await addBook(store, EbookFileKind.preview, 'b1', 100, 1);
      final middle = await addBook(store, EbookFileKind.full, 'b2', 100, 2);
      final newest = await addBook(store, EbookFileKind.full, 'b3', 100, 3);

      await store.trim();

      expect(await oldest.readMeta(), isNull);
      expect(await middle.readMeta(), isNotNull);
      expect(await newest.readMeta(), isNotNull);
    });

    test('never removes an open book', () async {
      final store = EbookFileStore(rootDirectory: () async => root, maxBytes: 150);
      final open = await addBook(store, EbookFileKind.full, 'open', 100, 1);
      final other = await addBook(store, EbookFileKind.full, 'other', 100, 2);
      store.retain(open);

      await store.trim();

      expect(await open.readMeta(), isNotNull);
      expect(await other.readMeta(), isNull);
    });

    test('previews and full files use separate folders', () async {
      final store = EbookFileStore(rootDirectory: () async => root);
      final preview = await store.slot(EbookFileKind.preview, 'b5');
      final full = await store.slot(EbookFileKind.full, 'b5');
      expect(preview.pdf.path, isNot(full.pdf.path));
    });
  });

  group('EbookFileLoader.openRemote errors', () {
    Future<Object?> openWith(http.Response response) async {
      final store = EbookFileStore(rootDirectory: () async => root);
      final loader = EbookFileLoader(
        store: store,
        httpClient: () => MockClient((_) async => response),
      );
      try {
        await loader.openRemote(
          remote: EbookRemote.post(Uri.parse('https://x.test/f.php'),
              {'appEbookFile': '1', 'id': '1'}),
          slotFor: (p) => store.slot(
              p ? EbookFileKind.preview : EbookFileKind.full, 'b1'),
          expectPreview: true,
        );
        return null;
      } catch (e) {
        return e;
      }
    }

    test('an empty answer means the action is unknown: fall back', () async {
      expect(await openWith(http.Response('', 200)),
          isA<EbookFileUnavailable>());
    });

    test('404 means not available: fall back', () async {
      expect(
          await openWith(http.Response('{"ok":false,"error":"E-book not found."}',
              404,
              headers: {'content-type': 'application/json'})),
          isA<EbookFileUnavailable>());
    });

    test('other refusals carry the server message', () async {
      final e = await openWith(http.Response(
          '{"ok":false,"error":"Too many requests."}', 429,
          headers: {'content-type': 'application/json'}));
      expect(e, isA<EbookFileException>());
      expect((e as EbookFileException).message, 'Too many requests.');
    });
  });
}
