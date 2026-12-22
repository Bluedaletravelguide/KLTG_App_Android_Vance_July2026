import 'dart:async';

import 'package:flutter/material.dart';
import 'package:kltheguide/core/config/brand_config.dart';
import 'package:kltheguide/core/config/ebook_config.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/data/models/ebook_item.dart';
import 'package:kltheguide/features/ebook/ebook_basket_view_model.dart';
import 'package:kltheguide/features/ebook/ebook_library_view_model.dart';
import 'package:kltheguide/features/ebook/widgets/ebook_common.dart';
import 'package:kltheguide/features/ebook/widgets/ebook_states.dart';
import 'package:provider/provider.dart';

/// "Buy print" (design 15b): delivery note, then a 2-column grid of print
/// books with real prices and stock.
class BuyPrintView extends StatelessWidget {
  const BuyPrintView({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<EbookLibraryViewModel>();
    if (vm.isInitialLoading) return const EbookLoadingView();
    if (vm.hasError) return EbookErrorView(onRetry: vm.load);

    final books = vm.printBooks;
    final latest = vm.latestPrint;
    return RefreshIndicator(
      onRefresh: vm.refresh,
      child: LayoutBuilder(builder: (context, constraints) {
        final width = constraints.maxWidth - AppSpacing.page * 2;
        final columns = width >= 840 ? 4 : (width >= 560 ? 3 : 2);
        const gap = 14.0;
        final tileWidth = (width - gap * (columns - 1)) / columns;
        final scale = MediaQuery.textScalerOf(context);
        // Cover + padding + 2-line title + price + gap + button.
        final extent = tileWidth * 4 / 3 +
            AppSpacing.md * 2 +
            scale.scale(22) * 2 +
            AppSpacing.xs +
            scale.scale(20) +
            AppSpacing.sm +
            AppSpacing.minTouch +
            4;

        return CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            const SliverPadding(
              padding: EdgeInsets.fromLTRB(
                  AppSpacing.page, AppSpacing.lg, AppSpacing.page, AppSpacing.lg),
              sliver: SliverToBoxAdapter(
                child: EbookNoteStrip(
                  icon: Icons.local_shipping_outlined,
                  text: 'Delivered in Malaysia. Price depends on your '
                      'delivery region.',
                ),
              ),
            ),
            if (books.isEmpty && !vm.isLoading)
              const SliverToBoxAdapter(
                child: EbookEmptyView(
                  message: 'No print books available right now.',
                ),
              ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page, 0, AppSpacing.page, AppSpacing.section),
              sliver: SliverGrid.builder(
                itemCount: books.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: gap,
                  mainAxisSpacing: gap,
                  mainAxisExtent: extent,
                ),
                itemBuilder: (context, i) => _PrintCard(
                  key: ValueKey('${books[i].category}/${books[i].id ?? books[i].title}'),
                  book: books[i],
                  isLatest: identical(books[i], latest),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _PrintCard extends StatefulWidget {
  const _PrintCard({super.key, required this.book, required this.isLatest});

  final EbookItem book;
  final bool isLatest;

  @override
  State<_PrintCard> createState() => _PrintCardState();
}

class _PrintCardState extends State<_PrintCard> {
  /// "Added" confirmation on the button (design: 1.2 s).
  bool _justAdded = false;
  bool _adding = false;
  Timer? _resetTimer;

  @override
  void dispose() {
    _resetTimer?.cancel();
    super.dispose();
  }

  Future<void> _add() async {
    if (_adding) return;
    setState(() => _adding = true);
    final outcome = await context.read<EbookBasketViewModel>().add(widget.book);
    if (!mounted) return;
    setState(() => _adding = false);
    switch (outcome) {
      case AddToBasketOutcome.added:
        setState(() => _justAdded = true);
        _resetTimer?.cancel();
        _resetTimer = Timer(const Duration(milliseconds: 1200), () {
          if (mounted) setState(() => _justAdded = false);
        });
      case AddToBasketOutcome.stockLimit:
        _snack('All ${widget.book.stockQuantity} copies in stock are already '
            'in your basket.');
      case AddToBasketOutcome.soldOut:
        _snack('${widget.book.title} is sold out.');
      case AddToBasketOutcome.missingId:
        _snack('This book can\'t be ordered in the app yet.');
    }
  }

  void _snack(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final extra = context.tokenExtraColors;
    final text = AppTextStyles.textTheme;
    final book = widget.book;
    final soldOut = !book.inStock;
    final lowStock = !soldOut && book.stockQuantity <= EbookConfig.lowStockThreshold;
    final price =
        (EbookConfig.category(book.category)?.printPrice ?? PrintPrice.guide).from;

    final badges = <EbookBadge>[
      if (soldOut)
        EbookBadge(
          label: 'Sold out',
          background: c.surfaceContainerHighest,
          foreground: c.onSurfaceVariant,
        ),
      if (!soldOut && widget.isLatest)
        const EbookBadge(
          label: 'Latest',
          background: BrandConfig.orange,
          foreground: BrandConfig.onOrange,
        ),
      if (lowStock)
        EbookBadge(
          label: 'Only ${book.stockQuantity} left',
          background: c.secondaryContainer,
          foreground: c.onSecondaryContainer,
        ),
    ];

    final muted = soldOut ? c.onSurfaceVariant : null;
    return Container(
      decoration: BoxDecoration(
        color: ebookCardColor(context),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.card,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            children: [
              EbookCover(
                url: book.image,
                greyedOut: soldOut,
                semanticLabel: '${book.title} print edition',
              ),
              if (badges.isNotEmpty)
                Positioned(
                  top: 10,
                  left: 10,
                  right: 10,
                  child: Wrap(spacing: 6, runSpacing: 6, children: badges),
                ),
            ],
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    book.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleMedium?.copyWith(color: muted ?? c.onSurface),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'from ${formatRm(price)}',
                    style: AppTextStyles.monoMedium.copyWith(
                      color: muted ?? c.secondary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed: soldOut || _adding ? null : _add,
                    style: navyPillStyle().copyWith(
                      backgroundColor: WidgetStateProperty.resolveWith(
                        (states) => states.contains(WidgetState.disabled)
                            ? c.surfaceContainerHigh
                            : _justAdded
                                ? extra.success
                                : BrandConfig.navy,
                      ),
                      foregroundColor: WidgetStateProperty.resolveWith(
                        (states) => states.contains(WidgetState.disabled)
                            ? c.onSurfaceVariant
                            : _justAdded
                                ? extra.onSuccess
                                : BrandConfig.onNavy,
                      ),
                      textStyle: WidgetStatePropertyAll(text.labelMedium),
                      padding: const WidgetStatePropertyAll(
                          EdgeInsets.symmetric(horizontal: 12)),
                    ),
                    child: Text(
                      soldOut
                          ? 'Sold out'
                          : _justAdded
                              ? 'Added'
                              : 'Add to basket',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
