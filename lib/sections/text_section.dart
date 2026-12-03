import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../widgets/entrance.dart';
import 'project_section.dart';

/// Plain paragraphs (board 01 without markup): each paragraph is its own
/// block, so the page can move them one at a time past the table of contents.
class TextSection extends ProjectSection {
  const TextSection({super.title, required this.paragraphs});

  final List<String> paragraphs;

  @override
  String get kind => 'text';

  @override
  List<SectionBlock> blocks(BuildContext context) => [
    for (final paragraph in paragraphs) SectionBlock(ProseParagraph(paragraph)),
  ];
}

/// One paragraph of body text: 18px with 1.7 line height, in ink2.
class ProseParagraph extends StatelessWidget {
  const ProseParagraph(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Reveal(
    child: Text(text, style: AppText.body(18, height: 1.7, color: AppColors.ink2)),
  );
}
