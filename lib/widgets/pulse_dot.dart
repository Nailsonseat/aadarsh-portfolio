import 'package:flutter/widgets.dart';

import '../theme/app_motion.dart';

/// A small dot with a ring that pulses outwards every two seconds ("live").
class PulseDot extends StatefulWidget {
  const PulseDot({super.key, required this.color, this.size = 8});

  final Color color;
  final double size;

  @override
  State<PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<PulseDot> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: const Duration(seconds: 2));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduced(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        // 0-70%: the ring grows to 8px while fading from half opacity; then rests.
        final t = (_controller.value / .7).clamp(0.0, 1.0);
        final ring = _controller.value >= .7
            ? <BoxShadow>[]
            : [
                BoxShadow(
                  color: widget.color.withValues(alpha: .5 * (1 - t)),
                  spreadRadius: 8 * t,
                ),
              ];
        return Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(color: widget.color, shape: BoxShape.circle, boxShadow: ring),
        );
      },
    );
  }
}
