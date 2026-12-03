import 'package:flutter/widgets.dart';

/// A vertical dashed line, [thickness] wide, as tall as its parent allows.
class DashedLine extends StatelessWidget {
  const DashedLine({super.key, required this.color, this.thickness = 2.5, this.dash = 6, this.gap = 4});

  final Color color;
  final double thickness;
  final double dash;
  final double gap;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(thickness, double.infinity),
    painter: _DashedLinePainter(color: color, thickness: thickness, dash: dash, gap: gap),
  );
}

class _DashedLinePainter extends CustomPainter {
  _DashedLinePainter({required this.color, required this.thickness, required this.dash, required this.gap});

  final Color color;
  final double thickness;
  final double dash;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (var y = 0.0; y < size.height; y += dash + gap) {
      final end = (y + dash).clamp(0, size.height).toDouble();
      canvas.drawRect(Rect.fromLTRB(0, y, thickness, end), paint);
    }
  }

  @override
  bool shouldRepaint(_DashedLinePainter old) =>
      old.color != color || old.thickness != thickness || old.dash != dash || old.gap != gap;
}
