import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kltheguide/theme/app_theme.dart';
import 'package:kltheguide/widgets/kl_logo.dart';

/// The main screen shows the logo on every tab: tappable on Home (scroll to
/// top), plain on Blog, Maps, E-Book and Contest. Both must sit in exactly
/// the same spot so the AppBar doesn't shift when switching tabs.
Widget _bar(Widget title, {bool dark = false}) => MaterialApp(
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      home: Scaffold(
        appBar: AppBar(titleSpacing: 12, title: title, actions: const [
          IconButton(icon: Icon(Icons.settings_outlined), onPressed: null),
        ]),
      ),
    );

void main() {
  for (final dark in [false, true]) {
    testWidgets('logo position matches with and without tap '
        '(${dark ? 'dark' : 'light'})', (tester) async {
      await tester.pumpWidget(
          _bar(KlLogo(height: 32, onTap: () {}), dark: dark));
      final tappable = tester.getRect(find.byType(KlLogo));
      final tappableImage = tester.getRect(find.byType(Image));

      await tester.pumpWidget(_bar(const KlLogo(height: 32), dark: dark));
      expect(tester.getRect(find.byType(KlLogo)), tappable);
      expect(tester.getRect(find.byType(Image)), tappableImage);
      expect(tappableImage.height, 32);
      expect(
          find.descendant(
              of: find.byType(KlLogo), matching: find.byType(InkWell)),
          findsNothing);
    });
  }

  testWidgets('tappable logo calls onTap', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_bar(KlLogo(height: 32, onTap: () => taps++)));
    await tester.tap(find.byType(KlLogo));
    expect(taps, 1);
  });
}
