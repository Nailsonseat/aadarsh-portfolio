import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_text.dart';
import '../../widgets/entrance.dart';
import '../project_section.dart';

/// Pull quote (board 02): one sentence worth remembering, on a soft card with
/// a strong circle in the corner. Use it once per page at most, for a line that
/// sums up what the project taught you or something a mentor said. One block of
/// reading width: the card rises in and the circle pops with a spring.
///
/// ```dart
/// QuoteSection(
///   quote: 'Ship the boring version first.',
///   attribution: 'my notes',
/// )
/// ```
///
/// This is the reference for how a section is written: plain data here, the
/// widget below, entrances played when the block first scrolls into view.
class QuoteSection extends ProjectSection {
  const QuoteSection({super.title, required this.quote, this.attribution});

  final String quote;

  /// Who said it, or "my notes".
  final String? attribution;

  @override
  String get kind => 'quote';

  @override
  List<SectionBlock> blocks(BuildContext context) => [SectionBlock(_QuoteCard(quote: quote, attribution: attribution))];
}

class _QuoteCard extends StatelessWidget {
  const _QuoteCard({required this.quote, required this.attribution});

  final String quote;
  final String? attribution;

  @override
  Widget build(BuildContext context) {
    final palette = ProjectColors.of(context);
    final attribution = this.attribution;
    return VisibleOnce(
      builder: (context, visible) => Entrance.rise(
        play: visible,
        distance: 16,
        child: Semantics(
          container: true,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: ColoredBox(
              color: palette.soft,
              child: Stack(
                children: [
                  Positioned(
                    right: -24,
                    top: -24,
                    child: ExcludeSemantics(
                      child: Entrance(
                        play: visible,
                        delay: const Duration(milliseconds: 200),
                        curve: AppMotion.spring,
                        builder: (context, t, child) => Opacity(
                          opacity: t.clamp(0.0, 1.0),
                          child: Transform.scale(scale: .6 + .4 * t, child: child),
                        ),
                        child: DecoratedBox(
                          decoration: BoxDecoration(color: palette.strong, shape: BoxShape.circle),
                          child: const SizedBox.square(dimension: 110),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ExcludeSemantics(
                          child: SizedBox(height: 34, child: Text('“', style: AppText.display(72, height: .6))),
                        ),
                        Text(quote, style: AppText.display(28, height: 1.3, weight: 500)),
                        if (attribution != null) ...[
                          const SizedBox(height: 14),
                          Text(attribution, style: AppText.mono(13, color: AppColors.ink)),
                        ],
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
