import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../widgets/entrance.dart';
import '../../widgets/shapes.dart';
import '../project_section.dart';
import '../text_markup.dart';
import 'story_motion.dart';

/// Key takeaways (board 04): the TL;DR at the top of a long write-up, three to
/// five numbered points on a soft card with a quarter circle in the corner.
/// One block of reading width; the points rise 80ms apart.
///
/// ```dart
/// TakeawaysSection(
///   points: [
///     'Teachers lose most of their week to admin work.',
///     'I built an app that automates attendance and grading.',
///     'Two schools used it for a full term.',
///   ],
/// )
/// ```
class TakeawaysSection extends ProjectSection {
  const TakeawaysSection({super.title, this.label = 'In short', required this.points});

  /// Small label above the points. An empty string leaves it out.
  final String label;

  /// One line each. Can carry inline markup: `**bold**`, `*italic*`,
  /// `` `code` `` and `[label](url)`, see [parseInline].
  final List<String> points;

  @override
  String get kind => 'takeaways';

  @override
  List<SectionBlock> blocks(BuildContext context) => [SectionBlock(_Takeaways(label: label, points: points))];
}

class _Takeaways extends StatelessWidget {
  const _Takeaways({required this.label, required this.points});

  final String label;
  final List<String> points;

  @override
  Widget build(BuildContext context) {
    final palette = ProjectColors.of(context);
    return VisibleOnce(
      builder: (context, visible) => Semantics(
        container: true,
        label: label,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: ColoredBox(
            color: palette.soft,
            child: Stack(
              children: [
                Positioned(
                  right: -30,
                  bottom: -30,
                  child: ExcludeSemantics(
                    child: Transform.rotate(
                      angle: math.pi,
                      child: ShapeBlock(kind: ShapeKind.quarter, color: palette.strong, width: 120),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (label.isNotEmpty) Text(label, style: AppText.mono(12, color: AppColors.ink)),
                      for (var i = 0; i < points.length; i++) ...[
                        if (i > 0 || label.isNotEmpty) const SizedBox(height: 12),
                        riseIn(
                          visible,
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              SizedBox(width: 24, child: Text('${i + 1}', style: AppText.display(24, height: 1.2))),
                              const SizedBox(width: 14),
                              Expanded(
                                child: RichProse(points[i], style: AppText.body(16, color: AppColors.ink, height: 1.5)),
                              ),
                            ],
                          ),
                          delay: stagger(i, 80),
                        ),
                      ],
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
