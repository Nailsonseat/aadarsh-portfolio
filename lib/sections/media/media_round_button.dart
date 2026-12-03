import 'package:flutter/widgets.dart';

import '../../theme/app_motion.dart';
import '../../widgets/pressable.dart';

/// The glyphs of the round media buttons (24px grid, like the boards' SVGs).
enum MediaIcon {
  /// Filled triangle with rounded corners (audio play).
  playSolid,

  /// Two filled bars (audio pause).
  pauseSolid,

  /// Outlined triangle (loop play).
  playOutline,

  /// Two stroked bars (loop pause).
  pauseLines,
}

/// A round icon button (`.rbtn` in the boards): grows 8% on hover, shrinks 8%
/// while pressed, both with the spring. [label] is its accessible name.
class MediaRoundButton extends StatefulWidget {
  const MediaRoundButton({
    super.key,
    required this.label,
    required this.onTap,
    required this.icon,
    required this.background,
    required this.foreground,
    this.size = 44,
    this.iconSize = 18,
  });

  final String label;
  final VoidCallback onTap;
  final MediaIcon icon;
  final Color background;
  final Color foreground;
  final double size;
  final double iconSize;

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
            child: CustomPaint(
              size: Size.square(widget.iconSize),
              painter: _MediaIconPainter(widget.icon, widget.foreground),
            ),
          ),
        ),
      ),
    );
  }
}

class _MediaIconPainter extends CustomPainter {
  const _MediaIconPainter(this.icon, this.color);

  final MediaIcon icon;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    final fill = Paint()..color = color;
    Paint stroke(double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    Path play(double x, double y, double w, double h) => Path()
      ..moveTo(x * s, y * s)
      ..lineTo((x + w) * s, (y + h / 2) * s)
      ..lineTo(x * s, (y + h) * s)
      ..close();

    switch (icon) {
      case MediaIcon.playSolid:
        final path = play(8, 5, 12, 14);
        canvas.drawPath(path, fill);
        canvas.drawPath(path, stroke(1.5));
      case MediaIcon.pauseSolid:
        final path = Path()
          ..addRect(Rect.fromLTWH(8 * s, 5 * s, 3 * s, 14 * s))
          ..addRect(Rect.fromLTWH(13 * s, 5 * s, 3 * s, 14 * s));
        canvas.drawPath(path, fill);
        canvas.drawPath(path, stroke(1.5));
      case MediaIcon.playOutline:
        canvas.drawPath(play(7, 4, 13, 16), stroke(2.2));
      case MediaIcon.pauseLines:
        final path = Path()
          ..moveTo(8 * s, 5 * s)
          ..lineTo(8 * s, 19 * s)
          ..moveTo(16 * s, 5 * s)
          ..lineTo(16 * s, 19 * s);
        canvas.drawPath(path, stroke(2.2));
    }
  }

  @override
  bool shouldRepaint(_MediaIconPainter old) => old.icon != icon || old.color != color;
}
