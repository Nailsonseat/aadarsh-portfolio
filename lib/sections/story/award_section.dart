import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_text.dart';
import '../../widgets/entrance.dart';
import '../project_section.dart';
import '../text_markup.dart';
import 'story_motion.dart';

/// Award (board 11): a result worth celebrating, shown once near the top or in
/// the results. A medal swings in, a shine sweeps across it twice, then the
/// words rise. The card is a light tint of the project's soft colour and the
/// medal is its strong colour. One block of reading width.
///
/// ```dart
/// AwardSection(
///   rank: '1st',
///   event: 'Smart India Hackathon 2023 | internal round',
///   headline: 'First place, 78.33 points',
///   detail: 'Team 404 Founders | I gave the presentation',
/// )
/// ```
class AwardSection extends ProjectSection {
  const AwardSection({super.title, required this.rank, required this.headline, this.event, this.detail});

  /// What is printed on the medal: "1st", "Top 10", "Winner". A long one
  /// shrinks to fit.
  final String rank;

  /// The result in a line ("First place, 78.33 points").
  final String headline;

  /// Small line above the headline: the event and round.
  final String? event;

  /// Line below the headline: the team and your part. Can carry inline
  /// markup, see [parseInline].
  final String? detail;

  @override
  String get kind => 'award';

  @override
  List<SectionBlock> blocks(BuildContext context) => [SectionBlock(_Award(section: this))];
}

class _Award extends StatelessWidget {
  const _Award({required this.section});

  final AwardSection section;

  @override
  Widget build(BuildContext context) {
    final palette = ProjectColors.of(context);
    final event = section.event;
    final detail = section.detail;
    return VisibleOnce(
      builder: (context, visible) => Semantics(
        container: true,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: ColoredBox(
            // A light tint of the project's soft colour, like the board's pale green.
            color: Color.alphaBlend(palette.soft.withValues(alpha: .2), AppColors.white),
            child: Stack(
              children: [
                Positioned(
                  right: -60,
                  top: -60,
                  child: ExcludeSemantics(
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: palette.soft, shape: BoxShape.circle),
                      child: const SizedBox.square(dimension: 220),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Wrap(
                    spacing: 28,
                    runSpacing: 20,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _Medal(rank: section.rank, palette: palette, visible: visible),
                      riseIn(
                        visible,
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (event != null) ...[
                              Text(event, style: AppText.mono(13, color: AppColors.ink)),
                              const SizedBox(height: 6),
                            ],
                            Text(section.headline, style: AppText.display(40)),
                            if (detail != null) ...[
                              const SizedBox(height: 6),
                              RichProse(detail, style: AppText.body(15, height: 1.5)),
                            ],
                          ],
                        ),
                        delay: const Duration(milliseconds: 400),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The medal: swings in with a spring, then a pale band sweeps across it
/// twice. Under reduced motion it is simply there.
class _Medal extends StatefulWidget {
  const _Medal({required this.rank, required this.palette, required this.visible});

  final String rank;
  final ProjectPalette palette;
  final bool visible;

  @override
  State<_Medal> createState() => _MedalState();
}

class _MedalState extends State<_Medal> with SingleTickerProviderStateMixin {
  static const int _totalMs = 4200;
  static const double _size = 120;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: _totalMs),
  );
  bool _started = false;

  static Animation<double> _span(Animation<double> parent, int from, int to, Curve curve) => CurvedAnimation(
    parent: parent,
    curve: Interval(from / _totalMs, to / _totalMs, curve: curve),
  );

  late final Animation<double> _swing = _span(_controller, 0, 1200, AppMotion.spring);
  late final Animation<double> _shineOne = _span(_controller, 1400, 2100, Curves.easeInOut);
  late final Animation<double> _shineTwo = _span(_controller, 3000, 3700, Curves.easeInOut);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduced(context)) {
      _started = true;
      _controller.value = 1;
    } else {
      _maybeStart();
    }
  }

  @override
  void didUpdateWidget(_Medal oldWidget) {
    super.didUpdateWidget(oldWidget);
    _maybeStart();
  }

  void _maybeStart() {
    if (_started || !widget.visible) return;
    _started = true;
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.palette;
    final reduced = AppMotion.reduced(context);
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final s = reduced || _controller.isCompleted ? 1.0 : _swing.value;
        // Band position along the medal: -50 is off the left edge, 150 off the right.
        final sweeping = !reduced && _controller.value > 0 && !_controller.isCompleted;
        final one = _shineOne.value;
        final two = _shineTwo.value;
        final shineActive = sweeping && ((one > 0 && one < 1) || (two > 0 && two < 1));
        final shineT = one > 0 && one < 1 ? one : two;
        return Opacity(
          opacity: s.clamp(0.0, 1.0),
          child: Transform.rotate(
            angle: -25 * math.pi / 180 * (1 - s),
            child: Transform.scale(
              scale: .6 + .4 * s,
              child: SizedBox.square(
                dimension: _size,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: palette.strong,
                    shape: BoxShape.circle,
                    border: Border.all(color: palette.soft, width: 10),
                  ),
                  child: ClipOval(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // A long rank ("Top 10", "Finalist") shrinks to fit the medal.
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 22),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(widget.rank, style: AppText.display(40, color: palette.onStrong, height: 1)),
                          ),
                        ),
                        if (shineActive)
                          Positioned(
                            left: -50 + 200 * shineT,
                            top: -20,
                            bottom: -20,
                            width: 30,
                            child: Transform.rotate(
                              angle: 20 * math.pi / 180,
                              child: const ColoredBox(color: Color(0x73FFFFFF)),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
