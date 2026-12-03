import 'package:flutter/widgets.dart';

import '../../all_projects.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_text.dart';
import '../../widgets/buttons.dart';
import '../../widgets/nudge.dart';
import '../../widgets/pressable.dart';
import '../../widgets/tag_note.dart';

/// The card that ends a project page: the next project in its own colours.
class ProjectNextCard extends StatelessWidget {
  const ProjectNextCard({super.key, required this.project, required this.onTap});

  final Project project;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final viewport = MediaQuery.sizeOf(context).width;
    final number = project.number.toString().padLeft(2, '0');
    return Pressable(
      onTap: onTap,
      isLink: true,
      semanticLabel: 'Next project: ${project.displayName}',
      focusRadius: BorderRadius.circular(32),
      builder: (context, hovered) => Nudge(
        active: hovered,
        offset: const Offset(0, -6),
        curve: AppMotion.expo,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: ColoredBox(
            color: project.backgroundShapeColor,
            child: Stack(
              children: [
                Positioned(
                  right: -50,
                  top: -50,
                  child: ExcludeSemantics(
                    child: _Mark(hovered: hovered, color: project.foregroundShapeColor),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(48),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    runSpacing: 24,
                    spacing: 24,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Next project | $number / ${projects.length}',
                            style: AppText.mono(13, color: AppColors.ink, height: 1.3),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                project.displayName,
                                style: AppText.display((viewport * .046).clamp(34, 64).toDouble(), height: 1),
                              ),
                              const SizedBox(width: 14),
                              ArrowGlyph(active: hovered, size: 40),
                            ],
                          ),
                        ],
                      ),
                      const TagNote(text: 'Its colours flood in when you tap', color: AppColors.ink, angle: 0),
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

/// The 240px circle in the corner: turns and squares off to a 40px corner on
/// hover.
class _Mark extends StatelessWidget {
  const _Mark({required this.hovered, required this.color});

  final bool hovered;
  final Color color;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween<double>(end: hovered ? 1 : 0),
    duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.reveal,
    curve: AppMotion.spring,
    builder: (context, t, _) => Transform.rotate(
      angle: t * 3.141592653589793 / 2,
      child: Transform.scale(
        scale: 1 + .15 * t,
        child: SizedBox.square(
          dimension: 240,
          child: DecoratedBox(
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(120 - 80 * t.clamp(0.0, 1.0))),
          ),
        ),
      ),
    ),
  );
}
