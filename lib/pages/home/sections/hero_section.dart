import 'dart:async';

import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/widgets.dart';
import 'package:portfolio_website/all_projects.dart';
import 'package:portfolio_website/pages/home/home_content.dart';
import 'package:portfolio_website/theme/app_colors.dart';
import 'package:portfolio_website/theme/app_motion.dart';
import 'package:portfolio_website/theme/app_text.dart';
import 'package:portfolio_website/widgets/buttons.dart';
import 'package:portfolio_website/widgets/entrance.dart';
import 'package:portfolio_website/widgets/nudge.dart';
import 'package:portfolio_website/widgets/page_wrap.dart';
import 'package:portfolio_website/widgets/pressable.dart';
import 'package:portfolio_website/widgets/pulse_dot.dart';
import 'package:portfolio_website/widgets/shapes.dart';
import 'package:portfolio_website/widgets/tag_note.dart';

/// The hero: status pill, "Hi, I'm Aadarsh.", the rotating "I build ..." line,
/// two buttons, and on the right the portrait with the shape kit around it.
/// The shapes drift against the pointer.
class HeroSection extends StatefulWidget {
  const HeroSection({super.key, required this.onSeeWork, required this.onResume, required this.onOpenProject});

  final VoidCallback onSeeWork;
  final VoidCallback onResume;
  final ValueChanged<Project> onOpenProject;

  @override
  State<HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<HeroSection> {
  static const double _gap = 48;
  static const double _copyBasis = 500;
  static const double _artBasis = 440;
  static const double _artMax = 500;

  /// Pointer position over the hero, -1 to 1 on both axes.
  final ValueNotifier<Offset> _pointer = ValueNotifier(Offset.zero);
  final GlobalKey _areaKey = GlobalKey();

  @override
  void dispose() {
    _pointer.dispose();
    super.dispose();
  }

  void _onHover(PointerEvent event) {
    if (AppMotion.reduced(context)) return;
    final box = _areaKey.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final p = event.localPosition;
    _pointer.value = Offset(p.dx / box.size.width * 2 - 1, p.dy / box.size.height * 2 - 1);
  }

  @override
  Widget build(BuildContext context) {
    final viewport = MediaQuery.sizeOf(context).width;
    final showArt = viewport > 760;
    return MouseRegion(
      onHover: _onHover,
      onExit: (_) => _pointer.value = Offset.zero,
      child: KeyedSubtree(
        key: _areaKey,
        child: PageWrap(
          padding: const EdgeInsets.only(top: 48, bottom: 96),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final sideBySide = showArt && width >= _copyBasis + _gap + _artBasis;
              final copy = _Copy(onSeeWork: widget.onSeeWork, onResume: widget.onResume);
              if (sideBySide) {
                final artWidth = math.min(_artMax, _artBasis + (width - _gap - _copyBasis - _artBasis) / 2);
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(child: copy),
                    const SizedBox(width: _gap),
                    SizedBox(
                      width: artWidth,
                      child: _Art(pointer: _pointer, onOpenProject: widget.onOpenProject),
                    ),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  copy,
                  if (showArt) ...[
                    const SizedBox(height: _gap),
                    Center(
                      child: SizedBox(
                        width: math.min(_artMax, width),
                        child: _Art(pointer: _pointer, onOpenProject: widget.onOpenProject),
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Copy extends StatelessWidget {
  const _Copy({required this.onSeeWork, required this.onResume});

  final VoidCallback onSeeWork;
  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) {
    final viewport = MediaQuery.sizeOf(context).width;
    final headline = AppText.display((viewport * .08).clamp(56, 112).toDouble(), height: .95);
    final lead = (viewport * .026).clamp(24, 36).toDouble();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Entrance.rise(delay: const Duration(milliseconds: 100), child: const _StatusPill()),
        const SizedBox(height: 28),
        Semantics(
          header: true,
          label: "Hi, I'm Aadarsh. I build backends, AI systems, data pipelines and Flutter apps that ship.",
          excludeSemantics: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Entrance.lineUp(
                delay: const Duration(milliseconds: 160),
                child: Text("Hi, I'm", style: headline),
              ),
              Entrance.lineUp(
                delay: const Duration(milliseconds: 240),
                child: Text('Aadarsh.', style: headline),
              ),
              const SizedBox(height: 14),
              Entrance.rise(
                delay: const Duration(milliseconds: 420),
                child: _BuildLine(fontSize: lead),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Entrance.rise(
          delay: const Duration(milliseconds: 520),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Text(
              HomeContent.intro(projects.length),
              style: AppText.body((viewport * .014).clamp(17, 19).toDouble()),
            ),
          ),
        ),
        const SizedBox(height: 28),
        Entrance.rise(
          delay: const Duration(milliseconds: 600),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              InkButton(label: 'See the work', onTap: onSeeWork, showArrow: true),
              LineButton(label: 'Resume', onTap: onResume, showDownloadIcon: true),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(color: AppColors.sage, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const PulseDot(color: AppColors.live),
          const SizedBox(width: 10),
          Text(HomeContent.status, style: AppText.body(14, color: AppColors.ink, weight: 500, height: 1)),
        ],
      ),
    );
  }
}

/// "I build [backends] that ship." where the bracketed word is a slot that
/// scrolls through [HomeContent.heroWords], each on its own colour.
class _BuildLine extends StatefulWidget {
  const _BuildLine({required this.fontSize});

  final double fontSize;

  @override
  State<_BuildLine> createState() => _BuildLineState();
}

class _BuildLineState extends State<_BuildLine> {
  static const Duration _every = Duration(milliseconds: 2400);
  static const Duration _slide = Duration(milliseconds: 520);

  Timer? _timer;
  Timer? _snap;

  /// Index of the word in the slot. The list has the first word repeated at
  /// the end: reaching it slides to the repeat, then snaps back to 0 unseen.
  int _index = 0;
  bool _animate = true;
  bool _started = false;

  List<HeroWord> get _words => [...HomeContent.heroWords, HomeContent.heroWords.first];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started || AppMotion.reduced(context)) return;
    _started = true;
    _timer = Timer.periodic(_every, (_) {
      setState(() {
        _index++;
        _animate = true;
      });
      if (_index == _words.length - 1) {
        _snap = Timer(_slide + const Duration(milliseconds: 120), () {
          if (mounted) {
            setState(() {
              _index = 0;
              _animate = false;
            });
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _snap?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = AppText.body(
      widget.fontSize,
      color: AppColors.ink,
      weight: 600,
      height: 1.2,
      letterSpacing: -.01 * widget.fontSize,
    );
    final slotSize = widget.fontSize * .92;
    final slotHeight = slotSize * 1.4;
    final words = _words;
    final wordStyle = AppText.display(slotSize, height: 1, color: AppColors.ink);
    final scaler = MediaQuery.textScalerOf(context);
    final widths = [for (final word in words) _slotWidth(word.text, wordStyle, scaler)];
    final widest = widths.reduce(math.max);
    final duration = _animate ? _slide : Duration.zero;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 10,
      runSpacing: 6,
      children: [
        Text('I build', style: style),
        // The slot's width eases to fit the current word, in step with the
        // slide, so "that ship." glides left or right with it.
        TweenAnimationBuilder<double>(
          tween: Tween<double>(end: widths[_index]),
          duration: duration,
          curve: AppMotion.expo,
          builder: (context, width, child) => SizedBox(width: width, height: slotHeight, child: child),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: OverflowBox(
              alignment: Alignment.topLeft,
              minWidth: widest,
              maxWidth: widest,
              maxHeight: double.infinity,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(end: -slotHeight * _index),
                duration: duration,
                curve: AppMotion.expo,
                builder: (context, dy, child) => Transform.translate(offset: Offset(0, dy), child: child),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final word in words)
                      Container(
                        height: slotHeight,
                        color: word.color,
                        padding: const EdgeInsets.symmetric(horizontal: _slotPadding),
                        alignment: Alignment.centerLeft,
                        child: Text(word.text, maxLines: 1, softWrap: false, style: wordStyle),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Text('that ship.', style: style),
      ],
    );
  }

  static const double _slotPadding = 14;

  /// Width of the highlighted slot for [text]: the word plus its side padding.
  static double _slotWidth(String text, TextStyle style, TextScaler scaler) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    final width = painter.width.ceilToDouble() + _slotPadding * 2;
    painter.dispose();
    return width;
  }
}

/// A translation that eases towards the opposite of the pointer, deeper
/// layers moving further.
class _Parallax extends StatelessWidget {
  const _Parallax({required this.pointer, required this.depth, required this.child});

  final ValueListenable<Offset> pointer;
  final double depth;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Offset>(
      valueListenable: pointer,
      child: child,
      builder: (context, p, child) => TweenAnimationBuilder<Offset>(
        tween: Tween<Offset>(end: Offset(-p.dx * depth, -p.dy * depth)),
        duration: AppMotion.hover,
        curve: AppMotion.expo,
        builder: (context, offset, child) => Transform.translate(offset: offset, child: child),
        child: child,
      ),
    );
  }
}

class _Art extends StatelessWidget {
  const _Art({required this.pointer, required this.onOpenProject});

  final ValueListenable<Offset> pointer;
  final ValueChanged<Project> onOpenProject;

  @override
  Widget build(BuildContext context) {
    final latest = projects.first;
    return SizedBox(
      height: 580,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 70,
            top: 96,
            child: _Parallax(
              pointer: pointer,
              depth: 4,
              child: Entrance.pop(delay: const Duration(milliseconds: 300), child: const _Portrait()),
            ),
          ),
          Positioned(
            left: 4,
            top: 40,
            child: _Parallax(
              pointer: pointer,
              depth: 14,
              child: Entrance.drop(
                delay: const Duration(milliseconds: 380),
                child: const ShapeBlock(kind: ShapeKind.quarter, color: AppColors.coral, width: 130),
              ),
            ),
          ),
          Positioned(
            right: 16,
            top: 70,
            child: _Parallax(
              pointer: pointer,
              depth: 22,
              child: Entrance.drop(
                delay: const Duration(milliseconds: 460),
                child: Transform.rotate(
                  angle: 12 * math.pi / 180,
                  child: const ShapeBlock(kind: ShapeKind.tile, color: AppColors.indigo, width: 96, tileRadius: 28),
                ),
              ),
            ),
          ),
          Positioned(
            right: 0,
            top: 270,
            child: _Parallax(
              pointer: pointer,
              depth: 10,
              child: Entrance.drop(
                delay: const Duration(milliseconds: 540),
                child: const ShapeBlock(kind: ShapeKind.circle, color: AppColors.mint, width: 124, height: 54),
              ),
            ),
          ),
          Positioned(
            left: 150,
            top: 400,
            child: _Parallax(
              pointer: pointer,
              depth: 10,
              child: Entrance.drop(
                delay: const Duration(milliseconds: 620),
                child: const ShapeBlock(kind: ShapeKind.half, color: AppColors.amber, width: 180, height: 90),
              ),
            ),
          ),
          Positioned(
            left: 0,
            top: 330,
            child: _Parallax(
              pointer: pointer,
              depth: 14,
              child: Entrance.pop(
                delay: const Duration(milliseconds: 900),
                child: Transform.rotate(
                  angle: -8 * math.pi / 180,
                  child: _ProjectCountSticker(count: projects.length),
                ),
              ),
            ),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Entrance.pop(
              delay: const Duration(milliseconds: 1100),
              child: _LatestCard(project: latest, onTap: () => onOpenProject(latest)),
            ),
          ),
          Positioned(
            right: 70,
            top: 0,
            child: Entrance.pop(
              delay: const Duration(milliseconds: 1300),
              child: const TagNote(text: "That's me", color: AppColors.cobalt, angle: 3),
            ),
          ),
          Positioned(
            right: 170,
            top: 30,
            child: ExcludeSemantics(
              child: Entrance(
                delay: const Duration(milliseconds: 1400),
                duration: const Duration(milliseconds: 700),
                curve: AppMotion.inOut,
                builder: (context, t, child) => CustomPaint(size: const Size(70, 64), painter: _ScribblePainter(t)),
                child: const SizedBox.shrink(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The portrait inside its lilac circle. The photo is tinted into the circle
/// so its grey backdrop reads as part of the colour.
class _Portrait extends StatelessWidget {
  const _Portrait();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: 'Portrait of Aadarsh',
      child: ClipOval(
        child: SizedBox(
          width: 330,
          height: 330,
          child: ColoredBox(
            color: AppColors.lilac,
            child: Image.asset(
              'lib/assets/images/profile_pic/profile_pic.png',
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              color: AppColors.lilac,
              colorBlendMode: BlendMode.multiply,
              excludeFromSemantics: true,
            ),
          ),
        ),
      ),
    );
  }
}

class _ProjectCountSticker extends StatelessWidget {
  const _ProjectCountSticker({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 112,
      height: 112,
      decoration: const BoxDecoration(color: AppColors.butter, shape: BoxShape.circle),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('$count', style: AppText.display(36)),
          Text('projects', style: AppText.body(13, color: AppColors.ink, weight: 600, height: 1.2)),
        ],
      ),
    );
  }
}

/// "Latest: Google Gen AI Exchange" link card.
class _LatestCard extends StatelessWidget {
  const _LatestCard({required this.project, required this.onTap});

  final Project project;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      isLink: true,
      semanticLabel: 'Latest project: ${project.title}',
      focusRadius: BorderRadius.circular(20),
      builder: (context, hovered) => Nudge(
        active: hovered,
        offset: const Offset(0, -6),
        curve: AppMotion.expo,
        child: Container(
          width: 250,
          padding: const EdgeInsets.fromLTRB(10, 10, 14, 10),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(color: AppColors.line, offset: Offset(0, 1)),
              BoxShadow(color: AppColors.line, spreadRadius: 1),
            ],
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  width: 56,
                  height: 56,
                  child: Stack(
                    clipBehavior: Clip.hardEdge,
                    children: [
                      Positioned.fill(child: ColoredBox(color: project.backgroundShapeColor)),
                      Positioned(
                        right: -12,
                        top: -12,
                        child: ShapeBlock(kind: ShapeKind.circle, color: project.foregroundShapeColor, width: 36),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Latest', style: AppText.mono(11)),
                    const SizedBox(height: 2),
                    // The data title reads "Google - Gen AI Exchange"; the card drops the dash.
                    Text(
                      project.title.replaceAll(' - ', ' '),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.display(16, height: 1.15),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              ArrowGlyph(active: hovered),
            ],
          ),
        ),
      ),
    );
  }
}

/// The hand-drawn arrow from the note to the portrait, drawn stroke by stroke.
class _ScribblePainter extends CustomPainter {
  _ScribblePainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.cobalt
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final stroke = Path()
      ..moveTo(62, 4)
      ..cubicTo(54, 30, 36, 46, 12, 54);
    final head = Path()
      ..moveTo(24, 46)
      ..lineTo(11, 55)
      ..lineTo(25, 61);
    for (final path in [stroke, head]) {
      for (final metric in path.computeMetrics()) {
        canvas.drawPath(metric.extractPath(0, metric.length * progress.clamp(0, 1)), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_ScribblePainter old) => old.progress != progress;
}
