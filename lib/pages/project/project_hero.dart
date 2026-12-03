import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../all_projects.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_text.dart';
import '../../utils/open_url.dart';
import '../../widgets/auto_fit_grid.dart';
import '../../widgets/buttons.dart';
import '../../widgets/entrance.dart';
import '../../widgets/nudge.dart';
import '../../widgets/page_wrap.dart';
import '../../widgets/pressable.dart';
import '../../widgets/shapes.dart';

/// Splits a project name into at most two lines for the big title, at the
/// space nearest the middle: "Smart India" / "Hackathon 2023". Short names and
/// single words stay on one line.
List<String> splitTitle(String title) {
  if (title.length <= 14 || !title.contains(' ')) return [title];
  final middle = title.length / 2;
  var best = -1;
  for (var i = 0; i < title.length; i++) {
    if (title[i] != ' ') continue;
    if (best < 0 || (i - middle).abs() < (best - middle).abs()) best = i;
  }
  return [title.substring(0, best), title.substring(best + 1)];
}

/// The coloured top of a project page: the project's soft colour floods in
/// from the lower left, shapes drop in, and the title, summary and facts rise.
class ProjectHero extends StatelessWidget {
  const ProjectHero({super.key, required this.project, required this.onBack});

  final Project project;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final viewport = MediaQuery.sizeOf(context).width;
    final strong = project.foregroundShapeColor;
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(40)),
      child: Entrance(
        duration: const Duration(milliseconds: 700),
        curve: AppMotion.inOut,
        builder: (context, t, child) => ClipPath(clipper: _FloodClipper(t), child: child),
        child: ColoredBox(
          color: project.backgroundShapeColor,
          child: Stack(
            children: [
              Positioned.fill(
                child: ExcludeSemantics(
                  child: Opacity(
                    opacity: viewport < 900 ? .35 : 1,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned(
                          right: -80,
                          top: -60,
                          child: Entrance.drop(
                            delay: const Duration(milliseconds: 300),
                            child: ShapeBlock(kind: ShapeKind.circle, color: strong, width: 360),
                          ),
                        ),
                        Positioned(
                          right: 260,
                          top: 200,
                          child: Entrance.drop(
                            delay: const Duration(milliseconds: 380),
                            child: Opacity(
                              opacity: .7,
                              child: const ShapeBlock(kind: ShapeKind.quarter, color: AppColors.white, width: 140),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 120,
                          bottom: -40,
                          child: Entrance.drop(
                            delay: const Duration(milliseconds: 460),
                            child: Opacity(
                              opacity: .55,
                              child: ShapeBlock(kind: ShapeKind.half, color: strong, width: 220),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _TopBar(project: project, onBack: onBack),
                  _Header(project: project, viewport: viewport),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A circle that grows from 20% across and 80% down until it covers the
/// whole box (`clip-path: circle(150% at 20% 80%)`).
class _FloodClipper extends CustomClipper<Path> {
  const _FloodClipper(this.t);

  final double t;

  @override
  Path getClip(Size size) {
    if (t >= 1) return Path()..addRect(Offset.zero & size);
    final radius = t * 1.06 * math.sqrt(size.width * size.width + size.height * size.height);
    return Path()..addOval(Rect.fromCircle(center: Offset(size.width * .2, size.height * .8), radius: radius));
  }

  @override
  bool shouldReclip(_FloodClipper oldClipper) => oldClipper.t != t;
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.project, required this.onBack});

  final Project project;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final source = project.source;
    return PageWrap(
      child: SizedBox(
        height: 84,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Pressable(
              onTap: onBack,
              isLink: true,
              semanticLabel: 'All work',
              focusRadius: BorderRadius.circular(10),
              builder: (context, hovered) => SizedBox(
                height: 46,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Nudge(
                      active: hovered,
                      offset: const Offset(-5, 0),
                      child: const ExcludeSemantics(
                        child: SizedBox.square(dimension: 18, child: CustomPaint(painter: _BackChevronPainter())),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text('All work', style: AppText.body(16, color: AppColors.ink, weight: 600, height: 1)),
                  ],
                ),
              ),
            ),
            Text(
              '${project.number.toString().padLeft(2, '0')} / ${projects.length}',
              style: AppText.mono(13, color: AppColors.ink),
            ),
            if (source.isNotEmpty) InkButton(label: 'Source ↗', height: 46, onTap: () => openUrl(source)),
          ],
        ),
      ),
    );
  }
}

class _BackChevronPainter extends CustomPainter {
  const _BackChevronPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    final paint = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2 * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
      Path()
        ..moveTo(15 * s, 6 * s)
        ..lineTo(9 * s, 12 * s)
        ..lineTo(15 * s, 18 * s),
      paint,
    );
  }

  @override
  bool shouldRepaint(_BackChevronPainter oldDelegate) => false;
}

class _Header extends StatelessWidget {
  const _Header({required this.project, required this.viewport});

  final Project project;
  final double viewport;

  @override
  Widget build(BuildContext context) {
    final kind = project.kinds.first;
    final lines = splitTitle(project.displayName);
    final titleSize = (viewport * .076).clamp(48, 112).toDouble();
    return PageWrap(
      padding: const EdgeInsets.only(top: 56, bottom: 64),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Entrance.rise(
            delay: const Duration(milliseconds: 500),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CategoryGlyph(kind: kind.glyph, color: AppColors.ink),
                const SizedBox(width: 8),
                Text(project.kindLabel, style: AppText.mono(14, color: AppColors.ink)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Semantics(
              header: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (i, line) in lines.indexed)
                    // The line-up clips to the line box, which at .95 cuts the tail of
                    // a g or y: pad the box below the text and take the padding back
                    // out of the layout height.
                    Align(
                      alignment: Alignment.topLeft,
                      heightFactor: .95 / (.95 + .25),
                      child: Entrance.lineUp(
                        delay: Duration(milliseconds: 560 + 80 * i),
                        child: Padding(
                          padding: EdgeInsets.only(bottom: titleSize * .25),
                          child: Text(line, style: AppText.display(titleSize, height: .95)),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Entrance.rise(
            delay: const Duration(milliseconds: 760),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Text(
                project.tagLine,
                style: AppText.body((viewport * .015).clamp(17, 20).toDouble(), color: AppColors.ink),
              ),
            ),
          ),
          const SizedBox(height: 36),
          Entrance.rise(
            delay: const Duration(milliseconds: 840),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1000),
              child: AutoFitGrid(
                minCellWidth: 170,
                gap: 10,
                fill: true,
                children: [for (final fact in project.heroFacts) _Fact(fact: fact)],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.fact});

  final ProjectFact fact;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    child: DecoratedBox(
      decoration: BoxDecoration(color: const Color(0xB8FFFFFF), borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(fact.label, style: AppText.mono(12, color: AppColors.ink2)),
            const SizedBox(height: 4),
            Text(fact.value, style: AppText.body(16, color: AppColors.ink, weight: 600, height: 1.4)),
          ],
        ),
      ),
    ),
  );
}
