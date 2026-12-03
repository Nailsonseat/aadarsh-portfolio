import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../widgets/entrance.dart';
import '../../widgets/shapes.dart';
import '../project_section.dart';
import '../text_markup.dart';
import 'story_motion.dart';

/// The three kinds of side note, each with its own wash and shape.
enum CalloutKind {
  /// Extra context the reader can skip: a blue circle.
  note('Note', Color(0xFFE5E9FF), AppColors.cobalt),

  /// What you would do differently next time: an amber tile.
  lesson('Lesson learned', Color(0xFFFFF2CC), AppColors.amber),

  /// A limit or known issue, stated plainly: a red triangle.
  caveat('Caveat', Color(0xFFFDE5DF), Color(0xFFEF4B32));

  const CalloutKind(this.heading, this.wash, this.mark);

  /// Heading used when the callout does not set its own.
  final String heading;
  final Color wash;
  final Color mark;
}

/// Callouts (board 03): a side note that does not break the flow. One section
/// per callout; [callout] picks the colour and the shape. Use it for context
/// the reader can skip, a lesson learned or a known limit, not for the main
/// story. It is one block of reading width, rising in as it comes into view.
///
/// ```dart
/// CalloutSection(
///   callout: CalloutKind.caveat,
///   text: 'The scraper breaks whenever the shop changes its markup.',
/// )
/// ```
///
/// The board writes this as `CalloutSection(kind)`, but [ProjectSection.kind]
/// is the table of contents label, so the field is called [callout].
class CalloutSection extends ProjectSection {
  const CalloutSection({super.title, required this.callout, required this.text, this.heading});

  final CalloutKind callout;

  /// The note. Can carry inline markup: `**bold**`, `*italic*`, `` `code` ``
  /// and `[label](url)`, see [parseInline].
  final String text;

  /// Replaces the callout's default heading ("Note", "Lesson learned",
  /// "Caveat"). An empty string leaves the heading out.
  final String? heading;

  @override
  String get kind => 'callout';

  @override
  List<SectionBlock> blocks(BuildContext context) => [
    SectionBlock(_Callout(kind: callout, heading: heading ?? callout.heading, text: text)),
  ];
}

class _Callout extends StatelessWidget {
  const _Callout({required this.kind, required this.heading, required this.text});

  final CalloutKind kind;
  final String heading;
  final String text;

  @override
  Widget build(BuildContext context) {
    return VisibleOnce(
      builder: (context, visible) => riseIn(
        visible,
        Semantics(
          container: true,
          child: DecoratedBox(
            decoration: BoxDecoration(color: kind.wash, borderRadius: BorderRadius.circular(18)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: ExcludeSemantics(child: _Mark(kind)),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (heading.isNotEmpty)
                          Text(heading, style: AppText.body(15, color: AppColors.ink, weight: 700, height: 1.27)),
                        RichProse(text, style: AppText.body(15, height: 1.55)),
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

class _Mark extends StatelessWidget {
  const _Mark(this.kind);

  final CalloutKind kind;

  @override
  Widget build(BuildContext context) => switch (kind) {
    CalloutKind.note => ShapeBlock(kind: ShapeKind.circle, color: kind.mark, width: 22),
    CalloutKind.lesson => ShapeBlock(kind: ShapeKind.tile, color: kind.mark, width: 22, tileRadius: 6),
    CalloutKind.caveat => ShapeBlock(kind: ShapeKind.triangle, color: kind.mark, width: 24, height: 22),
  };
}
