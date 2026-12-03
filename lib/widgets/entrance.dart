import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../theme/app_motion.dart';

/// Builds one frame of an [Entrance]. [t] is the curved progress: 0 before
/// the entrance starts, 1 when it is done, and it may overshoot 1 (and dip
/// below 0) with [AppMotion.spring].
typedef EntranceBuilder = Widget Function(BuildContext context, double t, Widget child);

/// Plays a one-shot animation on [child] after [delay], like a CSS
/// `animation: ... backwards` with a delay: until it starts the child sits in
/// its starting state, and afterwards it stays in its final state.
///
/// The presets cover the motion spec: [Entrance.rise], [Entrance.lineUp],
/// [Entrance.drop] and [Entrance.pop]. With reduced motion the child is shown
/// in its final state straight away.
class Entrance extends StatefulWidget {
  const Entrance({
    super.key,
    required this.builder,
    required this.child,
    this.delay = Duration.zero,
    this.duration = AppMotion.reveal,
    this.curve = AppMotion.expo,
    this.play = true,
  });

  /// Fade in while rising 20px.
  factory Entrance.rise({
    Key? key,
    Duration delay = Duration.zero,
    Duration duration = AppMotion.reveal,
    double distance = 20,
    bool play = true,
    required Widget child,
  }) => Entrance(
    key: key,
    delay: delay,
    duration: duration,
    play: play,
    builder: (context, t, child) => _fade(t, Transform.translate(offset: Offset(0, distance * (1 - t)), child: child)),
    child: child,
  );

  /// Slide up from behind a mask (a line of a headline).
  factory Entrance.lineUp({
    Key? key,
    Duration delay = Duration.zero,
    Duration duration = const Duration(milliseconds: 800),
    double bottomPadding = 6,
    required Widget child,
  }) => Entrance(
    key: key,
    delay: delay,
    duration: duration,
    builder: (context, t, child) => ClipRect(
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomPadding),
        child: FractionalTranslation(translation: Offset(0, 1.1 * (1 - t)), child: child),
      ),
    ),
    child: child,
  );

  /// Fall in from above while untwisting, and bounce on landing.
  factory Entrance.drop({Key? key, Duration delay = Duration.zero, required Widget child}) => Entrance(
    key: key,
    delay: delay,
    duration: AppMotion.hero,
    curve: AppMotion.spring,
    builder: (context, t, child) => _fade(
      t,
      Transform.translate(
        offset: Offset(0, -220 * (1 - t)),
        child: Transform.rotate(angle: -50 * math.pi / 180 * (1 - t), child: child),
      ),
    ),
    child: child,
  );

  /// Scale up from 40% with a bounce.
  factory Entrance.pop({
    Key? key,
    Duration delay = Duration.zero,
    Duration duration = AppMotion.reveal,
    required Widget child,
  }) => Entrance(
    key: key,
    delay: delay,
    duration: duration,
    curve: AppMotion.spring,
    builder: (context, t, child) => _fade(t, Transform.scale(scale: .4 + .6 * t, child: child)),
    child: child,
  );

  static Widget _fade(double t, Widget child) => Opacity(opacity: t.clamp(0.0, 1.0), child: child);

  final EntranceBuilder builder;
  final Widget child;
  final Duration delay;
  final Duration duration;
  final Curve curve;

  /// Starts the entrance when it becomes true (for scroll reveals).
  final bool play;

  @override
  State<Entrance> createState() => _EntranceState();
}

class _EntranceState extends State<Entrance> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: widget.duration);
  Timer? _delayTimer;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduced(context)) {
      _delayTimer?.cancel();
      _started = true;
      _controller.value = 1;
    } else if (widget.play) {
      _start();
    }
  }

  @override
  void didUpdateWidget(Entrance oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.play && !oldWidget.play) _start();
  }

  void _start() {
    if (_started) return;
    _started = true;
    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      _delayTimer = Timer(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final t = _controller.isCompleted ? 1.0 : widget.curve.transform(_controller.value);
        return widget.builder(context, t, child!);
      },
    );
  }
}

/// Tells its [builder] whether the area has been at least 15% inside the
/// viewport yet, or at least [minVisibleHeight] pixels of it, so that a block
/// several screens tall still reveals. Once true it stays true.
class VisibleOnce extends StatefulWidget {
  const VisibleOnce({super.key, required this.builder});

  final Widget Function(BuildContext context, bool visible) builder;

  static const double minVisibleHeight = 240;

  @override
  State<VisibleOnce> createState() => _VisibleOnceState();
}

class _VisibleOnceState extends State<VisibleOnce> {
  final Key _detectorKey = UniqueKey();
  bool _visible = false;

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: _detectorKey,
      onVisibilityChanged: (info) {
        final enough = info.visibleFraction >= .15 || info.visibleBounds.height >= VisibleOnce.minVisibleHeight;
        if (!_visible && enough && mounted) setState(() => _visible = true);
      },
      child: widget.builder(context, _visible),
    );
  }
}

/// Reveals [child] with [Entrance.rise] the first time it is at least 15%
/// inside the viewport.
class Reveal extends StatelessWidget {
  const Reveal({super.key, this.delay = Duration.zero, required this.child});

  final Duration delay;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return VisibleOnce(
      builder: (context, visible) => Entrance.rise(delay: delay, play: visible, child: child),
    );
  }
}
