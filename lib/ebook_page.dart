// ignore_for_file: camel_case_types

import 'package:flutter/material.dart';
import 'package:kltheguide/widgets/app_banner_ad.dart';
import 'package:kltheguide/services/interstitial_ad_manager.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:kltheguide/core/cache/app_image_cache.dart';
import 'package:kltheguide/core/cache/app_pdf_cache.dart';
import 'package:kltheguide/home_page_v2.dart';
import 'package:kltheguide/widgets/app_bar_more.dart';
import 'package:kltheguide/models/content_item.dart';
import 'package:kltheguide/services/api_service.dart';
import 'package:kltheguide/widgets/api_future_view.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:kltheguide/widgets/responsive_grid.dart';
import 'widgets/content_safe_area.dart';

class CardListWidget extends StatelessWidget {
  final List<ContentItem> data;
  final HomePalette palette;

  const CardListWidget({super.key, required this.data, required this.palette});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: data.length,
      itemBuilder: (context, index) {
        final item = data[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: GestureDetector(
            onTap: () {
              if (item.description != '') {
                pushWithAd(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PdfViewerPage(
                      pdfUrl: item.description,
                      pdfTitle: item.title,
                    ),
                  ),
                );
              } else {
                final snackBar = SnackBar(
                  content: Row(
                    children: [
                      const Icon(Icons.picture_as_pdf_outlined,
                          color: Colors.white),
                      const SizedBox(width: 12),
                      const Text('PDF not available'),
                    ],
                  ),
                  backgroundColor: Colors.red[700],
                  behavior: SnackBarBehavior.floating,
                  duration: const Duration(seconds: 3),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  margin: const EdgeInsets.all(16),
                  action: SnackBarAction(
                    label: 'Close',
                    textColor: Colors.white,
                    onPressed: () {
                      ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    },
                  ),
                );

                ScaffoldMessenger.of(context).showSnackBar(snackBar);
              }
            },
            child: Container(
              decoration: BoxDecoration(
                color: palette.card,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(20),
                          topRight: Radius.circular(20),
                        ),
                        child: CachedNetworkImage(
                          cacheManager: AppImageCache.instance,
                          imageUrl: item.imageUrl,
                          fit: BoxFit.cover,
                          height: 220,
                          width: double.infinity,
                          memCacheHeight: 660,
                          placeholder: (context, url) => Container(
                            height: 220,
                            color: palette.card,
                            child: Center(
                              child: CircularProgressIndicator(
                                  color: palette.accent),
                            ),
                          ),
                          errorWidget: (context, url, error) => Container(
                            height: 220,
                            color: palette.card,
                            child: const Icon(
                              Icons.broken_image_outlined,
                              size: 48,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      ),
                      if (item.description != '')
                        Positioned(
                          top: 12,
                          right: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: palette.accent,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.2),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.picture_as_pdf,
                                  color: Colors.white,
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                const Text(
                                  'PDF',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: palette.textPrimary,
                              height: 1.3,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: palette.accent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                            color: palette.accent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class Ebook extends StatelessWidget {
  final List<Map<String, dynamic>> dataList = [
    {
      "name": "KL The Guide",
      "image": "https://www.kltheguide.com.my/assets/img/ebook/kltg/KLTG44.jpg"
    },
    {
      "name": "Klang Valley 4 Locals",
      "image": "https://www.kltheguide.com.my/assets/img/ebook/kv4l/35.jpg"
    },
    {
      "name": "Melaka The Guide",
      "image": "https://www.kltheguide.com.my/assets/img/ebook/mktg/4.jpg"
    },
    {
      "name": "Taiping The Guide",
      "image": "https://www.kltheguide.com.my/assets/img/ebook/tptg/1.jpg"
    },
    {
      "name": "Uzbekistan The Guide",
      "image": "https://www.kltheguide.com.my/assets/img/ebook/uztg/3.jpg"
    },
    {
      "name": "Keningau The Guide",
      "image": "https://www.kltheguide.com.my/assets/img/ebook/kntg/1.jpg"
    },
    {
      "name": "Tawau The Guide",
      "image": "https://www.kltheguide.com.my/assets/img/ebook/twtg/1.jpg"
    },
    {
      "name": "Tambunan The Guide",
      "image": "https://www.kltheguide.com.my/assets/img/ebook/tbtg/1.jpg"
    },
    {
      "name": "Hulu Selangor The Guide",
      "image": "https://www.kltheguide.com.my/assets/img/ebook/hstg/1.jpg"
    },
    {
      "name": "Perak The Guide",
      "image": "https://www.kltheguide.com.my/assets/img/ebook/prtg/1.jpg"
    },
    {
      "name": "Seremban The Guide",
      "image": "https://www.kltheguide.com.my/assets/img/ebook/sbtg/1.jpg"
    },
    {
      "name": "Kuala Selangor The Guide",
      "image": "https://www.kltheguide.com.my/assets/img/ebook/kstg/1.jpg"
    },
    {
      "name": "Kuala Langat The Guide",
      "image": "https://www.kltheguide.com.my/assets/img/ebook/klgt/1.jpg"
    },
    {
      "name": "Kazakhstan The Guide",
      "image": "https://www.kltheguide.com.my/assets/img/ebook/kztg/1.jpg"
    },
    {
      "name": "Other Books",
      "image":
          "https://www.kltheguide.com.my/assets/img/ebook/OtherBooks/MOADA%2023122025-New-Cover.jpg"
    },
  ];

  Ebook({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = HomePalette.of(context);

    return Scaffold(
      backgroundColor: palette.background,
      body: TopBannerAdLayout(
        child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'E-Book',
                  style: TextStyle(
                    fontFamily: 'Raleway',
                    fontWeight: FontWeight.w900,
                    fontSize: 28,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Digital travel guides for KL and beyond',
                  style: TextStyle(
                    fontFamily: 'Raleway',
                    fontSize: 14,
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            // 2 / 3 / 4 columns by available width; re-lays out live on
            // fold/unfold and rotation.
            child: ResponsiveGrid(
              padding: const EdgeInsets.all(16),
              spacing: 16,
              childAspectRatio: 0.65,
              itemCount: dataList.length,
              itemBuilder: (context, index, tileWidth) {
                final item = dataList[index];
                return CardItem(
                  name: item["name"],
                  image: item["image"],
                  index: index,
                  palette: palette,
                  titleFontSize: ResponsiveGrid.scaledFontSize(tileWidth, 16),
                );
              },
            ),
          ),
        ],
      ),
      ),
    );
  }
}

class CardItem extends StatelessWidget {
  final String name;
  final String image;
  final int index;
  final HomePalette palette;
  final double titleFontSize;

  const CardItem({
    super.key,
    required this.name,
    required this.image,
    required this.index,
    required this.palette,
    this.titleFontSize = 16,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        pushNamedWithAd(context, '/ebook-$index', arguments: {
          'index': {index}
        });
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              CachedNetworkImage(
                cacheManager: AppImageCache.instance,
                imageUrl: image,
                fit: BoxFit.cover,
                memCacheWidth: 540,
                memCacheHeight: 830,
                placeholder: (context, url) => Container(
                  color: palette.card,
                  child: Center(
                    child: CircularProgressIndicator(color: palette.accent),
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  color: palette.card,
                  child: const Icon(
                    Icons.book_outlined,
                    size: 48,
                    color: Colors.grey,
                  ),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.7),
                    ],
                    stops: const [0.5, 1.0],
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        name,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: titleFontSize,
                          fontWeight: FontWeight.bold,
                          height: 1.2,
                          shadows: const [
                            Shadow(
                              color: Colors.black45,
                              offset: Offset(0, 1),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.5),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.auto_stories,
                              color: Colors.white,
                              size: 14,
                            ),
                            const SizedBox(width: 6),
                            // Shrinks with an ellipsis on narrow tiles or
                            // large system text instead of overflowing.
                            const Flexible(
                              child: Text(
                                'Read Now',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class Ebook_view extends StatefulWidget {
  final String category;
  final String name;
  const Ebook_view({super.key, required this.category, required this.name});

  @override
  State<Ebook_view> createState() => _Ebook_viewState();
}

class _Ebook_viewState extends State<Ebook_view> {
  @override
  Widget build(BuildContext context) {
    final palette = HomePalette.of(context);

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.background,
        elevation: 0,
        iconTheme: IconThemeData(color: palette.accent),
        title: Text(
          widget.name,
          style: TextStyle(
            fontFamily: 'Raleway',
            fontWeight: FontWeight.w800,
            fontSize: 20,
            color: palette.textPrimary,
          ),
        ),
        actions: [AppBarMore(iconColor: palette.accent)],
      ),
      body: ContentSafeArea(child: TopBannerAdLayout(
        child: ApiFutureView<List<Map<String, dynamic>>>(
        load: () => fetchList('appEbook', category: widget.category),
        isEmpty: (data) => data.isEmpty,
        builder: (context, data) {
          final items = data
              .map((e) => ContentItem(
                    title: field(e, 'title'),
                    description: field(e, 'content'),
                    imageUrl: field(e, 'image'),
                  ))
              .toList();
          return CardListWidget(data: items, palette: palette);
        },
      ),
      )),
    );
  }
}

class PdfViewerPage extends StatefulWidget {
  final String pdfUrl;
  final String pdfTitle;
  const PdfViewerPage({
    super.key,
    required this.pdfUrl,
    required this.pdfTitle,
  });

  @override
  State<PdfViewerPage> createState() => _PdfViewerPageState();
}

class _PdfViewerPageState extends State<PdfViewerPage> {
  late final Stream<FileResponse> _fileStream;

  @override
  void initState() {
    super.initState();
    _fileStream =
        AppPdfCache.instance.getFileStream(widget.pdfUrl, withProgress: true);
  }

  // Swipe horizontal (satu page sebelah satu page)
  PdfPageLayout _horizontalLayout(List<PdfPage> pages, PdfViewerParams params) {
    final height =
        pages.fold<double>(0, (m, p) => p.height > m ? p.height : m) +
            params.margin * 2;
    final layouts = <Rect>[];
    double x = params.margin;
    for (final page in pages) {
      layouts.add(Rect.fromLTWH(x, params.margin, page.width, page.height));
      x += page.width + params.margin;
    }
    return PdfPageLayout(pageLayouts: layouts, documentSize: Size(x, height));
  }

  Widget _loading(HomePalette palette, double? progress) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            value: progress,
            valueColor: AlwaysStoppedAnimation<Color>(palette.accent),
          ),
          const SizedBox(height: 16),
          if (progress != null)
            Text(
              '${(progress * 100).toStringAsFixed(0)}%',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: palette.accent,
              ),
            ),
          const SizedBox(height: 8),
          Text(
            'Loading PDF...',
            style: TextStyle(color: palette.textSecondary, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _error(HomePalette palette, Object error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
          const SizedBox(height: 16),
          Text(
            'Error loading PDF',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: palette.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              error.toString(),
              style: TextStyle(color: palette.textSecondary, fontSize: 14),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = HomePalette.of(context);

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.background,
        elevation: 0,
        iconTheme: IconThemeData(color: palette.accent),
        title: Text(
          widget.pdfTitle,
          style: TextStyle(
            fontFamily: 'Raleway',
            fontWeight: FontWeight.w800,
            fontSize: 20,
            color: palette.textPrimary,
          ),
        ),
        actions: [AppBarMore(iconColor: palette.accent)],
      ),
      body: ContentSafeArea(child: StreamBuilder<FileResponse>(
        stream: _fileStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _error(palette, snapshot.error!);
          }
          final data = snapshot.data;
          if (data is FileInfo) {
            return PdfViewer.file(
              data.file.path,
              params: PdfViewerParams(
                layoutPages: _horizontalLayout,
                errorBannerBuilder: (context, error, stack, ref) =>
                    _error(palette, error),
              ),
            );
          }
          final progress = data is DownloadProgress ? data.progress : null;
          return _loading(palette, progress);
        },
      )),
    );
  }
}
