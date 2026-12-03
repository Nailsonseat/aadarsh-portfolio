import 'package:flutter/widgets.dart';
import 'package:portfolio_website/pages/home/home_content.dart';
import 'package:portfolio_website/theme/app_colors.dart';
import 'package:portfolio_website/theme/app_motion.dart';
import 'package:portfolio_website/theme/app_text.dart';
import 'package:portfolio_website/widgets/page_wrap.dart';
import 'package:portfolio_website/widgets/pressable.dart';

/// A strip of technology pills drifting left, 45 seconds a lap. It pauses
/// while hovered and has an explicit pause button; with reduced motion it
/// stands still.
class TechMarquee extends StatefulWidget {
  const TechMarquee({super.key});

  @override
  State<TechMarquee> createState() => _TechMarqueeState();
}

class _TechMarqueeState extends State<TechMarquee> with SingleTickerProviderStateMixin {
  late final AnimationController _lap = AnimationController(vsync: this, duration: const Duration(seconds: 45));
  bool _hovered = false;
  bool _stopped = false;
  bool _reduced = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = AppMotion.reduced(context);
    _sync();
  }

  /// Runs the lap unless something wants it still.
  void _sync() {
    if (_reduced || _hovered || _stopped) {
      _lap.stop();
    } else if (!_lap.isAnimating) {
      _lap.repeat();
    }
  }

  @override
  void dispose() {
    _lap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pills = [
      for (var i = 0; i < HomeContent.tech.length; i++)
        _TechPill(name: HomeContent.tech[i].$1, color: HomeContent.tech[i].$2, round: i.isEven),
    ];
    return Semantics(
      container: true,
      label: 'Tech I use',
      child: Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 96),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MouseRegion(
              onEnter: (_) {
                _hovered = true;
                _sync();
              },
              onExit: (_) {
                _hovered = false;
                _sync();
              },
              child: ClipRect(
                child: SizedBox(
                  height: 56,
                  // Wider than the screen: the track is two identical laps and
                  // shifts by exactly one of them, so the loop has no seam.
                  child: OverflowBox(
                    alignment: Alignment.topLeft,
                    minWidth: 0,
                    maxWidth: double.infinity,
                    child: AnimatedBuilder(
                      animation: _lap,
                      builder: (context, child) =>
                          FractionalTranslation(translation: Offset(-.5 * _lap.value, 0), child: child),
                      child: ExcludeSemantics(
                        child: Row(mainAxisSize: MainAxisSize.min, children: [...pills, ...pills]),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (!_reduced)
              PageWrap(
                padding: const EdgeInsets.only(top: 14),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: _PauseButton(
                    stopped: _stopped,
                    onTap: () {
                      setState(() => _stopped = !_stopped);
                      _sync();
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TechPill extends StatelessWidget {
  const _TechPill({required this.name, required this.color, required this.round});

  final String name;
  final Color color;
  final bool round;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.symmetric(horizontal: 22),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(round ? 999 : 3)),
          ),
          const SizedBox(width: 10),
          Text(name, softWrap: false, style: AppText.display(24, height: 1)),
        ],
      ),
    );
  }
}

class _PauseButton extends StatelessWidget {
  const _PauseButton({required this.stopped, required this.onTap});

  final bool stopped;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = stopped ? 'Play strip' : 'Pause strip';
    return Pressable(
      onTap: onTap,
      semanticLabel: label,
      builder: (context, hovered) => Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: AppColors.dashed),
          color: hovered ? AppColors.white : const Color(0x00FFFFFF),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomPaint(
              size: const Size.square(14),
              painter: _PlayPausePainter(playing: !stopped),
            ),
            const SizedBox(width: 8),
            Text(label, style: AppText.body(14, weight: 500, height: 1)),
          ],
        ),
      ),
    );
  }
}

class _PlayPausePainter extends CustomPainter {
  _PlayPausePainter({required this.playing});

  final bool playing;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    final paint = Paint()
      ..color = AppColors.ink2
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2 * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    // The icon shows the action: bars while playing (pause), triangle while stopped (play).
    final path = playing
        ? (Path()
            ..moveTo(8 * s, 5 * s)
            ..lineTo(8 * s, 19 * s)
            ..moveTo(16 * s, 5 * s)
            ..lineTo(16 * s, 19 * s))
        : (Path()
            ..moveTo(7 * s, 4 * s)
            ..lineTo(20 * s, 12 * s)
            ..lineTo(7 * s, 20 * s)
            ..close());
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_PlayPausePainter old) => old.playing != playing;
}
