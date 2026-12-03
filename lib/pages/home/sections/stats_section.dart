import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:portfolio_website/all_projects.dart';
import 'package:portfolio_website/pages/home/home_content.dart';
import 'package:portfolio_website/theme/app_colors.dart';
import 'package:portfolio_website/theme/app_motion.dart';
import 'package:portfolio_website/theme/app_text.dart';
import 'package:portfolio_website/widgets/auto_fit_grid.dart';
import 'package:portfolio_website/widgets/entrance.dart';
import 'package:portfolio_website/widgets/page_wrap.dart';
import 'package:portfolio_website/widgets/shapes.dart';

/// Four number cards, each a soft wash with one shape peeking in a corner.
class StatsSection extends StatelessWidget {
  const StatsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final stats = [
      _Stat('${projects.length}', 'projects documented', AppColors.butter, AppColors.coral, ShapeKind.circle),
      _Stat(
        HomeContent.hackathonCount,
        'hackathons and competitions',
        AppColors.sky,
        const Color(0xFF4075E6),
        ShapeKind.tile,
      ),
      _Stat(HomeContent.yearsCoding, 'years writing code', AppColors.aqua, AppColors.mint, ShapeKind.quarter),
      _Stat('1', 'startup co-founded', AppColors.blush, const Color(0xFFFE7866), ShapeKind.circle),
    ];
    return Semantics(
      container: true,
      label: 'Numbers',
      child: PageWrap(
        padding: const EdgeInsets.only(bottom: 64),
        child: AutoFitGrid(
          minCellWidth: 220,
          gap: 16,
          children: [
            for (var i = 0; i < stats.length; i++)
              Reveal(
                delay: Duration(milliseconds: 60 * i),
                child: _StatCard(stat: stats[i]),
              ),
          ],
        ),
      ),
    );
  }
}

class _Stat {
  const _Stat(this.big, this.label, this.background, this.shapeColor, this.shape);

  final String big;
  final String label;
  final Color background;
  final Color shapeColor;
  final ShapeKind shape;
}

/// One number card. On hover (design/02-pages/Home, ".stat"): the card lifts
/// 6px, the corner shape grows 2.1x, turns a quarter and its corners settle at
/// 26, a second shape rises from below, the number grows a little and the label
/// nudges right and darkens. Nothing here is interactive, so it is a plain
/// pointer hover. Reduced motion jumps to the end state.
class _StatCard extends StatefulWidget {
  const _StatCard({required this.stat});

  final _Stat stat;

  @override
  State<_StatCard> createState() => _StatCardState();
}

class _StatCardState extends State<_StatCard> {
  static const double _shapeSize = 72;
  static const double _hoverRadius = 26;

  bool _hovered = false;

  /// The corner shape's corners at rest.
  BorderRadius get _restRadius => switch (widget.stat.shape) {
    ShapeKind.circle => BorderRadius.circular(_shapeSize / 2),
    ShapeKind.quarter => const BorderRadius.only(topLeft: Radius.circular(_shapeSize)),
    _ => BorderRadius.circular(18),
  };

  /// Animates 0 to 1 and back with [curve] over [duration] as the pointer
  /// comes and goes; [delay] holds the start back inside that time.
  Widget _tween({
    required Duration duration,
    required Curve curve,
    Duration delay = Duration.zero,
    required Widget Function(double t) builder,
  }) {
    final reduced = AppMotion.reduced(context);
    final total = duration + delay;
    final curved = delay == Duration.zero
        ? curve
        : Interval(delay.inMilliseconds / total.inMilliseconds, 1, curve: curve);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: _hovered ? 1 : 0),
      duration: reduced ? Duration.zero : total,
      curve: curved,
      builder: (context, t, _) => builder(t),
    );
  }

  @override
  Widget build(BuildContext context) {
    final stat = widget.stat;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: _tween(
        duration: const Duration(milliseconds: 300),
        curve: AppMotion.expo,
        builder: (lift) => Transform.translate(
          offset: Offset(0, -6 * lift),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: ColoredBox(
              color: stat.background,
              child: Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  Positioned(
                    right: -18,
                    top: -18,
                    child: ExcludeSemantics(
                      child: _tween(
                        duration: const Duration(milliseconds: 600),
                        curve: AppMotion.spring,
                        builder: (t) => Transform.rotate(
                          angle: t * math.pi / 2,
                          child: Transform.scale(
                            scale: 1 + 1.1 * t,
                            child: SizedBox.square(
                              dimension: _shapeSize,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: stat.shapeColor,
                                  // The spring overshoots; corners never get tighter than the target.
                                  borderRadius: BorderRadius.lerp(
                                    _restRadius,
                                    BorderRadius.circular(_hoverRadius),
                                    t.clamp(0.0, 1.0),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 28,
                    bottom: -30,
                    child: ExcludeSemantics(
                      // Fades in over 200ms while it rises over 600ms.
                      child: TweenAnimationBuilder<double>(
                        tween: Tween<double>(end: _hovered ? .45 : 0),
                        duration: AppMotion.reduced(context) ? Duration.zero : const Duration(milliseconds: 200),
                        curve: Curves.ease,
                        builder: (context, opacity, child) => Opacity(opacity: opacity, child: child),
                        child: _tween(
                          duration: const Duration(milliseconds: 600),
                          delay: const Duration(milliseconds: 60),
                          curve: AppMotion.spring,
                          builder: (t) => Transform.translate(
                            offset: Offset(0, -40 * t),
                            child: Transform.rotate(
                              angle: -18 * math.pi / 180 * t,
                              child: SizedBox.square(
                                dimension: 44,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: stat.shapeColor,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(26),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _tween(
                          duration: const Duration(milliseconds: 450),
                          curve: AppMotion.spring,
                          builder: (t) => Transform.translate(
                            offset: Offset(0, -2 * t),
                            child: Transform.scale(
                              scale: 1 + .08 * t,
                              alignment: Alignment.bottomLeft,
                              child: Text(stat.big, style: AppText.display(60)),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        _tween(
                          duration: const Duration(milliseconds: 300),
                          curve: AppMotion.expo,
                          builder: (t) => Transform.translate(
                            offset: Offset(4 * t, 0),
                            child: Text(
                              stat.label,
                              style: AppText.body(
                                15,
                                height: 1.3,
                                color: Color.lerp(AppColors.ink2, AppColors.ink, t)!,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
