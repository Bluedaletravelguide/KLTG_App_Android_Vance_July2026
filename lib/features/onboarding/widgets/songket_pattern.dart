import 'package:flutter/material.dart';
import 'package:kltheguide/core/config/brand_config.dart';

/// The songket/batik accent from the Splash design (01): a grid of white
/// diamonds, each with a small orange ring, on a 36px tile. Wrap it in
/// [Opacity] for the design's 15%.
class SongketPattern extends StatelessWidget {
  const SongketPattern({super.key});

  @override
  Widget build(BuildContext context) => const ExcludeSemantics(
        child: CustomPaint(painter: _SongketPainter(), size: Size.infinite),
      );
}

class _SongketPainter extends CustomPainter {
  const _SongketPainter();

  static const _tile = 36.0;

  @override
  void paint(Canvas canvas, Size size) {
    final diamond = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = BrandConfig.onNavy;
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = BrandConfig.orange;

    canvas.save();
    canvas.clipRect(Offset.zero & size);
    for (var y = 0.0; y < size.height; y += _tile) {
      for (var x = 0.0; x < size.width; x += _tile) {
        final path = Path()
          ..moveTo(x + 18, y + 2)
          ..lineTo(x + 34, y + 18)
          ..lineTo(x + 18, y + 34)
          ..lineTo(x + 2, y + 18)
          ..close();
        canvas.drawPath(path, diamond);
        canvas.drawCircle(Offset(x + 18, y + 18), 3, ring);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SongketPainter oldDelegate) => false;
}
