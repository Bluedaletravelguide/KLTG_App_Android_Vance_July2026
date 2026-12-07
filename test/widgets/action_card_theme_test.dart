import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kltheguide/constants/app_colors.dart';
import 'package:kltheguide/theme/app_component_colors.dart';
import 'package:kltheguide/theme/app_theme.dart';
import 'package:kltheguide/widgets/action_card.dart';

/// Mirrors how the app wires themes: MaterialApp(theme, darkTheme, themeMode)
/// and cards that read their colors from AppComponentColors on every build.
class _Harness extends StatefulWidget {
  const _Harness();

  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  ThemeMode mode = ThemeMode.light;

  void toggle() => setState(() =>
      mode = mode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: mode,
      home: Builder(builder: (context) {
        final c = Theme.of(context).extension<AppComponentColors>()!;
        Widget card(String label, ActionCardColors colors) => SizedBox(
              width: 90,
              child: ActionCard(
                icon: Icons.star,
                label: label,
                onTap: () {},
                backgroundColor: colors.background,
                borderColor: colors.border,
                iconColor: colors.icon,
                iconCircleColor: colors.iconCircle,
                labelColor: colors.label,
              ),
            );
        return Scaffold(
          body: Wrap(children: [
            card('My Trip', c.myTrip),
            card('Saved', c.saved),
            card('Tools', c.tools),
            card('Alerts', c.alerts),
            card('Instagram', c.instagram),
            card('WhatsApp', c.whatsapp),
            card('Support', c.support),
          ]),
        );
      }),
    );
  }
}

typedef _Expected = (Color bg, Color border, Color icon, Color circle, Color label);

void _expectCard(WidgetTester tester, String label, _Expected e) {
  final card = find.ancestor(
      of: find.text(label), matching: find.byType(ActionCard));
  final material = tester.widget<Material>(
      find.descendant(of: card, matching: find.byType(Material)).first);
  final shape = material.shape! as RoundedRectangleBorder;
  final icon = tester
      .widget<Icon>(find.descendant(of: card, matching: find.byType(Icon)));
  final circle = tester.widget<Container>(
      find.descendant(of: card, matching: find.byType(Container)).first);
  final text =
      tester.widget<Text>(find.descendant(of: card, matching: find.byType(Text)));

  expect(material.color, e.$1, reason: '$label background');
  expect(shape.side.color, e.$2, reason: '$label border');
  expect(shape.side.width, 1, reason: '$label border width');
  expect(icon.color, e.$3, reason: '$label icon');
  expect((circle.decoration! as BoxDecoration).color, e.$4,
      reason: '$label icon circle');
  expect(text.style!.color, e.$5, reason: '$label label');
}

const _white = Color(0xFFFFFFFF);
const _circleDark = Color(0x1AFFFFFF);
const _blueLight = Color(0xFF2F5FC4);
const _noBorder = Color(0x00000000);
const _blueDark = Color(0xFF1E3466);
const _borderDark = Color(0xFF2F4A85);
const _labelDark = Color(0xFFE5E7EB);

final _light = <String, _Expected>{
  'My Trip': (_blueLight, _noBorder, Color(0xFF0F9D7A), _white, _white),
  'Saved': (_blueLight, _noBorder, Color(0xFFE04848), _white, _white),
  'Tools': (_blueLight, _noBorder, Color(0xFF8B44D6), _white, _white),
  'Alerts': (_blueLight, _noBorder, Color(0xFFE07E2A), _white, _white),
  'Instagram': (_blueLight, _noBorder, Color(0xFFE4405F), _white, _white),
  'WhatsApp': (_blueLight, _noBorder, Color(0xFF1FAF54), _white, _white),
  'Support': (_blueLight, _noBorder, Color(0xFF2E2B70), _white, _white),
};

final _dark = <String, _Expected>{
  'My Trip': (_blueDark, _borderDark, Color(0xFF4FD1AE), _circleDark, _labelDark),
  'Saved': (_blueDark, _borderDark, Color(0xFFF27A7A), _circleDark, _labelDark),
  'Tools': (_blueDark, _borderDark, Color(0xFFB98AF0), _circleDark, _labelDark),
  'Alerts': (_blueDark, _borderDark, Color(0xFFF5A55A), _circleDark, _labelDark),
  'Instagram': (_blueDark, _borderDark, Color(0xFFF06292), _circleDark, _labelDark),
  'WhatsApp': (_blueDark, _borderDark, Color(0xFF4ADE80), _circleDark, _labelDark),
  'Support': (_blueDark, _borderDark, Color(0xFFA9A5F0), _circleDark, _labelDark),
};

void _expectAll(WidgetTester tester, Map<String, _Expected> expected) {
  expected.forEach((label, e) => _expectCard(tester, label, e));
}

void main() {
  testWidgets('action cards switch light <-> dark colors immediately',
      (tester) async {
    await tester.pumpWidget(const _Harness());
    _expectAll(tester, _light);

    final state = tester.state<_HarnessState>(find.byType(_Harness));
    state.toggle();
    await tester.pumpAndSettle();
    _expectAll(tester, _dark);

    state.toggle();
    await tester.pumpAndSettle();
    _expectAll(tester, _light);
  });

  test('bottom navigation bar theme colors', () {
    Color? icon(ThemeData t, Set<WidgetState> s) =>
        t.navigationBarTheme.iconTheme!.resolve(s)!.color;
    Color? label(ThemeData t, Set<WidgetState> s) =>
        t.navigationBarTheme.labelTextStyle!.resolve(s)!.color;
    const sel = {WidgetState.selected};
    const unsel = <WidgetState>{};

    final light = AppTheme.light;
    expect(light.navigationBarTheme.backgroundColor, const Color(0xFF2E2B70));
    expect(light.navigationBarTheme.indicatorColor, const Color(0xFFFFFFFF));
    expect(icon(light, sel), const Color(0xFF2E2B70));
    expect(label(light, sel), const Color(0xFFFFFFFF));
    expect(icon(light, unsel), const Color(0xFFB9B7E0));
    expect(label(light, unsel), const Color(0xFFB9B7E0));
    expect(light.extension<AppComponentColors>()!.navTopBorder, isNull);

    final dark = AppTheme.dark;
    expect(dark.navigationBarTheme.backgroundColor, const Color(0xFF171A23));
    expect(dark.navigationBarTheme.indicatorColor, const Color(0xFF2E2B70));
    expect(icon(dark, sel), const Color(0xFFFFFFFF));
    expect(label(dark, sel), const Color(0xFFA9A5F0));
    expect(icon(dark, unsel), const Color(0xFF9CA3AF));
    expect(label(dark, unsel), const Color(0xFF9CA3AF));
    expect(dark.extension<AppComponentColors>()!.navTopBorder,
        const Color(0xFF2A3644));
    expect(AppColors.navBorderDark, const Color(0xFF2A3644));
  });
}
