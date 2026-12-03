import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../widgets/entrance.dart';
import '../widgets/shapes.dart';
import 'project_section.dart';
import 'text_markup.dart';

/// One piece of a [TextSection]. Text in a block can carry inline markup, see
/// [parseInline]: `**bold**`, `*italic*`, `` `code` `` and `[label](url)`.
sealed class TextBlock {
  const TextBlock();
}

/// A paragraph.
final class Para extends TextBlock {
  const Para(this.markup);

  final String markup;
}

/// A sub-heading inside a section. [level] 3 is the larger one, 4 the smaller.
final class SubHeading extends TextBlock {
  const SubHeading(this.text, {this.level = 3}) : assert(level == 3 || level == 4);

  final String text;
  final int level;
}

/// One item of a list, with the lists nested under it.
class ListItem {
  const ListItem(this.markup, {this.children = const []});

  final String markup;
  final List<ListItem> children;
}

/// A bulleted list. The bullets are small shapes in the project's colour; a
/// nested list alternates circle and square.
final class Bullets extends TextBlock {
  const Bullets(this.items);

  /// A list of items without nested lists.
  Bullets.of(List<String> items) : items = [for (final item in items) ListItem(item)];

  final List<ListItem> items;
}

/// A numbered list.
final class Numbered extends TextBlock {
  const Numbered(this.items);

  Numbered.of(List<String> items) : items = [for (final item in items) ListItem(item)];

  final List<ListItem> items;
}

/// Rich text (board 01), the workhorse: paragraphs, sub-headings, lists, and
/// bold, italic, code and links inside them. 680px wide at most.
///
/// Each block is a block of the page, so a long write-up moves past the table
/// of contents paragraph by paragraph. Paragraphs rise 16px as they come into
/// view.
class TextSection extends ProjectSection {
  const TextSection({super.title, required this.content});

  /// Plain paragraphs, one block each.
  TextSection.paragraphs({super.title, required List<String> paragraphs})
    : content = [for (final paragraph in paragraphs) Para(paragraph)];

  final List<TextBlock> content;

  @override
  String get kind => 'text';

  @override
  List<SectionBlock> blocks(BuildContext context) {
    final blocks = <SectionBlock>[];
    TextBlock? previous;
    for (final block in content) {
      blocks.add(SectionBlock(_widgetFor(block), gapBefore: previous == null ? null : _gap(previous, block)));
      previous = block;
    }
    return blocks;
  }

  /// Space above [block] when it follows [previous] (the page's default is 24).
  static double? _gap(TextBlock previous, TextBlock block) {
    if (previous is SubHeading) return 12;
    if (block is SubHeading) return 40;
    if (previous is Para && (block is Bullets || block is Numbered)) return 16;
    return null;
  }

  static Widget _widgetFor(TextBlock block) => switch (block) {
    Para(:final markup) => ProseParagraph(markup),
    SubHeading(:final text, :final level) => ProseSubHeading(text, level: level),
    Bullets(:final items) => ProseList(items: items),
    Numbered(:final items) => ProseList(items: items, numbered: true),
  };
}

/// The text style of body text: 18px with 1.7 line height, in ink2.
TextStyle get proseStyle => AppText.body(18, height: 1.7, color: AppColors.ink2);

/// One paragraph of body text; [markup] can carry inline markup.
class ProseParagraph extends StatelessWidget {
  const ProseParagraph(this.markup, {super.key});

  final String markup;

  @override
  Widget build(BuildContext context) => Reveal(child: RichProse(markup, style: proseStyle));
}

/// A sub-heading inside a section.
class ProseSubHeading extends StatelessWidget {
  const ProseSubHeading(this.text, {super.key, this.level = 3});

  final String text;
  final int level;

  @override
  Widget build(BuildContext context) => Reveal(
    child: Semantics(header: true, child: Text(text, style: AppText.display(level == 3 ? 28 : 22, height: 1.15))),
  );
}

/// A bulleted or numbered list, with nested lists.
class ProseList extends StatelessWidget {
  const ProseList({super.key, required this.items, this.numbered = false});

  final List<ListItem> items;
  final bool numbered;

  @override
  Widget build(BuildContext context) {
    final color = ProjectColors.of(context).strong;
    return Reveal(
      child: _Items(items: items, numbered: numbered, depth: 0, color: color),
    );
  }
}

class _Items extends StatelessWidget {
  const _Items({required this.items, required this.numbered, required this.depth, required this.color});

  final List<ListItem> items;
  final bool numbered;
  final int depth;
  final Color color;

  static const double _lineHeight = 18 * 1.7;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      for (final (i, item) in items.indexed)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            SizedBox(
              width: numbered ? 28 : 10,
              height: _lineHeight,
              child: Align(
                alignment: numbered ? Alignment.centerLeft : Alignment.center,
                child: numbered
                    ? Text('${i + 1}', style: AppText.display(18, color: AppColors.ink))
                    : ExcludeSemantics(
                        child: ShapeBlock(
                          kind: depth.isEven ? ShapeKind.circle : ShapeKind.tile,
                          color: color,
                          width: 8,
                          tileRadius: 2,
                        ),
                      ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  RichProse(item.markup, style: proseStyle),
                  if (item.children.isNotEmpty)
                    _Items(items: item.children, numbered: false, depth: depth + 1, color: color),
                ],
              ),
            ),
          ],
        ),
    ],
  );
}
