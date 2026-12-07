import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kltheguide/generated/l10n.dart';
import 'package:kltheguide/home_page_v2.dart';
import 'package:kltheguide/theme/app_component_colors.dart';
import 'package:kltheguide/theme/app_theme.dart';
import 'package:kltheguide/widgets/ad_overlap.dart';
import 'package:kltheguide/widgets/guidebook_chip.dart';
import 'package:kltheguide/widgets/kl_logo.dart';
import 'package:kltheguide/widgets/travel_buddy_button.dart';

/// Mirrors the main screen's Home tab: AppBar with the logo on the left
/// (tap = scroll to top) and a divider once Home is scrolled, over the real
/// HomeScreenV2 body. Network calls fail in tests, so the banner carousel
/// stays hidden and the weather chip shows its fallback.
class _Shell extends StatefulWidget {
  const _Shell();

  @override
  State<_Shell> createState() => _ShellState();
}

class _ShellState extends State<_Shell> {
  final ScrollController controller = ScrollController();
  bool scrolled = false;

  @override
  void initState() {
    super.initState();
    controller.addListener(() {
      final now = controller.offset > 0;
      if (now != scrolled) setState(() => scrolled = now);
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = HomePalette.of(context);
    // Same responsive sizing as the main AppBar in main.dart.
    final size = MediaQuery.of(context).size;
    final logoHeight = _logoHeightFor(size);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: palette.background,
        elevation: 0,
        shape: scrolled
            ? Border(
                bottom: BorderSide(
                  color: Theme.of(context)
                      .extension<AppComponentColors>()!
                      .appBarDivider,
                ),
              )
            : null,
        toolbarHeight: logoHeight + 16,
        titleSpacing: 12,
        title: KlLogo(
          height: logoHeight,
          onTap: () => controller.animateTo(0,
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOutCubic),
        ),
        actions: const [
          IconButton(icon: Icon(Icons.settings_outlined), onPressed: null),
          IconButton(icon: Icon(Icons.more_vert), onPressed: null),
        ],
      ),
      body: HomeScreenV2(scrollController: controller),
    );
  }
}

double _logoHeightFor(Size size) {
  final isLandscape = size.width > size.height;
  return isLandscape ? 44.0 : (size.width < 360 ? 56.0 : 64.0);
}

/// Simulated status bar (px, dpr 1).
const _statusBar = 24.0;

const _devices = <String, Size>{
  'very small phone portrait (320x568)': Size(320, 568),
  'very small phone landscape (568x320)': Size(568, 320),
  'small phone portrait (360x640)': Size(360, 640),
  'small phone landscape (640x360)': Size(640, 360),
  'phone portrait (412x915)': Size(412, 915),
  'phone landscape (915x412)': Size(915, 412),
  'tablet portrait (800x1280)': Size(800, 1280),
  'tablet landscape (1280x800)': Size(1280, 800),
};

void main() {
  // Network images can't load in tests; ignore only those errors so that
  // any layout overflow still fails the test.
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

  for (final device in _devices.entries) {
    for (final dark in [false, true]) {
      final name = '${device.key}, ${dark ? 'dark' : 'light'}';
      testWidgets('Home top layout: $name', (tester) async {
        tester.view.physicalSize = device.value;
        tester.view.devicePixelRatio = 1;
        tester.view.padding = const FakeViewPadding(top: _statusBar);
        tester.view.viewPadding = const FakeViewPadding(top: _statusBar);
        addTearDown(tester.view.reset);

        await tester.pumpWidget(MaterialApp(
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
          home: const _Shell(),
          onGenerateRoute: (settings) => settings.name == '/merchandise'
              ? MaterialPageRoute(
                  settings: settings,
                  builder: (_) => const Scaffold(body: Text('PURCHASE FLOW')))
              : null,
        ));
        await tester.pump(const Duration(seconds: 1));

        // Logo is in the AppBar, not in the body.
        final logo = find.byType(KlLogo);
        expect(logo, findsOneWidget);
        expect(
            find.descendant(of: find.byType(AppBar), matching: logo),
            findsOneWidget);
        expect(find.text('Discover Kuala Lumpur today'), findsNothing);

        // Responsive logo (44 landscape / 56 under 360 / 64), bar = logo +
        // 16 below the status bar; logo full size (2:1, not clipped) and
        // vertically centered with the settings icon.
        final logoHeight = _logoHeightFor(device.value);
        final appBarRect = tester.getRect(find.byType(AppBar));
        expect(appBarRect.height, _statusBar + logoHeight + 16);
        final logoImage = tester.getRect(
            find.descendant(of: logo, matching: find.byType(Image)));
        expect(logoImage.height, logoHeight);
        expect(logoImage.width, logoHeight * 2);
        expect(logoImage.top, greaterThanOrEqualTo(_statusBar));
        expect(logoImage.bottom, lessThanOrEqualTo(appBarRect.bottom));
        final settings = tester.getRect(find.byIcon(Icons.settings_outlined));
        expect(logoImage.center.dy, closeTo(settings.center.dy, 0.5));
        expect(settings.top, greaterThanOrEqualTo(_statusBar));
        // Logo and icons don't overlap and stay on screen.
        final more = tester.getRect(find.byIcon(Icons.more_vert));
        expect(logoImage.right, lessThan(settings.left));
        expect(more.right, lessThanOrEqualTo(device.value.width));

        // Search bar: full content width, placeholder not truncated.
        final searchText = find.text('Search shops, stays, spas…');
        expect(searchText, findsOneWidget);
        final paragraph =
            tester.renderObject<RenderParagraph>(searchText);
        expect(paragraph.didExceedMaxLines, isFalse);
        final hero = tester.getRect(find.byType(Hero).first);
        final gutter = device.value.width < 360 ? 12.0 : 16.0;
        final contentWidth =
            (device.value.width - 2 * gutter).clamp(0, 960).toDouble();
        expect(hero.width, closeTo(contentWidth, 0.5));
        // Directly below the AppBar (8px top padding).
        final appBarBottom = tester.getRect(find.byType(AppBar)).bottom;
        expect(hero.top, closeTo(appBarBottom + 8, 0.5));

        // Order: search bar, then the camera + weather row.
        final camera = tester.getRect(find.byIcon(Icons.camera_alt_rounded));
        expect(camera.top, greaterThan(hero.bottom));

        // Guidebook chip: right of the weather chip, 8px gap, fills the row
        // to the content edge, same height as the weather chip; short label
        // under 380 wide.
        final compact = device.value.width < 380;
        expect(find.text(GuidebookChip.fullLabel),
            compact ? findsNothing : findsOneWidget);
        expect(find.text(GuidebookChip.shortLabel),
            compact ? findsOneWidget : findsNothing);
        final chip = tester.getRect(find.byType(GuidebookChip));
        final weather = tester.getRect(find
            .ancestor(
                of: find.text('Kuala Lumpur'), matching: find.byType(Material))
            .first);
        expect(chip.left - weather.right, closeTo(8, 0.5));
        expect(chip.right, closeTo(hero.right, 0.5));
        expect(chip.height, closeTo(weather.height, 0.5));
        expect(chip.top, closeTo(weather.top, 0.5));
        expect(chip.width, greaterThanOrEqualTo(compact ? 112 : 150));
        final chipText = tester.renderObject<RenderParagraph>(find.text(
            compact ? GuidebookChip.shortLabel : GuidebookChip.fullLabel));
        expect(chipText.didExceedMaxLines, isFalse);

        // Scroll down: divider appears; tap logo: back to top, divider gone.
        AppBar bar() => tester.widget<AppBar>(find.byType(AppBar));
        expect(bar().shape, isNull);
        await tester.drag(
            find.byType(SingleChildScrollView), const Offset(0, -300));
        await tester.pump(const Duration(milliseconds: 500));
        expect(bar().shape, isNotNull);
        await tester.tap(logo);
        // Run the 400ms scroll-to-top animation frame by frame.
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 60));
        }
        expect(bar().shape, isNull);
        expect(tester.getRect(find.byType(Hero).first).top,
            closeTo(appBarBottom + 8, 0.5));

        // Travel Buddy button: compact in landscape, pill in portrait.
        final landscape = device.value.width > device.value.height;
        expect(find.text('Chat with Travel Buddy'),
            landscape ? findsNothing : findsOneWidget);
        expect(find.byType(TravelBuddyButton), findsOneWidget);

        // Tapping the chip opens the purchase flow route.
        await tester.tap(find.byType(GuidebookChip));
        await tester.pumpAndSettle();
        expect(find.text('PURCHASE FLOW'), findsOneWidget);
      });
    }
  }

  testWidgets('Guidebook row: no overflow at 320 wide with 1.5x text',
      (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      supportedLocales: S.delegate.supportedLocales,
      localizationsDelegates: const [
        S.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) => AdOverlapScope(child: child!),
      home: const _Shell(),
    ));
    await tester.pump(const Duration(seconds: 1));
    // Any RenderFlex overflow would have failed the test via onError.
    final chip = tester.getRect(find.byType(GuidebookChip));
    final hero = tester.getRect(find.byType(Hero).first);
    expect(chip.right, closeTo(hero.right, 0.5));
    expect(chip.width, greaterThanOrEqualTo(112));
  });
}
