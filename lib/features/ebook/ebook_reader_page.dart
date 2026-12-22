import 'package:flutter/material.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/data/models/ebook_item.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';
import 'package:kltheguide/features/ebook/ebook_reader_view_model.dart';
import 'package:kltheguide/features/ebook/widgets/ebook_common.dart';
import 'package:kltheguide/features/ebook/widgets/keep_reading_sheet.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:provider/provider.dart';

/// The full-screen PDF reader (design 22).
class EbookReaderPage extends StatelessWidget {
  const EbookReaderPage({super.key, required this.book});

  final EbookItem book;

  static const routeName = '/ebook-reader';

  static Route<void> route(EbookItem book) => MaterialPageRoute(
        settings: const RouteSettings(name: routeName),
        builder: (_) => EbookReaderPage(book: book),
      );

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) {
        final auth = context.read<AuthViewModel>();
        return EbookReaderViewModel(
          book: book,
          files: context.read(),
          analytics: context.read(),
          isSignedIn: () => auth.isAuthenticated,
          authChanges: auth,
        )..open();
      },
      child: const _ReaderView(),
    );
  }
}

class _ReaderView extends StatefulWidget {
  const _ReaderView();

  @override
  State<_ReaderView> createState() => _ReaderViewState();
}

class _ReaderViewState extends State<_ReaderView> {
  PageController? _controller;
  int _controllerGeneration = -1;
  bool _sheetOpen = false;

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  /// A new controller whenever the document is swapped (preview -> full),
  /// starting at the page the reader was on.
  PageController _controllerFor(EbookReaderViewModel vm) {
    if (_controller == null || _controllerGeneration != vm.generation) {
      final old = _controller;
      WidgetsBinding.instance.addPostFrameCallback((_) => old?.dispose());
      _controller = PageController(initialPage: vm.currentPage - 1);
      _controllerGeneration = vm.generation;
    }
    return _controller!;
  }

  Future<void> _showKeepReading() async {
    if (_sheetOpen) return;
    _sheetOpen = true;
    final vm = context.read<EbookReaderViewModel>();
    await showKeepReadingSheet(context, onSignInStarted: vm.signInStarted);
    _sheetOpen = false;
  }

  void _onPageChanged(int index) {
    final vm = context.read<EbookReaderViewModel>();
    if (vm.onPageChanged(index + 1)) _showKeepReading();
  }

  void _go(int delta) {
    final vm = context.read<EbookReaderViewModel>();
    final target = vm.currentPage - 1 + delta;
    if (target >= vm.readablePages) {
      if (vm.onNextAtEnd()) _showKeepReading();
      return;
    }
    if (target < 0) return;
    _controller?.animateToPage(target,
        duration: AppMotion.surfaceEnter, curve: AppMotion.surfaceEnterCurve);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<EbookReaderViewModel>();
    final c = context.tokenColors;

    final error = vm.takeUpgradeError();
    if (error != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Signed in, but the full book could not load: $error'),
        ));
      });
    }

    return Scaffold(
      backgroundColor: c.surface,
      body: SafeArea(
        child: Column(
          children: [
            _TopBar(
              title: vm.book.title,
              indicator: vm.status == ReaderStatus.ready ? vm.pageIndicator : null,
              onIndicatorTap: vm.isPreview ? _showKeepReading : null,
            ),
            if (vm.status == ReaderStatus.ready) _SavingLine(vm: vm),
            Expanded(
              child: switch (vm.status) {
                ReaderStatus.loading => _LoadingView(
                    cover: vm.book.image, progress: vm.progress),
                ReaderStatus.error => _ErrorView(
                    message: vm.errorMessage ?? 'Could not open this book.',
                    onRetry: vm.retry),
                ReaderStatus.ready => Stack(
                    children: [
                      PageView.builder(
                        key: ValueKey(vm.generation),
                        controller: _controllerFor(vm),
                        itemCount: vm.readablePages,
                        onPageChanged: _onPageChanged,
                        itemBuilder: (context, i) => _PdfPage(
                          document: vm.document!,
                          pageNumber: i + 1,
                        ),
                      ),
                      if (vm.isUpgrading)
                        Positioned(
                          left: AppSpacing.page,
                          right: AppSpacing.page,
                          bottom: AppSpacing.page,
                          child: _UpgradeBanner(progress: vm.upgradeProgress),
                        ),
                    ],
                  ),
              },
            ),
            if (vm.status == ReaderStatus.ready)
              _BottomControls(
                canGoBack: vm.currentPage > 1,
                onPrevious: () => _go(-1),
                onNext: () => _go(1),
              ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.title,
    required this.indicator,
    required this.onIndicatorTap,
  });

  final String title;
  final String? indicator;
  final VoidCallback? onIndicatorTap;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: ebookCardColor(context),
        border: Border(
          bottom: BorderSide(color: c.outlineVariant.withValues(alpha: 0.4)),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back to E-Books',
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back, size: 20),
            color: c.onSurface,
            constraints: const BoxConstraints.tightFor(
                width: AppSpacing.minTouch, height: AppSpacing.minTouch),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.textTheme.titleMedium
                      ?.copyWith(color: c.onSurface)),
            ),
          ),
          if (indicator != null)
            Semantics(
              label: 'Page $indicator',
              button: onIndicatorTap != null,
              excludeSemantics: true,
              child: InkWell(
                customBorder: const StadiumBorder(),
                onTap: onIndicatorTap,
                child: ConstrainedBox(
                  constraints:
                      const BoxConstraints(minHeight: AppSpacing.minTouch),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Center(
                      child: Text(
                        indicator!,
                        style: AppTextStyles.monoMedium.copyWith(
                          color: c.onSurfaceVariant,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A thin line under the top bar while the rest of the book is still being
/// saved for offline reading; gone once it's all on the device.
class _SavingLine extends StatelessWidget {
  const _SavingLine({required this.vm});

  final EbookReaderViewModel vm;

  @override
  Widget build(BuildContext context) {
    final saved = vm.savedFraction;
    if (saved == null) return const SizedBox.shrink();
    return ValueListenableBuilder<double>(
      valueListenable: saved,
      builder: (context, value, _) {
        if (value >= 1) return const SizedBox.shrink();
        return Semantics(
          label: 'Saving for offline reading, ${(value * 100).round()}%',
          child: LinearProgressIndicator(
            value: value,
            minHeight: 2,
            color: context.tokenColors.secondary,
            backgroundColor: Colors.transparent,
          ),
        );
      },
    );
  }
}

class _PdfPage extends StatelessWidget {
  const _PdfPage({required this.document, required this.pageNumber});

  final PdfDocument document;
  final int pageNumber;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    return Semantics(
      label: 'Page $pageNumber',
      child: InteractiveViewer(
        maxScale: 4,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: PdfPageView(
            document: document,
            pageNumber: pageNumber,
            backgroundColor: c.surfaceContainerHigh,
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: AppShadows.card,
            ),
            // Render sharper than the screen so pinch-zoom stays readable.
            pageSizeCallback: (size, page) {
              final scale = (size.width / page.width < size.height / page.height
                      ? size.width / page.width
                      : size.height / page.height) *
                  1.5;
              final capped = scale > 300 / 72 ? 300 / 72 : scale;
              return Size(page.width * capped, page.height * capped);
            },
          ),
        ),
      ),
    );
  }
}

class _BottomControls extends StatelessWidget {
  const _BottomControls({
    required this.canGoBack,
    required this.onPrevious,
    required this.onNext,
  });

  final bool canGoBack;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page, vertical: 10),
      decoration: BoxDecoration(
        color: ebookCardColor(context),
        border: Border(
          top: BorderSide(color: c.outlineVariant.withValues(alpha: 0.4)),
        ),
      ),
      child: Row(
        children: [
          OutlinedButton.icon(
            onPressed: canGoBack ? onPrevious : null,
            style: OutlinedButton.styleFrom(
              foregroundColor: c.onSurface,
              side: BorderSide(color: c.outlineVariant),
              minimumSize: const Size(0, AppSpacing.minTouch),
              shape: const StadiumBorder(),
              textStyle: AppTextStyles.textTheme.labelMedium,
            ),
            icon: const Icon(Icons.chevron_left, size: 20),
            label: const Text('Previous'),
          ),
          const Spacer(),
          FilledButton(
            onPressed: onNext,
            style: navyPillStyle().copyWith(
              textStyle: WidgetStatePropertyAll(
                  AppTextStyles.textTheme.labelMedium),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Next page'),
                SizedBox(width: 4),
                Icon(Icons.chevron_right, size: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// While loading: the cover and "Loading X%".
class _LoadingView extends StatelessWidget {
  const _LoadingView({required this.cover, required this.progress});

  final String cover;
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final percent = progress == null ? null : (progress! * 100).clamp(0, 100).round();
    final label = percent == null ? 'Loading…' : 'Loading $percent%';
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.section),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 160,
              child: EbookCover(
                url: cover,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
            ),
            const SizedBox(height: AppSpacing.section),
            SizedBox(
              width: 160,
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 4,
                borderRadius: BorderRadius.circular(AppRadius.full),
                color: c.secondary,
                backgroundColor: c.surfaceContainerHigh,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Semantics(
              liveRegion: true,
              child: Text(label,
                  style: AppTextStyles.monoMedium
                      .copyWith(color: c.onSurfaceVariant)),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.section),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 48, color: c.onSurfaceVariant),
            const SizedBox(height: AppSpacing.md),
            Text(message,
                textAlign: TextAlign.center,
                style: AppTextStyles.textTheme.bodyMedium
                    ?.copyWith(color: c.onSurfaceVariant)),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              onPressed: onRetry,
              style: navyPillStyle(),
              child: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}

class _UpgradeBanner extends StatelessWidget {
  const _UpgradeBanner({required this.progress});

  final double? progress;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final percent = progress == null ? '' : ' ${(progress! * 100).round()}%';
    return Material(
      color: c.inverseSurface,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                  strokeWidth: 2, value: progress, color: c.onInverseSurface),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Text('Unlocking the full book…$percent',
                    style: AppTextStyles.textTheme.bodyMedium
                        ?.copyWith(color: c.onInverseSurface)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
