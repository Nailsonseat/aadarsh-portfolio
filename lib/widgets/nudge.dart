import 'package:flutter/widgets.dart';

import '../theme/app_motion.dart';

/// Slides [child] by [offset] logical pixels while [active] is true. Used for
/// hover lifts (`Offset(0, -3)`) and arrows that step forward (`Offset(6, 0)`).
class Nudge extends StatelessWidget {
  const Nudge({
    super.key,
    required this.active,
    required this.offset,
    required this.child,
    this.curve = AppMotion.spring,
    this.duration = AppMotion.hover,
  });

  final bool active;
  final Offset offset;
  final Curve curve;
  final Duration duration;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: active ? 1 : 0),
      duration: AppMotion.reduced(context) ? Duration.zero : duration,
      curve: curve,
      builder: (context, t, child) => Transform.translate(offset: offset * t, child: child),
      child: child,
    );
  }
}
