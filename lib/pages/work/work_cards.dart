import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../all_projects.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_text.dart';
import '../../widgets/buttons.dart';
import '../../widgets/entrance.dart';
import '../../widgets/nudge.dart';
import '../../widgets/pressable.dart';
import '../../widgets/project_shot.dart';

/// The corner shape a project's mark takes, by its position: circle, quarter,
/// rounded square, arch. They all square off to a 24px corner on hover.
BorderRadius _markRadius(int index, double size) => switch (index % 4) {
  0 => BorderRadius.circular(size / 2),
  1 => BorderRadius.only(topLeft: Radius.circular(size)),
  2 => BorderRadius.circular(size * 28 / 150),
  _ => BorderRadius.vertical(top: Radius.circular(size / 2)),
};

/// Pops in from below with a small bounce, the way cards enter the Work page
/// (`.enter` in the board), [index] steps of 50ms apart up to the ninth.
class WorkEntrance extends StatelessWidget {
  const WorkEntrance({super.key, required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) => Entrance(
    delay: Duration(milliseconds: math.min(index, 8) * 50),
    curve: AppMotion.spring,
    builder: (context, t, child) => Opacity(
      opacity: t.clamp(0.0, 1.0),
      child: Transform.translate(
        offset: Offset(0, 24 * (1 - t)),
        child: Transform.scale(scale: .96 + .04 * t, child: child),
      ),
    ),
    child: child,
  );
}

/// A strong-coloured shape that turns and squares off while [hovered].
class _MorphMark extends StatelessWidget {
  const _MorphMark({required this.index, required this.size, required this.color, required this.hovered});

  final int index;
  final double size;
  final Color color;
  final bool hovered;

  @override
  Widget build(BuildContext context) {
    final from = _markRadius(index, size);
    final to = BorderRadius.circular(size * 24 / 150);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: hovered ? 1 : 0),
      duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.reveal,
      curve: AppMotion.spring,
      builder: (context, t, _) => Transform.rotate(
        angle: t * math.pi / 2,
        child: Transform.scale(
          scale: 1 + .12 * t,
          child: SizedBox.square(
            dimension: size,
            child: DecoratedBox(
              decoration: BoxDecoration(color: color, borderRadius: BorderRadius.lerp(from, to, t.clamp(0.0, 1.0))),
            ),
          ),
        ),
      ),
    );
  }
}

String _number(Project project) => project.number.toString().padLeft(2, '0');

/// A project in the Work grid: its colours, a peek of the banner, kind, title,
/// blurb and stack.
class WorkGridCard extends StatelessWidget {
  const WorkGridCard({super.key, required this.project, required this.onOpen});

  final Project project;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final kind = project.kinds.first;
    return Pressable(
      onTap: onOpen,
      isLink: true,
      semanticLabel: '${project.displayName}. ${project.kindLabel}. ${project.blurb}',
      focusRadius: BorderRadius.circular(26),
      builder: (context, hovered) => Nudge(
        active: hovered,
        offset: const Offset(0, -6),
        curve: AppMotion.expo,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: ColoredBox(
            color: AppColors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AspectRatio(
                  aspectRatio: 16 / 11,
                  child: ColoredBox(
                    color: project.backgroundShapeColor,
                    child: ClipRect(
                      child: Stack(
                        clipBehavior: Clip.hardEdge,
                        children: [
                          Positioned(
                            right: -36,
                            top: -36,
                            child: _MorphMark(
                              index: project.number - 1,
                              size: 150,
                              color: project.foregroundShapeColor,
                              hovered: hovered,
                            ),
                          ),
                          Positioned(
                            left: 16,
                            top: 14,
                            child: Text(_number(project), style: AppText.mono(12, color: AppColors.ink)),
                          ),
                          Positioned(
                            left: 22,
                            right: 22,
                            top: 44,
                            bottom: -14,
                            child: ProjectShot(hovered: hovered, project: project, radius: 14, fit: project.bannerFit),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 20, 22, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CategoryLabel(glyph: kind.glyph, label: project.kindLabel),
                      const SizedBox(height: 10),
                      Text(project.displayName, style: AppText.display(27, height: 1.08)),
                      const SizedBox(height: 10),
                      Text(project.blurb, style: AppText.body(15)),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(project.stack, style: AppText.mono(12, color: AppColors.ink2)),
                          ),
                          const SizedBox(width: 12),
                          ArrowGlyph(active: hovered, size: 20),
                        ],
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

/// A project in the Work list: swatch, number, title, kind and stack on one
/// row (they wrap on narrow screens). Slides in a little on hover.
class WorkListRow extends StatelessWidget {
  const WorkListRow({super.key, required this.project, required this.onOpen});

  final Project project;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final kind = project.kinds.first;
    return Pressable(
      onTap: onOpen,
      isLink: true,
      semanticLabel: '${project.displayName}. ${project.kindLabel}. ${project.stack}',
      focusRadius: BorderRadius.circular(8),
      builder: (context, hovered) {
        final reduced = AppMotion.reduced(context);
        return AnimatedContainer(
          duration: reduced ? Duration.zero : AppMotion.hover,
          curve: AppMotion.expo,
          constraints: const BoxConstraints(minHeight: 84),
          padding: EdgeInsets.fromLTRB(hovered ? 18 : 8, 14, 8, 14),
          decoration: BoxDecoration(
            color: hovered ? AppColors.white : const Color(0x00FFFFFF),
            border: const Border(bottom: BorderSide(color: AppColors.line)),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 760;
              final swatch = _Swatch(project: project, hovered: hovered);
              final number = SizedBox(
                width: 28,
                child: Text(_number(project), style: AppText.mono(12, color: AppColors.muted)),
              );
              final title = Text(project.displayName, style: AppText.display(28, height: 1.15));
              final category = CategoryLabel(glyph: kind.glyph, label: project.kindLabel);
              final stack = Text(project.stack, style: AppText.mono(12, color: AppColors.ink2));
              final arrow = ArrowGlyph(active: hovered, size: 20);
              if (wide) {
                return Row(
                  children: [
                    swatch,
                    const SizedBox(width: 22),
                    number,
                    const SizedBox(width: 22),
                    Expanded(child: title),
                    const SizedBox(width: 22),
                    SizedBox(width: 200, child: category),
                    const SizedBox(width: 22),
                    SizedBox(width: 220, child: stack),
                    const SizedBox(width: 22),
                    arrow,
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  swatch,
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            number,
                            Expanded(child: title),
                          ],
                        ),
                        const SizedBox(height: 8),
                        category,
                        const SizedBox(height: 4),
                        stack,
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  arrow,
                ],
              );
            },
          ),
        );
      },
    );
  }
}

/// The 40px swatch of a list row: the strong shape inside a ring of the soft
/// colour. Turns a quarter and grows on hover.
class _Swatch extends StatelessWidget {
  const _Swatch({required this.project, required this.hovered});

  final Project project;
  final bool hovered;

  @override
  Widget build(BuildContext context) {
    final outer = _markRadius(project.number - 1, 40);
    final inner = BorderRadius.only(
      topLeft: Radius.circular(math.max(0, outer.topLeft.x - 8)),
      topRight: Radius.circular(math.max(0, outer.topRight.x - 8)),
      bottomLeft: Radius.circular(math.max(0, outer.bottomLeft.x - 8)),
      bottomRight: Radius.circular(math.max(0, outer.bottomRight.x - 8)),
    );
    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: hovered ? 1 : 0),
        duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.reveal,
        curve: AppMotion.spring,
        builder: (context, t, child) => Transform.rotate(
          angle: t * math.pi / 2,
          child: Transform.scale(scale: 1 + .15 * t, child: child),
        ),
        child: SizedBox.square(
          dimension: 40,
          child: DecoratedBox(
            decoration: BoxDecoration(color: project.backgroundShapeColor, borderRadius: outer),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: DecoratedBox(
                decoration: BoxDecoration(color: project.foregroundShapeColor, borderRadius: inner),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
