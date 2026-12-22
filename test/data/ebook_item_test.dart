import 'package:flutter_test/flutter_test.dart';
import 'package:kltheguide/data/models/ebook_item.dart';

void main() {
  group('EbookItem.fromJson', () {
    test('reads the new optional fields', () {
      final item = EbookItem.fromJson({
        'title': 'KL THE GUIDE 57',
        'content': 'https://example.com/57.pdf',
        'image': 'https://example.com/57.jpg',
        'stock_quantity': 0,
        'id': 242,
        'preview_pages': 20,
        'page_count': 132,
        'file_size': 26995276,
        'ebook_year_published': 2027,
      }, category: 'kltg');
      expect(item.id, 242);
      expect(item.category, 'kltg');
      expect(item.previewPages, 20);
      expect(item.pageCount, 132);
      expect(item.fileSize, 26995276);
      expect(item.yearPublished, 2027);
      expect(item.inStock, isFalse);
      expect(item.canRead, isTrue);
    });

    test('older servers: missing or null fields stay null', () {
      final item = EbookItem.fromJson({
        'title': 'KL THE GUIDE 40',
        'content': '',
        'image': 'x.jpg',
        'stock_quantity': '3',
        'page_count': null,
      });
      expect(item.id, isNull);
      expect(item.previewPages, isNull);
      expect(item.pageCount, isNull);
      expect(item.fileSize, isNull);
      expect(item.yearPublished, isNull);
      expect(item.stockQuantity, 3);
      expect(item.canRead, isFalse);
    });

    test('falls back to ebook_id and ignores non-positive values', () {
      final item = EbookItem.fromJson({
        'title': 'A',
        'ebook_id': '17',
        'preview_pages': 0,
        'stock_quantity': -4,
      });
      expect(item.id, 17);
      expect(item.previewPages, isNull);
      expect(item.stockQuantity, 0);
    });
  });

  group('EbookItem.newestOf', () {
    EbookItem book(String title, {int? year, int? id}) => EbookItem(
        title: title,
        pdfUrl: 'u',
        image: '',
        stockQuantity: 1,
        yearPublished: year,
        id: id);

    test('highest year first, then highest id', () {
      final newest = EbookItem.newestOf([
        book('55', year: 2026, id: 231),
        book('57', year: 2027, id: 242),
        book('56', year: 2026, id: 241),
      ]);
      expect(newest!.title, '57');

      final sameYear = EbookItem.newestOf([
        book('55', year: 2026, id: 231),
        book('56', year: 2026, id: 241),
      ]);
      expect(sameYear!.title, '56');
    });

    test('items without a year rank below dated ones', () {
      final newest = EbookItem.newestOf([
        book('undated', id: 999),
        book('dated', year: 2020, id: 1),
      ]);
      expect(newest!.title, 'dated');
    });

    test('full tie keeps the server order', () {
      final newest = EbookItem.newestOf([book('first'), book('second')]);
      expect(newest!.title, 'first');
    });

    test('empty is null', () {
      expect(EbookItem.newestOf(const []), isNull);
    });
  });
}
