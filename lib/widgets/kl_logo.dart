import 'package:flutter/material.dart';

/// KL The Guide logo (artwork is 2:1), aspect ratio kept. In dark mode it
/// sits on a white rounded badge so the navy "KL" stays legible on the dark
/// background. With [onTap] it becomes a button (e.g. "scroll to top").
class KlLogo extends StatelessWidget {
  final double height;
  final VoidCallback? onTap;
  final String? tapHint;

  const KlLogo({super.key, this.height = 32, this.onTap, this.tapHint});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final image = Image.asset(
      'assets/images/Logo_100x50.png',
      height: height,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
    );
    Widget logo = SizedBox(
      height: height,
      child: AspectRatio(
        aspectRatio: 2,
        child: isDark
            ? DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(height * 0.23),
                ),
                child: image,
              )
            : image,
      ),
    );

    // Same padding with or without a tap action, so the logo sits in the
    // same spot on every AppBar. It also keeps the tap target at least 48px
    // tall in a 56px AppBar.
    final padded = Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: logo,
    );

    final tap = onTap;
    if (tap == null) {
      return Semantics(label: 'KL The Guide', image: true, child: padded);
    }
    return Semantics(
      button: true,
      label: 'KL The Guide',
      hint: tapHint,
      excludeSemantics: true,
      child: InkWell(
        onTap: tap,
        borderRadius: BorderRadius.circular(8),
        child: padded,
      ),
    );
  }
}
