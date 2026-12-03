import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_website/sections/text_markup.dart';
import 'package:portfolio_website/sections/text_section.dart';
import 'package:portfolio_website/widgets/shapes.dart';

import 'section_harness.dart';

void main() {
  group('parseInline', () {
    test('plain text is one run', () {
      expect(parseInline('Just words.'), [const InlineRun('Just words.')]);
    });

    test('bold, italic and code', () {
      expect(parseInline('a **b** *c* `d` e'), [
        const InlineRun('a '),
        const InlineRun('b', bold: true),
        const InlineRun(' '),
        const InlineRun('c', italic: true),
        const InlineRun(' '),
        const InlineRun('d', code: true),
        const InlineRun(' e'),
      ]);
    });

    test('a link carries its url, and its label can be bold', () {
      expect(parseInline('see [the **docs**](https://x.dev/a?b=1) now'), [
        const InlineRun('see '),
        const InlineRun('the ', url: 'https://x.dev/a?b=1'),
        const InlineRun('docs', bold: true, url: 'https://x.dev/a?b=1'),
        const InlineRun(' now'),
      ]);
    });

    test('nothing inside code is parsed', () {
      expect(parseInline('`a **b** [c](d)`'), [const InlineRun('a **b** [c](d)', code: true)]);
    });

    test('a backslash gives the character itself', () {
      expect(plainText(r'2 \* 3 \[x\] \`y\` \\'), r'2 * 3 [x] `y` \');
    });

    test('markers that are never closed do not lose text', () {
      expect(plainText('a [b and **c and `d'), 'a [b and c and `d');
      expect(plainText('see [here](no end'), 'see [here](no end');
    });

    test('plainText drops the markup', () {
      expect(plainText('Each **two-step** filter, see [notes](https://x.dev).'), 'Each two-step filter, see notes.');
    });

    test('keeps emoji and non-latin text intact', () {
      expect(plainText('late night 😵‍💫 **शुभ**'), 'late night 😵‍💫 शुभ');
    });
  });

  group('TextSection', () {
    const section = TextSection(
      title: 'Matching',
      content: [
        SubHeading('How it works'),
        Para('Each request goes through a **two-step filter** with `category_id`, see [notes](https://x.dev).'),
        Bullets([
          ListItem('First', children: [ListItem('Nested')]),
          ListItem('Second'),
        ]),
        Numbered([ListItem('One'), ListItem('Two')]),
        Para('Closing paragraph.'),
        SubHeading('Smaller', level: 4),
        Para('After the smaller heading.'),
      ],
    );

    testWidgets('has one block per piece, none of them media', (tester) async {
      await pumpSection(tester, section);
      final blocks = section.blocks(tester.element(find.byType(Column).first));
      expect(blocks, hasLength(7));
      expect(blocks.any((block) => block.media), isFalse);
    });

    test('spaces blocks: more above a sub-heading, less below it, tight list after a paragraph', () {
      final gaps = section.blocks(_FakeContext()).map((block) => block.gapBefore).toList();
      expect(gaps, [
        null, // first block, the page decides
        12, // paragraph right under a sub-heading
        16, // list after a paragraph
        null, // numbered list after a list: the default
        null, // paragraph after a list: the default
        40, // sub-heading after text
        12,
      ]);
    });

    testWidgets('shows the text without the markup', (tester) async {
      await pumpSection(tester, section);
      await settle(tester);

      expect(find.text('How it works'), findsOneWidget);
      expect(
        find.textContaining('Each request goes through a two-step filter with', findRichText: true),
        findsOneWidget,
      );
      expect(find.text('category_id'), findsOneWidget);
      expect(find.text('Nested'), findsOneWidget);
      expect(find.text('Closing paragraph.'), findsOneWidget);
    });

    testWidgets('bullets are shapes, nested ones alternate circle and square', (tester) async {
      await pumpSection(tester, section);
      await settle(tester);

      final shapes = tester.widgetList<ShapeBlock>(find.byType(ShapeBlock)).toList();
      expect(shapes.map((s) => s.kind), [ShapeKind.circle, ShapeKind.tile, ShapeKind.circle]);
      expect(shapes.every((s) => s.width == 8), isTrue);
    });

    testWidgets('numbered lists show their numbers', (tester) async {
      await pumpSection(tester, section);
      await settle(tester);

      expect(find.text('1'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
    });

    testWidgets('a link is underlined, clickable and opens its url', (tester) async {
      await pumpSection(tester, section);
      await settle(tester);

      final paragraph = tester.renderObject<RenderParagraph>(
        find.textContaining('Each request goes through', findRichText: true),
      );
      TextSpan? link;
      paragraph.text.visitChildren((span) {
        if (span is TextSpan && span.text == 'notes') link = span;
        return true;
      });
      expect(link, isNotNull);
      expect(link!.style?.decoration, TextDecoration.underline);
      expect(link!.recognizer, isA<TapGestureRecognizer>());
      expect(link!.mouseCursor, SystemMouseCursors.click);
    });

    testWidgets('lays out at the reading width and the full width', (tester) async {
      for (final width in const [680.0, 1072.0, 320.0]) {
        await pumpSection(tester, section, width: width);
        await settle(tester);
        expect(tester.takeException(), isNull, reason: 'width $width');
      }
    });

    testWidgets('paragraphs() makes one paragraph block each', (tester) async {
      final plain = TextSection.paragraphs(title: 'T', paragraphs: const ['One', 'Two']);
      await pumpSection(tester, plain);
      expect(plain.blocks(tester.element(find.byType(Column).first)), hasLength(2));
      expect(plain.title, 'T');
      expect(plain.kind, 'text');
    });
  });
}

/// A context for sections that only read data from it.
class _FakeContext extends Fake implements BuildContext {}
