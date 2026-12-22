import 'package:flutter/material.dart';
import 'package:kltheguide/core/config/brand_config.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/features/ebook/ebook_basket_view_model.dart';
import 'package:kltheguide/features/ebook/ebook_library_view_model.dart';
import 'package:kltheguide/features/ebook/ebook_navigation.dart';
import 'package:kltheguide/features/ebook/widgets/buy_print_view.dart';
import 'package:kltheguide/features/ebook/widgets/ebook_common.dart';
import 'package:kltheguide/features/ebook/widgets/read_free_view.dart';
import 'package:provider/provider.dart';

/// The E-Book tab (designs 15 "Read free" and 15b "Buy print"): app bar
/// with the basket, the segmented control, then the library or the print
/// shop.
class EbookPage extends StatelessWidget {
  const EbookPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) =>
              EbookLibraryViewModel(repository: context.read())..load(),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              EbookBasketViewModel(analytics: context.read()),
        ),
      ],
      child: const _EbookView(),
    );
  }
}

class _EbookView extends StatelessWidget {
  const _EbookView();

  @override
  Widget build(BuildContext context) {
    final mode = context.select<EbookLibraryViewModel, EbookMode>((vm) => vm.mode);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Header(),
        Expanded(
          child: IndexedStack(
            index: mode.index,
            children: const [ReadFreeView(), BuyPrintView()],
          ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final count =
        context.select<EbookBasketViewModel, int>((vm) => vm.itemCount);
    final mode = context.select<EbookLibraryViewModel, EbookMode>((vm) => vm.mode);
    return Container(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.page, AppSpacing.lg, AppSpacing.page, AppSpacing.md),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(
          bottom: BorderSide(color: c.outlineVariant.withValues(alpha: 0.4)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    'E-Books',
                    style: AppTextStyles.textTheme.headlineLarge
                        ?.copyWith(color: c.onSurface),
                  ),
                ),
              ),
              BasketButton(
                count: count,
                onPressed: () => openEbookBasket(context),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          _SegmentedControl(
            mode: mode,
            onChanged: context.read<EbookLibraryViewModel>().setMode,
          ),
        ],
      ),
    );
  }
}

/// "Read free" | "Buy print".
class _SegmentedControl extends StatelessWidget {
  const _SegmentedControl({required this.mode, required this.onChanged});

  final EbookMode mode;
  final ValueChanged<EbookMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    Widget segment(EbookMode value, String label) {
      final selected = value == mode;
      return Expanded(
        child: Semantics(
          selected: selected,
          button: true,
          child: AnimatedContainer(
            duration: AppMotion.stateChange,
            curve: AppMotion.stateChangeCurve,
            decoration: BoxDecoration(
              color: selected ? BrandConfig.navy : Colors.transparent,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                customBorder: const StadiumBorder(),
                onTap: () => onChanged(value),
                child: ConstrainedBox(
                  constraints:
                      const BoxConstraints(minHeight: AppSpacing.minTouch),
                  child: Center(
                    child: Text(
                      label,
                      style: AppTextStyles.textTheme.labelLarge?.copyWith(
                        color: selected ? BrandConfig.onNavy : c.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: c.brightness == Brightness.dark
            ? c.surfaceContainer
            : c.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Row(
        children: [
          segment(EbookMode.readFree, 'Read free'),
          segment(EbookMode.buyPrint, 'Buy print'),
        ],
      ),
    );
  }
}
