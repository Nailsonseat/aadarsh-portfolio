import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_text.dart';
import '../../widgets/pressable.dart';
import '../project_section.dart';
import '../text_markup.dart';

/// One question and its answer.
class FaqItem {
  const FaqItem({required this.question, required this.answer});

  final String question;

  /// The answer. Can carry inline markup: `**bold**`, `*italic*`, `` `code` ``
  /// and `[label](url)`, see [parseInline].
  final String answer;
}

/// FAQ (board 06): questions people actually ask about the project. One answer
/// is open at a time; tapping the open one closes it. The first is open to
/// start with, so the section never looks empty. Each question is a button
/// that works with the keyboard (Tab, then Enter or Space) and tells screen
/// readers whether it is expanded; the answer eases open and the plus turns
/// into an x. One block of reading width.
///
/// ```dart
/// FaqSection(
///   items: [
///     FaqItem(
///       question: 'Why Flutter and not React Native?',
///       answer: 'One codebase for the app and the website, and I already knew Dart.',
///     ),
///     FaqItem(question: 'Is it still running?', answer: 'Yes, [live here](https://example.com).'),
///   ],
/// )
/// ```
class FaqSection extends ProjectSection {
  const FaqSection({super.title, required this.items, this.initiallyOpen = 0});

  final List<FaqItem> items;

  /// Index of the answer that starts open, or -1 for none.
  final int initiallyOpen;

  @override
  String get kind => 'faq';

  @override
  List<SectionBlock> blocks(BuildContext context) => [
    SectionBlock(_FaqList(items: items, initiallyOpen: initiallyOpen)),
  ];
}

class _FaqList extends StatefulWidget {
  const _FaqList({required this.items, required this.initiallyOpen});

  final List<FaqItem> items;
  final int initiallyOpen;

  @override
  State<_FaqList> createState() => _FaqListState();
}

class _FaqListState extends State<_FaqList> {
  late int _open = widget.initiallyOpen;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < widget.items.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          _FaqTile(
            item: widget.items[i],
            open: _open == i,
            onToggle: () => setState(() => _open = _open == i ? -1 : i),
          ),
        ],
      ],
    );
  }
}

class _FaqTile extends StatelessWidget {
  const _FaqTile({required this.item, required this.open, required this.onToggle});

  final FaqItem item;
  final bool open;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final palette = ProjectColors.of(context);
    final reduced = AppMotion.reduced(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            expanded: open,
            child: Pressable(
              onTap: onToggle,
              semanticLabel: item.question,
              focusRadius: BorderRadius.circular(22),
              builder: (context, hovered) => AnimatedContainer(
                duration: reduced ? Duration.zero : AppMotion.hover,
                constraints: const BoxConstraints(minHeight: 56),
                padding: const EdgeInsets.symmetric(horizontal: 18),
                decoration: BoxDecoration(
                  color: hovered ? const Color(0xFFF3F1EC) : const Color(0x00F3F1EC),
                  borderRadius: BorderRadius.vertical(
                    top: const Radius.circular(17),
                    bottom: Radius.circular(open ? 0 : 17),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Text(
                          item.question,
                          style: AppText.body(16, color: AppColors.ink, weight: 600, height: 1.4),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ExcludeSemantics(
                      child: _PlusBadge(open: open, color: palette.soft),
                    ),
                  ],
                ),
              ),
            ),
          ),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(end: open ? 1 : 0),
            duration: reduced ? Duration.zero : const Duration(milliseconds: 450),
            curve: AppMotion.expo,
            builder: (context, t, _) {
              if (t <= 0) return const SizedBox.shrink();
              return ClipRect(
                child: Align(
                  alignment: Alignment.topLeft,
                  heightFactor: t,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
                    child: RichProse(item.answer, style: AppText.body(15, height: 1.6)),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// The plus in a circle: turns into an x when the answer opens.
class _PlusBadge extends StatelessWidget {
  const _PlusBadge({required this.open, required this.color});

  final bool open;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: open ? 1 : 0),
      duration: AppMotion.reduced(context) ? Duration.zero : const Duration(milliseconds: 400),
      curve: AppMotion.spring,
      builder: (context, t, _) => Transform.rotate(
        angle: t * 0.7853981633974483,
        child: DecoratedBox(
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: SizedBox.square(
            dimension: 28,
            child: Center(
              child: Text('+', style: AppText.body(18, color: AppColors.ink, height: 1)),
            ),
          ),
        ),
      ),
    );
  }
}
