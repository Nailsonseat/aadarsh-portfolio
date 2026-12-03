import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:logger/logger.dart';
import 'package:material_ui/material_ui.dart';
import 'package:portfolio_website/all_projects.dart';
import 'package:portfolio_website/data/visitor_repository.dart';
import 'package:portfolio_website/theme/app_colors.dart';
import 'package:portfolio_website/theme/app_motion.dart';
import 'package:portfolio_website/theme/app_text.dart';
import 'package:portfolio_website/widgets/entrance.dart';
import 'package:portfolio_website/widgets/shapes.dart';

/// The intro loader (design/02-pages/Intro): every project deals a chip onto
/// a stack, the stack is tossed away and the name rises with four shapes
/// dropping in beside it. Then the visit is counted and the page moves on to
/// Home.
///
/// Timeline, in milliseconds from the start:
///  * 0-840: the chips deal onto the stack, 40 apart; the counter ticks up.
///  * 1000: the stack tosses away and the counter fades out.
///  * 1100/1180: "Hi, I'm" and "Aadarsh." rise; 1150: the caption.
///  * 1150-1390: the shapes drop and bounce, 80 apart.
class IntroPage extends StatefulWidget {
  const IntroPage({super.key, this.hold = const Duration(milliseconds: 700)});

  /// How long the finished scene stays before moving on to Home.
  final Duration hold;

  /// When the last shape has landed.
  static const Duration sceneLength = Duration(milliseconds: 1390 + 900);

  /// Per-chip spacing while dealing.
  static const Duration _chipStep = Duration(milliseconds: 40);

  @override
  State<IntroPage> createState() => _IntroPageState();
}

class _IntroPageState extends State<IntroPage> {
  Timer? _timer;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // With reduced motion the finished scene is shown at once; keep it long
    // enough to read before moving on.
    final wait = AppMotion.reduced(context)
        ? widget.hold + const Duration(milliseconds: 600)
        : IntroPage.sceneLength + widget.hold;
    _timer = Timer(wait, _finish);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _finish() {
    if (!mounted) return;
    // The visit is counted once the intro is over, without making the visitor
    // wait for the counter service or fail when it is down.
    unawaited(
      context.read<VisitorRepository>().recordVisitIfNew().then<void>((_) {}).catchError((Object error) {
        Logger().w('Error incrementing visitor count: $error');
      }),
    );
    // Replace, not go: Back from Home must leave the site, not replay the intro.
    context.replace('/home');
  }

  @override
  Widget build(BuildContext context) {
    final reduced = AppMotion.reduced(context);
    final width = MediaQuery.sizeOf(context).width;
    final padding = math.min(96.0, math.max(24.0, width * .075));

    return Scaffold(
      backgroundColor: AppColors.paper,
      body: DefaultTextStyle(
        style: AppText.body(16),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1280),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: padding),
                  child: const _Hero(),
                ),
              ),
            ),
            if (!reduced) ...[const _ChipStack(), const _Counter()],
          ],
        ),
      ),
    );
  }
}

/// "Hi, I'm Aadarsh." with the caption and the four dropping shapes.
class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final headline = AppText.display(math.min(84, math.max(52, width * .066)), height: 1.02);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Entrance.rise(
                delay: const Duration(milliseconds: 1150),
                distance: 16,
                child: Text('Co-founder and lead engineer, Edventures', style: AppText.mono(14)),
              ),
              const SizedBox(height: 20),
              Semantics(
                header: true,
                label: "Hi, I'm Aadarsh.",
                excludeSemantics: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Entrance.lineUp(
                      delay: const Duration(milliseconds: 1100),
                      bottomPadding: 0,
                      child: Text("Hi, I'm", style: headline),
                    ),
                    Entrance.lineUp(
                      delay: const Duration(milliseconds: 1180),
                      bottomPadding: 0,
                      child: Text('Aadarsh.', style: headline),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (width >= 760) const _DroppingShapes(),
      ],
    );
  }
}

class _DroppingShapes extends StatelessWidget {
  const _DroppingShapes();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: 420,
        height: 440,
        child: Stack(
          children: [
            Positioned(
              left: 60,
              top: 70,
              child: Entrance.drop(
                delay: const Duration(milliseconds: 1150),
                child: const ShapeBlock(kind: ShapeKind.circle, color: AppColors.lilac, width: 300),
              ),
            ),
            Positioned(
              left: 0,
              top: 10,
              child: Entrance.drop(
                delay: const Duration(milliseconds: 1230),
                child: const ShapeBlock(kind: ShapeKind.quarter, color: AppColors.coral, width: 120),
              ),
            ),
            Positioned(
              right: 0,
              top: 40,
              child: Entrance.drop(
                delay: const Duration(milliseconds: 1310),
                child: Transform.rotate(
                  angle: 12 * math.pi / 180,
                  child: const ShapeBlock(kind: ShapeKind.tile, color: AppColors.indigo, width: 96, tileRadius: 26),
                ),
              ),
            ),
            Positioned(
              left: 150,
              bottom: 10,
              child: Entrance.drop(
                delay: const Duration(milliseconds: 1390),
                child: const ShapeBlock(kind: ShapeKind.half, color: AppColors.amber, width: 180, height: 90),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The 21 project chips dealt onto one stack in the middle of the screen, then
/// tossed away.
class _ChipStack extends StatelessWidget {
  const _ChipStack();

  /// A fixed tilt per chip so the stack looks hand-dealt, not random per run.
  static const List<double> _tilts = [-6, 4, -3, 7, -5, 2, -8, 5, -2, 6, -4, 3, -7, 1, -5, 8, -3, 4, -6, 2, 0];

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Align(
        // The stack sits 30px above the middle so the counter fits below it.
        alignment: Alignment.center,
        child: Transform.translate(
          offset: const Offset(0, -30),
          child: Entrance(
            delay: const Duration(milliseconds: 1000),
            duration: const Duration(milliseconds: 420),
            curve: AppMotion.inOut,
            builder: (context, t, child) => Opacity(
              opacity: (1 - t).clamp(0.0, 1.0),
              child: Transform.translate(
                offset: Offset(0, -40 * t),
                child: Transform.scale(
                  scale: 1 - .4 * t,
                  child: Transform.rotate(angle: -12 * math.pi / 180 * t, child: child),
                ),
              ),
            ),
            child: SizedBox(
              width: 300,
              height: 200,
              child: Stack(
                children: [
                  for (var i = 0; i < projects.length; i++)
                    Positioned.fill(
                      child: Transform.rotate(
                        angle: _tilts[i % _tilts.length] * math.pi / 180,
                        child: Entrance(
                          delay: IntroPage._chipStep * i,
                          duration: const Duration(milliseconds: 260),
                          curve: AppMotion.spring,
                          builder: (context, t, child) => Opacity(
                            opacity: t.clamp(0.0, 1.0),
                            child: Transform.translate(
                              offset: Offset(0, 60 * (1 - t)),
                              child: Transform.scale(scale: .9 + .1 * t, child: child),
                            ),
                          ),
                          child: _Chip(project: projects[i]),
                        ),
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

/// One project as a paint chip: soft wash with a strong circle, name below.
class _Chip extends StatelessWidget {
  const _Chip({required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [BoxShadow(color: AppColors.line, offset: Offset(0, 1))],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Expanded(
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                Positioned.fill(child: ColoredBox(color: project.backgroundShapeColor)),
                Positioned(
                  right: -24,
                  top: -24,
                  child: ShapeBlock(kind: ShapeKind.circle, color: project.foregroundShapeColor, width: 110),
                ),
              ],
            ),
          ),
          Container(
            height: 54,
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Text(project.chipTitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.display(15)),
          ),
        ],
      ),
    );
  }
}

/// "12 / 21 projects", ticking up while the chips deal, gone when the stack
/// is tossed.
class _Counter extends StatelessWidget {
  const _Counter();

  @override
  Widget build(BuildContext context) {
    final total = projects.length;
    return ExcludeSemantics(
      child: Align(
        // 110px below the middle of the screen, measured to the counter's top
        // edge: half its 30px height is added to centre it.
        alignment: Alignment.center,
        child: Transform.translate(
          offset: const Offset(0, 125),
          child: Entrance(
            delay: const Duration(milliseconds: 1000),
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeIn,
            builder: (context, t, child) => Opacity(opacity: (1 - t).clamp(0.0, 1.0), child: child),
            child: Entrance(
              // Steps once per project, finishing at 840ms.
              duration: Duration(milliseconds: 40 * total),
              curve: Curves.linear,
              builder: (context, t, child) {
                final n = math.min(total, (t * total).floor());
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text('$n', style: AppText.display(30)),
                    const SizedBox(width: 8),
                    child,
                  ],
                );
              },
              child: Text('/ $total projects', style: AppText.mono(14)),
            ),
          ),
        ),
      ),
    );
  }
}
