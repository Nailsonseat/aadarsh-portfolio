import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';

import '../theme/app_motion.dart';

/// A circle that turns into a rounded square while [hovered]: it rotates 90
/// degrees, grows 12% and its corners tighten from a full circle to
/// [toRadius] (the card hover in the motion spec).
class HoverMorph extends StatelessWidget {
  const HoverMorph({
    super.key,
    required this.hovered,
    required this.color,
    required this.size,
    this.toRadius = 28,
    this.opacity = 1,
  });

  final bool hovered;
  final Color color;
  final double size;
  final double toRadius;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: hovered ? 1 : 0),
      duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.reveal,
      curve: AppMotion.spring,
      builder: (context, t, _) {
        // The spring overshoots past the target; corners never get tighter than it.
        final radius = lerpDouble(size, toRadius, t)!.clamp(toRadius, size).toDouble();
        return Transform.rotate(
          angle: t * math.pi / 2,
          child: Transform.scale(
            scale: 1 + .12 * t,
            child: SizedBox(
              width: size,
              height: size,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: color.withValues(alpha: opacity),
                  borderRadius: BorderRadius.circular(radius),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
