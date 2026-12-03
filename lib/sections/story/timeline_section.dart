import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_text.dart';
import '../../widgets/dashed_line.dart';
import '../../widgets/entrance.dart';
import '../project_section.dart';
import 'story_motion.dart';

/// One milestone on the timeline.
class TimelineItem {
  const TimelineItem({required this.when, required this.what});

  /// A date or period ("Aug 2023", "[Date]"). Can be left empty when only the
  /// order matters.
  final String when;

  final String what;
}

/// Project timeline (board 09): dates and milestones on a dashed rail, such as
/// the rounds of a hackathon. The first dot is soft, the last is ink (the
/// outcome) and the ones between are strong. The rail draws down and each
/// milestone rises as it is reached. One block of reading width.
///
/// ```dart
/// TimelineSection(
///   items: [
///     TimelineItem(when: 'Aug 2023', what: 'Problem statement released'),
///     TimelineItem(when: 'Sep 2023', what: 'Internal round: 1st, 78.33 points'),
///     TimelineItem(when: 'Dec 2023', what: 'Grand finale'),
///   ],
/// )
/// ```
class TimelineSection extends ProjectSection {
  const TimelineSection({super.title, required this.items});

  final List<TimelineItem> items;

  @override
  String get kind => 'timeline';

  @override
  List<SectionBlock> blocks(BuildContext context) => [SectionBlock(_Timeline(items: items))];
}

class _Timeline extends StatelessWidget {
  const _Timeline({required this.items});

  final List<TimelineItem> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final palette = ProjectColors.of(context);
    Color dot(int i) {
      if (i == 0) return palette.soft;
      if (i == items.length - 1) return AppColors.ink;
      return palette.strong;
    }

    return VisibleOnce(
      builder: (context, visible) => Semantics(
        container: true,
        child: Stack(
          children: [
            Positioned(
              left: 10,
              top: 6,
              bottom: 6,
              width: 2,
              child: ExcludeSemantics(
                child: Entrance(
                  play: visible,
                  duration: const Duration(milliseconds: 1200),
                  curve: AppMotion.inOut,
                  builder: (context, t, child) => ClipRect(clipper: _TopFractionClipper(t), child: child),
                  child: DashedLine(color: palette.strong),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 34),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < items.length; i++) ...[
                    if (i > 0) const SizedBox(height: 18),
                    riseIn(
                      visible,
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (items[i].when.isNotEmpty) ...[
                                Text(items[i].when, style: AppText.mono(12)),
                                const SizedBox(height: 2),
                              ],
                              Text(
                                items[i].what,
                                style: AppText.body(16, color: AppColors.ink, weight: 600, height: 1.4),
                              ),
                            ],
                          ),
                          Positioned(
                            left: -34,
                            top: 2,
                            child: ExcludeSemantics(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: dot(i),
                                  shape: BoxShape.circle,
                                  boxShadow: const [BoxShadow(color: AppColors.paper, spreadRadius: 4)],
                                ),
                                child: const SizedBox.square(dimension: 22),
                              ),
                            ),
                          ),
                        ],
                      ),
                      delay: Duration(milliseconds: 200 + i * 200),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shows the top [fraction] of its child.
class _TopFractionClipper extends CustomClipper<Rect> {
  const _TopFractionClipper(this.fraction);

  final double fraction;

  @override
  Rect getClip(Size size) => Rect.fromLTWH(0, 0, size.width, size.height * fraction.clamp(0.0, 1.0));

  @override
  bool shouldReclip(_TopFractionClipper old) => old.fraction != fraction;
}
