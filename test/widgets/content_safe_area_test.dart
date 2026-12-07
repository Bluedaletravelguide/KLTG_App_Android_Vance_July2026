import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kltheguide/explore/explore_kl_hub.dart';
import 'package:kltheguide/generated/l10n.dart';
import 'package:kltheguide/theme/app_theme.dart';
import 'package:kltheguide/travel_tools_page.dart';
import 'package:kltheguide/widgets/ad_overlap.dart';
import 'package:kltheguide/widgets/content_safe_area.dart';

/// Edge-to-edge: content pages must end above the Android system navigation
/// bar (3-button or gesture) and, in landscape, clear a side 3-button bar.
/// System bars are simulated with view padding (physical px, dpr 1).
class _Nav {
  final String name;
  final Size size;
  final FakeViewPadding padding;
  const _Nav(this.name, this.size, this.padding);
}

const _status = 24.0;
const _cases = [
  _Nav('3-button, portrait', Size(360, 640),
      FakeViewPadding(top: _status, bottom: 48)),
  _Nav('gesture, portrait', Size(360, 640),
      FakeViewPadding(top: _status, bottom: 24)),
  // Phones in landscape put the 3-button bar on the side.
  _Nav('3-button, landscape (bar on right)', Size(640, 360),
      FakeViewPadding(top: _status, right: 48)),
  _Nav('gesture, landscape', Size(640, 360),
      FakeViewPadding(top: _status, bottom: 24)),
];

Widget _app(Widget page, {required bool dark}) => MaterialApp(
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      supportedLocales: S.delegate.supportedLocales,
      localizationsDelegates: const [
        S.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) => AdOverlapScope(child: child!),
      home: page,
    );

void main() {
  void Function(FlutterErrorDetails)? original;
  setUp(() {
    original = FlutterError.onError;
    FlutterError.onError = (details) {
      final text = details.toString();
      final isImageLoad = details.library == 'image resource service' ||
          text.contains('HttpException') ||
          text.contains('MissingPluginException') ||
          text.contains('NetworkImageLoadException');
      if (!isImageLoad) original?.call(details);
    };
  });
  tearDown(() => FlutterError.onError = original);

  final pages = <String, Widget Function()>{
    'Explore KL': () => const ExploreKL(),
    'Travel Tools': () => const TravelToolsPage(),
  };

  for (final page in pages.entries) {
    for (final nav in _cases) {
      for (final dark in [false, true]) {
        testWidgets(
            '${page.key}: last content clears system bars '
            '(${nav.name}, ${dark ? 'dark' : 'light'})', (tester) async {
          tester.view.physicalSize = nav.size;
          tester.view.devicePixelRatio = 1;
          tester.view.padding = nav.padding;
          tester.view.viewPadding = nav.padding;
          addTearDown(tester.view.reset);

          await tester.pumpWidget(_app(page.value(), dark: dark));
          await tester.pump(const Duration(milliseconds: 500));

          // Scroll to the very end.
          final scrollable = find.byType(Scrollable).last;
          for (var i = 0; i < 20; i++) {
            await tester.drag(scrollable, const Offset(0, -600));
            await tester.pump(const Duration(milliseconds: 300));
          }

          final body = tester.getRect(find.byType(ContentSafeArea));
          final screen = Offset.zero & nav.size;
          final safe = Rect.fromLTRB(
            nav.padding.left,
            nav.padding.top,
            screen.width - nav.padding.right,
            screen.height - nav.padding.bottom,
          );

          // The body's content area ends exactly at the system bars.
          final inner = tester.getRect(find
              .descendant(
                  of: find.byType(ContentSafeArea),
                  matching: find.byType(MediaQuery))
              .first);
          expect(inner.bottom, closeTo(safe.bottom, 0.5));
          expect(inner.left, closeTo(safe.left, 0.5));
          expect(inner.right, closeTo(safe.right, 0.5));
          // The page background still fills behind the system bar.
          expect(body.bottom, screen.bottom);

          // Every visible tile ends above the bottom system bar and inside
          // the side bar.
          final tiles = find.descendant(
              of: find.byType(ContentSafeArea),
              matching: find.byType(InkWell));
          expect(tiles, findsWidgets);
          for (final e in tiles.evaluate()) {
            final r = tester.getRect(find.byWidget(e.widget));
            if (r.top >= safe.bottom) continue; // off screen
            expect(r.bottom, lessThanOrEqualTo(safe.bottom + 0.5));
            expect(r.right, lessThanOrEqualTo(safe.right + 0.5));
          }
        });
      }
    }
  }
}
