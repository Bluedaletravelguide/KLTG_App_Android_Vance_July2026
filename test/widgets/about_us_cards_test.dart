import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kltheguide/about_us.dart';
import 'package:kltheguide/generated/l10n.dart';
import 'package:kltheguide/theme/app_theme.dart';
import 'package:package_info_plus/package_info_plus.dart';

// Find Us cards and the App Version card use the same blue card colors as
// Home's quick access cards. (icon, light / dark)
const _icons = {
  'Facebook': (Color(0xFF1877F2), Color(0xFF4C9AFF)),
  'Instagram': (Color(0xFFE4405F), Color(0xFFF06292)),
  'TikTok': (Color(0xFF000000), Color(0xFFFFFFFF)),
  'Website': (Color(0xFF2E2B70), Color(0xFFA9A5F0)),
};

Future<void> _pump(WidgetTester tester, {required bool dark}) async {
  tester.view.physicalSize = const Size(412, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  PackageInfo.setMockInitialValues(
    appName: 'KLTG',
    packageName: 'my.com.kltheguide',
    version: '1.2.3',
    buildNumber: '45',
    buildSignature: '',
  );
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
    home: const AboutUsPage(),
  ));
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  for (final dark in [false, true]) {
    testWidgets('Find Us + App Version cards (${dark ? 'dark' : 'light'})',
        (tester) async {
      await _pump(tester, dark: dark);
      final bg = dark ? const Color(0xFF1E3466) : const Color(0xFF2F5FC4);
      final border = dark ? const Color(0xFF2F4A85) : const Color(0x00000000);
      final label = dark ? const Color(0xFFE5E7EB) : const Color(0xFFFFFFFF);
      final circle = dark ? const Color(0x1AFFFFFF) : const Color(0xFFFFFFFF);

      for (final e in _icons.entries) {
        final text = find.text(e.key);
        expect(text, findsOneWidget);
        expect(tester.widget<Text>(text).style!.color, label, reason: e.key);

        final card = find.ancestor(of: text, matching: find.byType(Material)).first;
        final material = tester.widget<Material>(card);
        expect(material.color, bg, reason: e.key);
        expect(material.elevation, 0);
        final side = (material.shape as RoundedRectangleBorder).side;
        expect(side.color, border);
        expect(side.width, 1);

        final icon = tester.widget<Icon>(
            find.descendant(of: card, matching: find.byType(Icon)));
        expect(icon.color, dark ? e.value.$2 : e.value.$1, reason: e.key);
        expect(icon.size, 32);
        final circleBox = tester.widget<Container>(find
            .ancestor(
                of: find.byWidget(icon), matching: find.byType(Container))
            .first);
        expect((circleBox.decoration as BoxDecoration).color, circle);

        // Layout unchanged: 140px wide cards.
        expect(tester.getSize(card).width, 140);
      }

      // App Version card.
      final version = find.textContaining('1.2.3');
      expect(version, findsOneWidget);
      expect(tester.widget<Text>(version).style!.color, label);
      final info = tester.widget<Icon>(find.byIcon(Icons.info_outline_rounded));
      expect(info.color,
          dark ? const Color(0xFFA9A5F0) : const Color(0xFF2E2B70));
      final versionCard = tester.widget<Container>(find
          .ancestor(of: version, matching: find.byType(Container))
          .last);
      final deco = versionCard.decoration as BoxDecoration;
      expect(deco.color, bg);
      expect(deco.boxShadow, isNull);
      final fg = versionCard.foregroundDecoration as BoxDecoration;
      expect((fg.border as Border).top.color, border);
    });
  }
}
