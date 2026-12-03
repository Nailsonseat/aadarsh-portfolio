import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_text.dart';
import '../../widgets/entrance.dart';
import '../project_section.dart';
import '../text_markup.dart';
import 'story_motion.dart';

/// One step of the process.
class StepItem {
  const StepItem({required this.title, this.detail = ''});

  final String title;

  /// A line about the step; can be left out. Can carry inline markup, see
  /// [parseInline].
  final String detail;
}

/// Process steps (board 08): how you went from idea to result in three to five
/// steps, numbered badges on a connector line. On a narrow column the steps
/// stack and the line runs down the left. The line draws first, then each step
/// rises 120ms apart. The badges cycle through four shapes and colours. One
/// block of reading width.
///
/// ```dart
/// StepsSection(
///   steps: [
///     StepItem(title: 'Research', detail: 'Talked to six teachers.'),
///     StepItem(title: 'Prototype', detail: 'A clickable first version.'),
///     StepItem(title: 'Ship', detail: 'Two schools used it for a term.'),
///   ],
/// )
/// ```
class StepsSection extends ProjectSection {
  const StepsSection({super.title, required this.steps});

  final List<StepItem> steps;

  @override
  String get kind => 'steps';

  @override
  List<SectionBlock> blocks(BuildContext context) => [SectionBlock(_Steps(steps: steps))];
}

class _Steps extends StatelessWidget {
  const _Steps({required this.steps});

  final List<StepItem> steps;

  /// Badge colours, one per step, repeating (soft washes of the colour kit).
  static const List<Color> _colors = [AppColors.butter, AppColors.sky, AppColors.blush, AppColors.aqua];

  static BorderRadius _radius(int i) => switch (i % 4) {
    1 => BorderRadius.circular(14),
    2 => const BorderRadius.only(topLeft: Radius.circular(48)),
    _ => BorderRadius.circular(999),
  };

  /// Narrowest a step may get before the steps stack.
  static const double _minStepWidth = 120;

  @override
  Widget build(BuildContext context) {
    if (steps.isEmpty) return const SizedBox.shrink();
    return VisibleOnce(
      builder: (context, visible) => LayoutBuilder(
        builder: (context, constraints) {
          final horizontal = constraints.maxWidth / steps.length >= _minStepWidth;
          return Semantics(container: true, child: horizontal ? _horizontal(visible) : _vertical(visible));
        },
      ),
    );
  }

  Widget _badge(int i) => ExcludeSemantics(
    child: DecoratedBox(
      decoration: BoxDecoration(color: _colors[i % _colors.length], borderRadius: _radius(i)),
      child: SizedBox.square(
        dimension: 48,
        child: Center(child: Text('${i + 1}', style: AppText.display(20, height: 1))),
      ),
    ),
  );

  Widget _horizontal(bool visible) {
    return Stack(
      children: [
        Positioned(left: 24, right: 24, top: 23, height: 2, child: _Rail(visible: visible, horizontal: true)),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < steps.length; i++) ...[
              if (i > 0) const SizedBox(width: 12),
              Expanded(
                child: riseIn(
                  visible,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _badge(i),
                      const SizedBox(height: 10),
                      Text(steps[i].title, style: AppText.body(15, color: AppColors.ink, weight: 600, height: 1.25)),
                      if (steps[i].detail.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        RichProse(steps[i].detail, style: AppText.body(13, height: 1.45)),
                      ],
                    ],
                  ),
                  delay: Duration(milliseconds: 300 + i * 120),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _vertical(bool visible) {
    return Stack(
      children: [
        Positioned(left: 23, top: 24, bottom: 24, width: 2, child: _Rail(visible: visible, horizontal: false)),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < steps.length; i++) ...[
              if (i > 0) const SizedBox(height: 20),
              riseIn(
                visible,
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _badge(i),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              steps[i].title,
                              style: AppText.body(15, color: AppColors.ink, weight: 600, height: 1.4),
                            ),
                            if (steps[i].detail.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              RichProse(steps[i].detail, style: AppText.body(13, height: 1.45)),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                delay: Duration(milliseconds: 300 + i * 120),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// The connector: a grey line that draws from its start in 900ms.
class _Rail extends StatelessWidget {
  const _Rail({required this.visible, required this.horizontal});

  final bool visible;
  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    return Entrance(
      play: visible,
      duration: AppMotion.hero,
      curve: AppMotion.inOut,
      builder: (context, t, child) => Transform(
        alignment: horizontal ? Alignment.centerLeft : Alignment.topCenter,
        transform: horizontal ? Matrix4.diagonal3Values(t, 1, 1) : Matrix4.diagonal3Values(1, t, 1),
        child: child,
      ),
      child: const ExcludeSemantics(child: ColoredBox(color: AppColors.dashed)),
    );
  }
}
