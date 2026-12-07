import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kltheguide/generated/l10n.dart';
import 'package:kltheguide/theme/app_theme.dart';
import 'package:kltheguide/travel_tools_page.dart';
import 'package:kltheguide/widgets/action_card.dart';

const _expected = {
  // title: [bg, border, icon, title] light, then dark
  'Currency Converter': [
    [0xFFFDF3D7, 0xFFF3DC9A, 0xFFC9900B, 0xFF7A5506],
    [0xFF3A2E12, 0xFF5C4A1E, 0xFFF2C14E, 0xFFF8E3A8],
  ],
  'Phrasebook': [
    [0xFFDDF3EC, 0xFFB5E3D3, 0xFF0F9D7A, 0xFF0B5E4A],
    [0xFF12302A, 0xFF1F4D43, 0xFF4FD1AE, 0xFFA7F0DA],
  ],
  'Safety & Emergency': [
    [0xFFFDE6E6, 0xFFF6C6C6, 0xFFE04848, 0xFF8E2424],
    [0xFF3A1A1D, 0xFF5C2A2F, 0xFFF27A7A, 0xFFF8C1C1],
  ],
};

const _descriptions = {
  'Currency Converter': 'Convert MYR',
  'Phrasebook': 'Useful Malay phrases',
  'Safety & Emergency': 'Emergency numbers',
};

Future<void> _pump(WidgetTester tester, Size size,
    {bool dark = false, double textScale = 1}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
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
    home: const TravelToolsPage(),
  ));
  await tester.pump();
}

void main() {
  for (final dark in [false, true]) {
    testWidgets('colors, descriptions, 1px border, no shadow '
        '(${dark ? 'dark' : 'light'})', (tester) async {
      await _pump(tester, const Size(360, 640), dark: dark);
      for (final e in _expected.entries) {
        final c = e.value[dark ? 1 : 0];
        final card = tester.widget<ActionCard>(find.ancestor(
            of: find.text(e.key), matching: find.byType(ActionCard)));
        expect(card.backgroundColor, Color(c[0]), reason: e.key);
        expect(card.borderColor, Color(c[1]), reason: e.key);
        expect(card.iconColor, Color(c[2]), reason: e.key);
        expect(card.labelColor, Color(c[3]), reason: e.key);
        expect(card.iconCircleColor,
            dark ? const Color(0x1AFFFFFF) : const Color(0xFFFFFFFF));

        final desc = tester.widget<Text>(find.text(_descriptions[e.key]!));
        expect(desc.style!.color, Color(c[3]).withValues(alpha: 0.75));
        expect(desc.maxLines, 1);

        final material = tester.widget<Material>(find
            .descendant(
                of: find.byWidget(card), matching: find.byType(Material))
            .first);
        expect(material.elevation, 0);
        final shape = material.shape as RoundedRectangleBorder;
        expect(shape.side.width, 1);
        expect(shape.side.color, Color(c[1]));
      }
    });
  }

  const devices = {
    'phone 360 (2 cols)': (Size(360, 640), 2),
    'small phone 320 (2 cols)': (Size(320, 568), 2),
    'landscape 640 (3 cols)': (Size(640, 360), 3),
    'tablet 1024 (4 cols)': (Size(1024, 768), 4),
  };
  for (final d in devices.entries) {
    for (final scale in [1.0, 1.3]) {
      testWidgets('layout ${d.key}, text x$scale', (tester) async {
        await _pump(tester, d.value.$1, textScale: scale);
        final cards = find.byType(ActionCard);
        expect(cards, findsNWidgets(3));
        final rects = [for (var i = 0; i < 3; i++) tester.getRect(cards.at(i))];

        // Column count follows the responsive grid rules.
        final firstRowCount =
            rects.where((r) => (r.top - rects[0].top).abs() < 0.5).length;
        // Only 3 tools, so a 4-column row holds 3.
        expect(firstRowCount, d.value.$2 < 3 ? d.value.$2 : 3);

        // Cards in the same row have the same height.
        for (final r in rects) {
          if ((r.top - rects[0].top).abs() < 0.5) {
            expect(r.height, closeTo(rects[0].height, 0.5));
          }
        }

        for (var i = 0; i < 3; i++) {
          final card = cards.at(i);
          final column = tester.getRect(find
              .descendant(of: card, matching: find.byType(Column))
              .first);
          // No empty space: the tallest card in its row is exactly content
          // + 16px padding top and bottom; content is centered both ways.
          expect(rects[i].height, greaterThanOrEqualTo(column.height + 32 - 0.5));
          expect(column.center.dx, closeTo(rects[i].center.dx, 0.5));
          expect(column.center.dy, closeTo(rects[i].center.dy, 0.5));
          // Text fits. Tests render with a square-glyph font that is much
          // wider than the app font, so only check where that's meaningful
          // (default text size, phones 360px and wider).
          if (scale == 1.0 && d.value.$1.width >= 360) {
            for (final p in tester.renderObjectList<RenderParagraph>(
                find.descendant(of: card, matching: find.byType(RichText)))) {
              if (p.text.toPlainText() == _descriptions.values.elementAt(i)) {
                continue; // description may ellipsize on tiny tiles
              }
              expect(p.didExceedMaxLines, isFalse,
                  reason: p.text.toPlainText());
            }
          }
        }
        // Tallest card has no extra space at all.
        final tallest = rects.map((r) => r.height).reduce((a, b) => a > b ? a : b);
        final contentHeights = [
          for (var i = 0; i < 3; i++)
            tester
                .getRect(find
                    .descendant(of: cards.at(i), matching: find.byType(Column))
                    .first)
                .height
        ];
        final tallestContent = contentHeights.reduce((a, b) => a > b ? a : b);
        expect(tallest, closeTo(tallestContent + 32, 0.5));
      });
    }
  }
}
