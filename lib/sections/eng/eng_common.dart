import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_text.dart';
import '../../widgets/entrance.dart';

/// The `pop` of the Engineering board: scale up from 50% with a spring, 500ms.
Widget engPop({required bool play, Duration delay = Duration.zero, required Widget child}) => Entrance(
  play: play,
  delay: delay,
  duration: const Duration(milliseconds: 500),
  curve: AppMotion.spring,
  builder: (context, t, child) => Opacity(
    opacity: t.clamp(0.0, 1.0),
    child: Transform.scale(scale: .5 + .5 * t, child: child),
  ),
  child: child,
);

/// The `rise` of the Engineering board: fade in while rising 16px, 600ms.
Widget engRise({required bool play, Duration delay = Duration.zero, required Widget child}) =>
    Entrance.rise(play: play, delay: delay, distance: 16, child: child);

/// Milliseconds to a [Duration], for the delays of the board's motion notes.
Duration ms(int value) => Duration(milliseconds: value);

/// A 2px ink line that draws itself from its start (`growx` on the board:
/// 500ms, symmetric ease).
class GrowLine extends StatelessWidget {
  const GrowLine({
    super.key,
    required this.play,
    this.delay = Duration.zero,
    this.axis = Axis.horizontal,
    this.color = AppColors.ink,
  });

  final bool play;
  final Duration delay;
  final Axis axis;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final horizontal = axis == Axis.horizontal;
    return Entrance(
      play: play,
      delay: delay,
      duration: const Duration(milliseconds: 500),
      curve: AppMotion.inOut,
      builder: (context, t, child) => Transform(
        alignment: horizontal ? Alignment.centerLeft : Alignment.topCenter,
        transform: horizontal ? Matrix4.diagonal3Values(t, 1, 1) : Matrix4.diagonal3Values(1, t, 1),
        child: child,
      ),
      child: ColoredBox(color: color, child: const SizedBox.expand()),
    );
  }
}

/// A line between two boxes: it draws itself, shows a small label next to it
/// and can carry a travelling dot ([packet], 0 at the start and 1 at the end).
/// Horizontal connectors take their width from the parent; vertical ones are
/// [length] tall.
class Connector extends StatelessWidget {
  const Connector({
    super.key,
    required this.axis,
    required this.play,
    this.delay = Duration.zero,
    this.label,
    this.packet,
    this.packetColor = AppColors.indigo,
    this.length = 56,
  });

  final Axis axis;
  final bool play;
  final Duration delay;
  final String? label;
  final Animation<double>? packet;
  final Color packetColor;
  final double length;

  static const double _dot = 10;

  Widget _dotWidget() => DecoratedBox(
    decoration: BoxDecoration(color: packetColor, shape: BoxShape.circle),
    child: const SizedBox.square(dimension: _dot),
  );

  Widget _label(String text) => Entrance(
    play: play,
    delay: delay,
    duration: const Duration(milliseconds: 500),
    builder: (context, t, child) => Opacity(opacity: t.clamp(0.0, 1.0), child: child),
    child: Text(text, softWrap: false, style: AppText.mono(11, color: AppColors.ink)),
  );

  @override
  Widget build(BuildContext context) {
    final label = this.label;
    final packet = this.packet;
    if (axis == Axis.horizontal) {
      return SizedBox(
        height: 2,
        child: LayoutBuilder(
          builder: (context, constraints) => Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: GrowLine(play: play, delay: delay),
              ),
              if (label != null && label.isNotEmpty)
                Positioned(left: -24, right: -24, top: -22, child: Center(child: _label(label))),
              if (packet != null)
                AnimatedBuilder(
                  animation: packet,
                  builder: (context, _) => Positioned(
                    left: packet.value * math.max(0, constraints.maxWidth - _dot),
                    top: -4,
                    child: _dotWidget(),
                  ),
                ),
            ],
          ),
        ),
      );
    }
    return SizedBox(
      width: 2,
      height: length,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: GrowLine(play: play, delay: delay, axis: Axis.vertical),
          ),
          if (label != null && label.isNotEmpty)
            Positioned(left: 14, top: 0, bottom: 0, child: Center(child: _label(label))),
          if (packet != null)
            AnimatedBuilder(
              animation: packet,
              builder: (context, _) =>
                  Positioned(left: -4, top: packet.value * math.max(0, length - _dot), child: _dotWidget()),
            ),
        ],
      ),
    );
  }
}

/// A 1.5px dashed pill outline around [child] (the "Auth beside the API" note).
class DashedPill extends StatelessWidget {
  const DashedPill({super.key, required this.child, this.color = AppColors.ink});

  final Widget child;
  final Color color;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: _DashedPillPainter(color),
    child: Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10), child: child),
  );
}

class _DashedPillPainter extends CustomPainter {
  _DashedPillPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 1.5;
    final rect = Rect.fromLTWH(stroke / 2, stroke / 2, size.width - stroke, size.height - stroke);
    final path = Path()..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(rect.height / 2)));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 8) {
        canvas.drawPath(metric.extractPath(d, math.min(d + 5, metric.length)), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedPillPainter old) => old.color != color;
}
