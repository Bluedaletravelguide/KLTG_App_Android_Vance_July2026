import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kltheguide/home_page_v2.dart';
import 'package:kltheguide/theme/app_theme.dart';
import 'package:kltheguide/widgets/ad_overlap.dart';
import 'package:kltheguide/widgets/travel_buddy_button.dart';

/// Stand-in for a loaded AppBannerAd (real ads can't load in tests): a box
/// of banner size registered with [AdOverlapRegistry] exactly like
/// AppBannerAd does once its ad has loaded.
class _FakeBanner extends StatefulWidget {
  final double height;
  const _FakeBanner({required this.height});

  @override
  State<_FakeBanner> createState() => _FakeBannerState();
}

class _FakeBannerState extends State<_FakeBanner> {
  final GlobalKey _key = GlobalKey(debugLabel: 'banner');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        AdOverlapRegistry.instance.register(_key, ModalRoute.of(context));
      }
    });
  }

  @override
  void dispose() {
    AdOverlapRegistry.instance.unregister(_key);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Container(
        key: _key,
        height: widget.height,
        color: Colors.grey,
      );
}

/// Same layout as the Home tab: scrollable content with bottom padding of
/// button height + 16, and the Travel Buddy button floating bottom-right.
Widget _home({required double bannerTop, required bool bannerIsLast}) {
  return MaterialApp(
    theme: AppTheme.light,
    builder: (context, child) => AdOverlapScope(child: child!),
    home: Builder(builder: (context) {
      final palette = HomePalette.of(context);
      final width = MediaQuery.sizeOf(context).width;
      return Scaffold(
        body: Stack(children: [
          SingleChildScrollView(
            key: const Key('scroll'),
            padding: EdgeInsets.fromLTRB(
                16, 8, 16, TravelBuddyButton.contentBottomPadding(context)),
            child: Column(children: [
              SizedBox(height: bannerTop),
              const _FakeBanner(height: 60),
              if (!bannerIsLast) const SizedBox(height: 1500),
            ]),
          ),
          Positioned(
            right: 16,
            bottom: 16,
            child: AdAvoidingFloating(
              child: TravelBuddyButton(
                palette: palette,
                maxWidth: width - 32,
                onTap: () {},
              ),
            ),
          ),
        ]),
      );
    }),
  );
}

Rect _bannerVisibleRect(WidgetTester tester) {
  final banner = tester.getRect(find.byType(_FakeBanner));
  final viewport = tester.getRect(find.byKey(const Key('scroll')));
  return banner.intersect(viewport);
}

/// The button's resting rect (layout position, before its hide animation).
Rect _buttonRect(WidgetTester tester) =>
    tester.getRect(find.byType(AdAvoidingFloating));

bool _buttonShown(WidgetTester tester) => !tester
    .widget<IgnorePointer>(find.descendant(
        of: find.byType(AdAvoidingFloating),
        matching: find.byType(IgnorePointer)))
    .ignoring;

/// The policy: whenever the button is shown, it doesn't touch the banner.
void _expectNoOverlap(WidgetTester tester, String where) {
  final banner = _bannerVisibleRect(tester);
  final visibleBanner = banner.width > 0 && banner.height > 0;
  if (_buttonShown(tester) && visibleBanner) {
    expect(_buttonRect(tester).overlaps(banner), isFalse,
        reason: 'button overlaps banner $where');
  }
}

const _devices = <String, Size>{
  'small phone portrait (5in, 360x640)': Size(360, 640),
  'small phone landscape (640x360)': Size(640, 360),
  'tablet portrait (800x1280)': Size(800, 1280),
  'tablet landscape (1280x800)': Size(1280, 800),
};

void main() {
  for (final entry in _devices.entries) {
    final size = entry.value;
    final landscape = size.width > size.height;

    group(entry.key, () {
      setUp(() {});

      Future<void> setSize(WidgetTester tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
      }

      testWidgets('button is compact in landscape, full pill in portrait',
          (tester) async {
        await setSize(tester);
        await tester.pumpWidget(_home(bannerTop: 100, bannerIsLast: false));
        await tester.pumpAndSettle();
        expect(find.text('Chat with Travel Buddy'),
            landscape ? findsNothing : findsOneWidget);
        expect(_buttonRect(tester).height, landscape ? 48 : 52);
      });

      testWidgets('scrolling the banner past the button never overlaps',
          (tester) async {
        await setSize(tester);
        // Banner starts right at the bottom of the screen, behind the button.
        await tester.pumpWidget(
            _home(bannerTop: size.height - 120, bannerIsLast: false));
        await tester.pumpAndSettle();

        expect(_buttonShown(tester), isFalse,
            reason: 'banner behind the button at start → button hidden');
        _expectNoOverlap(tester, 'at start');

        // Scroll the banner up through the button's position in small steps.
        for (var i = 0; i < 20; i++) {
          await tester.drag(find.byKey(const Key('scroll')),
              const Offset(0, -20));
          await tester.pumpAndSettle();
          _expectNoOverlap(tester, 'after scrolling ${(i + 1) * 20}px');
        }

        // Banner now well above the button → button visible again.
        await tester.drag(
            find.byKey(const Key('scroll')), Offset(0, -size.height));
        await tester.pumpAndSettle();
        expect(_buttonShown(tester), isTrue,
            reason: 'no overlap any more → button shown again');
        _expectNoOverlap(tester, 'after scrolling away');
      });

      testWidgets(
          'bottom padding lets the last item (banner) scroll clear of the '
          'button', (tester) async {
        await setSize(tester);
        await tester.pumpWidget(_home(bannerTop: 2000, bannerIsLast: true));
        await tester.pumpAndSettle();
        // Scroll to the very end.
        await tester.drag(
            find.byKey(const Key('scroll')), const Offset(0, -5000));
        await tester.pumpAndSettle();

        final banner = _bannerVisibleRect(tester);
        final button = _buttonRect(tester);
        expect(banner.bottom <= button.top, isTrue,
            reason: 'banner bottom ${banner.bottom} vs button top '
                '${button.top}');
        expect(_buttonShown(tester), isTrue);
      });
    });
  }
}
