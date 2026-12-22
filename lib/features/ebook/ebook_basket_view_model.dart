import 'package:flutter/foundation.dart';
import 'package:kltheguide/core/config/ebook_config.dart';
import 'package:kltheguide/data/models/ebook_item.dart';
import 'package:kltheguide/data/services/analytics_service.dart';
import 'package:kltheguide/services/book_basket_service.dart';

/// What happened on "Add to basket".
enum AddToBasketOutcome {
  added,

  /// Already holding every copy in stock.
  stockLimit,
  soldOut,

  /// The server sent no id for this book; it can't be ordered.
  missingId,
}

/// The print basket for the E-Book tab and the basket screen (design 29).
///
/// A view over the existing [BookBasketService] (saved basket, stock
/// clamping): the logic and the saved format are unchanged. Line prices are
/// the item's saved unit price (the Peninsular price, as before); the
/// region price is settled at checkout.
class EbookBasketViewModel extends ChangeNotifier {
  EbookBasketViewModel({
    required AnalyticsService analytics,
    BookBasketService? basket,
  })  : _analytics = analytics,
        _basket = basket ?? BookBasketService.instance {
    _basket.addListener(_onBasketChanged);
    _basket.load();
  }

  final AnalyticsService _analytics;
  final BookBasketService _basket;

  bool get isLoaded => _basket.isLoaded;
  List<BasketItem> get items => _basket.items;

  /// Copies in the basket (the badge; hidden at 0).
  int get itemCount => _basket.itemCount;

  double lineTotal(BasketItem item) => item.unitPrice * item.quantity;

  double get subtotal =>
      items.fold(0, (sum, item) => sum + lineTotal(item));

  int quantityOf(EbookItem book) {
    final id = book.id;
    if (id == null) return 0;
    for (final item in items) {
      if (item.id == '$id') return item.quantity;
    }
    return 0;
  }

  Future<AddToBasketOutcome> add(EbookItem book) async {
    final id = book.id;
    if (id == null) return AddToBasketOutcome.missingId;
    if (!book.inStock) return AddToBasketOutcome.soldOut;
    await _basket.load();
    if (quantityOf(book) >= book.stockQuantity) {
      return AddToBasketOutcome.stockLimit;
    }
    final price = (EbookConfig.category(book.category)?.printPrice ??
            PrintPrice.guide)
        .peninsular;
    await _basket.add(BasketItem(
      id: '$id',
      title: book.title,
      imageUrl: book.image,
      category: book.category,
      stockQuantity: book.stockQuantity,
      unitPrice: price,
    ));
    _analytics.logAddToBasket(
      ebookId: '$id',
      title: book.title,
      category: book.category,
      price: price,
    );
    return AddToBasketOutcome.added;
  }

  Future<void> increment(BasketItem item) =>
      _basket.setQuantity(item.id, item.quantity + 1);

  /// At quantity 1 this removes the line.
  Future<void> decrement(BasketItem item) =>
      _basket.setQuantity(item.id, item.quantity - 1);

  Future<void> remove(BasketItem item) => _basket.remove(item.id);

  /// After a successful checkout (as the old basket page did).
  Future<void> clear() => _basket.clear();

  void _onBasketChanged() => notifyListeners();

  @override
  void dispose() {
    _basket.removeListener(_onBasketChanged);
    super.dispose();
  }
}
