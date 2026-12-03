import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../widgets/entrance.dart';
import '../project_section.dart';
import '../text_markup.dart';
import 'story_motion.dart';

/// Problem and solution (board 05): two cards joined by an arrow. They sit
/// side by side when there is room and stack, with the arrow pointing down,
/// on a phone. The problem rises, the arrow pops, the solution follows 450ms
/// later. One block of reading width.
///
/// ```dart
/// SplitSection(
///   problem: 'Teachers spend only 19% of their time teaching',
///   problemDetail: 'The rest goes to forms, attendance and reports.',
///   solution: 'One app that takes the admin work off them',
///   solutionDetail: 'Attendance and reports are generated from one tap.',
/// )
/// ```
class SplitSection extends ProjectSection {
  const SplitSection({
    super.title,
    required this.problem,
    this.problemDetail,
    required this.solution,
    this.solutionDetail,
    this.problemLabel = 'Problem',
    this.solutionLabel = 'Solution',
  });

  /// The small label over the first card; "Before" suits a rewrite or a
  /// transformation better than "Problem".
  final String problemLabel;

  /// The small label over the second card.
  final String solutionLabel;

  /// One line naming the problem.
  final String problem;

  /// A line of detail under the problem. Can carry inline markup, see
  /// [parseInline].
  final String? problemDetail;

  /// One line naming the solution.
  final String solution;

  /// A line of detail under the solution. Can carry inline markup.
  final String? solutionDetail;

  @override
  String get kind => 'split';

  @override
  List<SectionBlock> blocks(BuildContext context) => [SectionBlock(_Split(section: this))];
}

class _Split extends StatelessWidget {
  const _Split({required this.section});

  final SplitSection section;

  /// Two cards of at least 200, the 44px arrow and two 12px gaps.
  static const double _sideBySideWidth = 200 + 12 + 44 + 12 + 200;

  @override
  Widget build(BuildContext context) {
    return VisibleOnce(
      builder: (context, visible) {
        final problem = riseIn(
          visible,
          _Card(
            label: section.problemLabel,
            headline: section.problem,
            detail: section.problemDetail,
            color: const Color(0xFFFDE5DF),
          ),
        );
        final solution = riseIn(
          visible,
          _Card(
            label: section.solutionLabel,
            headline: section.solution,
            detail: section.solutionDetail,
            color: const Color(0xFFD9F5EB),
          ),
          delay: const Duration(milliseconds: 450),
        );
        return LayoutBuilder(
          builder: (context, constraints) {
            final sideBySide = constraints.maxWidth >= _sideBySideWidth;
            final arrow = popIn(
              visible,
              _Arrow(glyph: sideBySide ? '→' : '↓'),
              delay: const Duration(milliseconds: 300),
            );
            if (sideBySide) {
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: problem),
                    const SizedBox(width: 12),
                    Center(child: arrow),
                    const SizedBox(width: 12),
                    Expanded(child: solution),
                  ],
                ),
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                problem,
                const SizedBox(height: 12),
                Center(child: arrow),
                const SizedBox(height: 12),
                solution,
              ],
            );
          },
        );
      },
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.label, required this.headline, required this.detail, required this.color});

  final String label;
  final String headline;
  final String? detail;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final detail = this.detail;
    return Semantics(
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppText.mono(12, color: AppColors.ink)),
              const SizedBox(height: 8),
              Text(headline, style: AppText.display(20, height: 1.2)),
              if (detail != null) ...[
                const SizedBox(height: 8),
                RichProse(detail, style: AppText.body(14, height: 1.5)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow({required this.glyph});

  final String glyph;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: DecoratedBox(
      decoration: const BoxDecoration(color: AppColors.ink, shape: BoxShape.circle),
      child: SizedBox.square(
        dimension: 44,
        child: Center(
          child: Text(glyph, style: AppText.body(20, color: AppColors.paper, height: 1)),
        ),
      ),
    ),
  );
}
