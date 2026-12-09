import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../config/brand_config.dart';

/// Brand navy background with the city skyline silhouette at the bottom.
/// Fits phones, foldables, tablets and landscape.
/// Put content on top through [child].
class SkylineBackground extends StatelessWidget {
  const SkylineBackground({
    super.key,
    this.child,
    this.opacity = 0.12,
    this.heightFactor = 0.36,
  });

  final Widget? child;

  /// How visible the skyline is. Lower it (e.g. 0.08) if it competes
  /// with content on top.
  final double opacity;

  /// Skyline height as a fraction of the screen height.
  final double heightFactor;

  /// Width / height of kl_skyline_wide.svg (viewBox 1600 x 300).
  static const _svgAspect = 1600 / 300;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: BrandConfig.navy,
      child: LayoutBuilder(
        builder: (context, c) {
          final skylineHeight = math.max(
            c.maxHeight * heightFactor,
            c.maxWidth / _svgAspect,
          );

          return Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: skylineHeight,
                child: ExcludeSemantics(
                  child: Opacity(
                    opacity: opacity,
                    child: SvgPicture.asset(
                      BrandConfig.skyline,
                      fit: BoxFit.cover,
                      alignment: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ),
              if (child != null) child!,
            ],
          );
        },
      ),
    );
  }
}