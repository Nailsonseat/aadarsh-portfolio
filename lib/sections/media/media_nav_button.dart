import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import '../../widgets/pressable.dart';

/// The drawn icons of the media sections (24-unit grid, 2.2 stroke).
enum MediaGlyph { chevronLeft, chevronRight, play, expand, close, arrowUpRight, arrowBoth }

/// Paints a [MediaGlyph] in [color] on a square canvas.
class MediaGlyphIcon extends StatelessWidget {
  const MediaGlyphIcon(this.glyph, {super.key, required this.color, this.size = 18});

  final MediaGlyph glyph;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(size: Size.square(size), painter: _GlyphPainter(glyph, color)),
  );
}

class _GlyphPainter extends CustomPainter {
  _GlyphPainter(this.glyph, this.color);

  final MediaGlyph glyph;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2 * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    Offset p(double x, double y) => Offset(x * s, y * s);
    Path poly(List<Offset> points) {
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (final point in points.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      return path;
    }

    switch (glyph) {
      case MediaGlyph.chevronLeft:
        canvas.drawPath(poly([p(15, 6), p(9, 12), p(15, 18)]), stroke);
      case MediaGlyph.chevronRight:
        canvas.drawPath(poly([p(9, 6), p(15, 12), p(9, 18)]), stroke);
      case MediaGlyph.play:
        canvas.drawPath(poly([p(8, 5), p(20, 12), p(8, 19)])..close(), Paint()..color = color);
      case MediaGlyph.expand:
        stroke.strokeWidth = 2 * s;
        canvas.drawPath(poly([p(4, 9), p(4, 4), p(9, 4)]), stroke);
        canvas.drawPath(poly([p(20, 15), p(20, 20), p(15, 20)]), stroke);
      case MediaGlyph.close:
        canvas.drawPath(poly([p(6, 6), p(18, 18)]), stroke);
        canvas.drawPath(poly([p(18, 6), p(6, 18)]), stroke);
      case MediaGlyph.arrowUpRight:
        stroke.strokeWidth = 2 * s;
        canvas.drawPath(poly([p(7, 17), p(17, 7)]), stroke);
        canvas.drawPath(poly([p(8, 7), p(17, 7), p(17, 16)]), stroke);
      case MediaGlyph.arrowBoth:
        stroke.strokeWidth = 2 * s;
        canvas.drawPath(poly([p(4, 12), p(20, 12)]), stroke);
        canvas.drawPath(poly([p(8, 8), p(4, 12), p(8, 16)]), stroke);
        canvas.drawPath(poly([p(16, 8), p(20, 12), p(16, 16)]), stroke);
    }
  }

  @override
  bool shouldRepaint(_GlyphPainter old) => old.glyph != glyph || old.color != color;
}

/// A round button of the media sections (`.rbtn` on the boards): 44px, grows
/// 8% on hover with a spring and shrinks to 92% while pressed.
class MediaRoundButton extends StatefulWidget {
  const MediaRoundButton({
    super.key,
    required this.label,
    required this.onTap,
    required this.glyph,
    this.background = AppColors.chip,
    this.foreground = AppColors.ink,
    this.size = 44,
    this.glyphSize = 18,
  });

  /// Accessible name.
  final String label;
  final VoidCallback onTap;
  final MediaGlyph glyph;
  final Color background;
  final Color foreground;
  final double size;
  final double glyphSize;

  @override
  State<MediaRoundButton> createState() => _MediaRoundButtonState();
}

class _MediaRoundButtonState extends State<MediaRoundButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: widget.onTap,
      semanticLabel: widget.label,
      builder: (context, hovered) => Listener(
        onPointerDown: (_) => _setPressed(true),
        onPointerUp: (_) => _setPressed(false),
        onPointerCancel: (_) => _setPressed(false),
        child: AnimatedScale(
          scale: _pressed
              ? .92
              : hovered
              ? 1.08
              : 1,
          duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.hover,
          curve: AppMotion.spring,
          child: Container(
            width: widget.size,
            height: widget.size,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: widget.background, shape: BoxShape.circle),
            child: MediaGlyphIcon(widget.glyph, color: widget.foreground, size: widget.glyphSize),
          ),
        ),
      ),
    );
  }
}

/// Draws the cobalt keyboard focus ring around [child] while [show] is true.
class MediaFocusRing extends StatelessWidget {
  const MediaFocusRing({super.key, required this.show, required this.radius, required this.child});

  final bool show;
  final BorderRadius radius;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      child,
      if (show)
        Positioned.fill(
          left: -5,
          top: -5,
          right: -5,
          bottom: -5,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: radius,
                border: Border.all(color: AppColors.cobalt, width: 2),
              ),
            ),
          ),
        ),
    ],
  );
}
