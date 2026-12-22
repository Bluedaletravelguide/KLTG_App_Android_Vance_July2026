import 'package:flutter_test/flutter_test.dart';
import 'package:kltheguide/core/config/ebook_config.dart';
import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/models/ebook_item.dart';
import 'package:kltheguide/data/repositories/ebook_repository.dart';
import 'package:kltheguide/data/services/api_client.dart';
import 'package:kltheguide/data/services/response_cache.dart';
import 'package:kltheguide/features/ebook/ebook_library_view_model.dart';

class _FakeRepository extends EbookRepository {
  _FakeRepository(this.books)
      : super(apiClient: ApiClient(), cache: ResponseCache());

  final Map<String, List<EbookItem>> books;

  @override
  Stream<Result<List<EbookItem>>> watchEbooks(String category) =>
      Stream.value(Result.ok(books[category] ?? const []));
}

EbookItem _book(String title, String category,
        {int? id, int? year, int stock = 0, bool readable = true, int? preview}) =>
    EbookItem(
      title: title,
      pdfUrl: readable ? 'https://x/$title.pdf' : '',
      image: '',
      stockQuantity: stock,
      id: id,
      category: category,
      yearPublished: year,
      previewPages: preview,
    );

void main() {
  const categories = [
    EbookCategory(code: 'kltg', title: 'KL The Guide'),
    EbookCategory(code: 'mktg', title: 'Melaka The Guide'),
  ];

  Future<EbookLibraryViewModel> loaded(Map<String, List<EbookItem>> books) async {
    final vm = EbookLibraryViewModel(
        repository: _FakeRepository(books), categories: categories)
      ..load();
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    return vm;
  }

  test('hero is the newest readable KL book and is not repeated', () async {
    final vm = await loaded({
      'kltg': [
        _book('56', 'kltg', id: 241, year: 2026),
        _book('57', 'kltg', id: 242, year: 2027),
        _book('print only', 'kltg', id: 300, year: 2028, readable: false),
      ],
      'mktg': [_book('Melaka 4', 'mktg', id: 10, year: 2030)],
    });
    expect(vm.latestEdition!.title, '57');
    final kl = vm.readSections.firstWhere((s) => s.category.code == 'kltg');
    expect(kl.books.map((b) => b.title), ['56']);
    expect(vm.readSections.map((s) => s.category.code), ['kltg', 'mktg']);
  });

  test('print list: in stock first, latest badge on newest in stock',
      () async {
    final vm = await loaded({
      'kltg': [
        _book('57', 'kltg', id: 242, year: 2027, stock: 0),
        _book('56', 'kltg', id: 241, year: 2026, stock: 3),
        _book('Celebrating Small Towns of Seberang Perai', 'kltg',
            id: 5, stock: 9),
      ],
      'mktg': [_book('Melaka 4', 'mktg', id: 10, year: 2025, stock: 8)],
    });
    expect(vm.printBooks.map((b) => b.title), ['56', 'Melaka 4', '57']);
    expect(vm.latestPrint!.title, '56');
  });

  test('preview pages: from appEbook, fallback only when missing', () async {
    final withValue = await loaded({
      'kltg': [_book('a', 'kltg', preview: 12), _book('b', 'kltg', preview: 12)],
    });
    expect(withValue.previewPages, 12);

    final without = await loaded({
      'kltg': [_book('a', 'kltg')],
    });
    expect(without.previewPages, EbookConfig.fallbackPreviewPages);
  });
}
