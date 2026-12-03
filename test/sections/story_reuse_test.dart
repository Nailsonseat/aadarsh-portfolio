import 'dart:ui' show Tristate;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_website/sections/project_section.dart';
import 'package:portfolio_website/sections/story/award_section.dart';
import 'package:portfolio_website/sections/story/callout_section.dart';
import 'package:portfolio_website/sections/story/faq_section.dart';
import 'package:portfolio_website/sections/story/quote_section.dart';
import 'package:portfolio_website/sections/story/split_section.dart';
import 'package:portfolio_website/sections/story/steps_section.dart';
import 'package:portfolio_website/sections/story/takeaways_section.dart';
import 'package:portfolio_website/sections/story/team_section.dart';
import 'package:portfolio_website/sections/story/testimonial_section.dart';
import 'package:portfolio_website/sections/story/timeline_section.dart';
import 'package:portfolio_website/sections/text_section.dart';

import '../support/render_section.dart' show loadAppFonts;
import 'section_harness.dart';

/// A long sentence and an unbreakable word, to push every layout.
const _long =
    'This is a deliberately long sentence that keeps going so it has to wrap over many lines on a narrow phone '
    'screen, and then ends with Pneumonoultramicroscopicsilicovolcanoconiosis-and-then-some-more-characters.';

/// Every Story section with one item of minimal content, and with long content.
Map<String, ProjectSection> _sections() => {
  'TextSection min': const TextSection(content: [Para('Hi')]),
  'TextSection long': const TextSection(
    title: _long,
    content: [
      SubHeading(_long),
      Para(_long),
      Bullets([
        ListItem(_long, children: [ListItem(_long)]),
      ]),
      Numbered([ListItem(_long)]),
    ],
  ),
  'QuoteSection min': const QuoteSection(quote: 'Hi'),
  'QuoteSection long': const QuoteSection(quote: _long, attribution: _long),
  'CalloutSection min': const CalloutSection(callout: CalloutKind.note, text: 'Hi'),
  'CalloutSection long': const CalloutSection(callout: CalloutKind.caveat, heading: _long, text: _long),
  'TakeawaysSection min': const TakeawaysSection(points: ['Hi']),
  'TakeawaysSection long': const TakeawaysSection(label: _long, points: [_long, _long, _long, _long, _long]),
  'SplitSection min': const SplitSection(problem: 'A', solution: 'B'),
  'SplitSection long': const SplitSection(problem: _long, problemDetail: _long, solution: _long, solutionDetail: _long),
  'FaqSection min': const FaqSection(
    items: [FaqItem(question: 'Why?', answer: 'Because.')],
  ),
  'FaqSection long': const FaqSection(
    items: [
      FaqItem(question: _long, answer: _long),
      FaqItem(question: _long, answer: _long),
    ],
  ),
  'TestimonialSection min': const TestimonialSection(name: 'A', role: 'B', quote: 'C'),
  'TestimonialSection long': const TestimonialSection(name: _long, role: _long, quote: _long),
  'StepsSection min': const StepsSection(steps: [StepItem(title: 'One')]),
  'StepsSection long': const StepsSection(
    steps: [
      StepItem(title: _long, detail: _long),
      StepItem(title: _long, detail: _long),
      StepItem(title: _long, detail: _long),
      StepItem(title: _long, detail: _long),
      StepItem(title: _long, detail: _long),
    ],
  ),
  'TimelineSection min': const TimelineSection(
    items: [TimelineItem(when: '', what: 'Only')],
  ),
  'TimelineSection long': const TimelineSection(
    items: [
      TimelineItem(when: _long, what: _long),
      TimelineItem(when: _long, what: _long),
    ],
  ),
  'TeamSection min': const TeamSection(
    members: [TeamMember(name: 'A', role: 'B')],
  ),
  'TeamSection long': const TeamSection(
    members: [
      TeamMember(name: _long, role: _long, isYou: true),
      TeamMember(name: _long, role: _long),
      TeamMember(name: _long, role: _long),
      TeamMember(name: _long, role: _long),
      TeamMember(name: _long, role: _long),
      TeamMember(name: _long, role: _long),
    ],
  ),
  'AwardSection min': const AwardSection(rank: '1', headline: 'Won'),
  'AwardSection long': const AwardSection(rank: 'Top 10', event: _long, headline: _long, detail: _long),
};

/// Sections with nothing in them.
Map<String, ProjectSection> _empty() => {
  'TextSection': const TextSection(content: []),
  'TakeawaysSection': const TakeawaysSection(points: []),
  'FaqSection': const FaqSection(items: []),
  'StepsSection': const StepsSection(steps: []),
  'TimelineSection': const TimelineSection(items: []),
  'TeamSection': const TeamSection(members: []),
};

void main() {
  // Real font metrics, so "fits" means fits in the browser too.
  setUpAll(loadAppFonts);

  group('lay out with minimal and long content at 320, 680 and 1072px', () {
    for (final entry in _sections().entries) {
      for (final width in const [320.0, 680.0, 1072.0]) {
        testWidgets('${entry.key} at ${width.toInt()}px', (tester) async {
          await pumpSection(tester, entry.value, width: width);
          for (var i = 0; i < 4; i++) {
            await tester.pump(const Duration(seconds: 2));
          }
          expect(tester.takeException(), isNull);
        });
      }
    }
  });

  group('lay out with nothing in them', () {
    for (final entry in _empty().entries) {
      testWidgets(entry.key, (tester) async {
        await pumpSection(tester, entry.value);
        await tester.pump(const Duration(seconds: 2));
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('show their final state at once with reduced motion', () {
    for (final entry in _sections().entries.where((e) => e.key.endsWith('min'))) {
      testWidgets(entry.key, (tester) async {
        await pumpSection(tester, entry.value, reducedMotion: true);
        // No entrance is left hidden: nothing is drawn at zero opacity.
        final hidden = tester.widgetList<Opacity>(find.byType(Opacity)).where((o) => o.opacity < 1);
        expect(hidden, isEmpty);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('inline markup in body copy', () {
    /// The tap-able link span with [text] in the first rich text containing [inText].
    TextSpan? linkNamed(WidgetTester tester, String inText, String text) {
      final paragraph = tester.renderObject<RenderParagraph>(find.textContaining(inText, findRichText: true).first);
      TextSpan? found;
      paragraph.text.visitChildren((span) {
        if (span is TextSpan && span.text == text) found = span;
        return true;
      });
      return found;
    }

    testWidgets('callout text, takeaway points, split details, FAQ answers, step details and award detail', (
      tester,
    ) async {
      const sections = <ProjectSection>[
        CalloutSection(callout: CalloutKind.note, text: 'See the [callout docs](https://x.dev) for **more**.'),
        TakeawaysSection(points: ['Read the [point docs](https://x.dev) first.']),
        SplitSection(problem: 'P', problemDetail: 'Detail with [split docs](https://x.dev).', solution: 'S'),
        FaqSection(
          items: [FaqItem(question: 'Q', answer: 'Answer with [faq docs](https://x.dev).')],
        ),
        StepsSection(
          steps: [StepItem(title: 'T', detail: 'Step with [step docs](https://x.dev).')],
        ),
        AwardSection(rank: '1', headline: 'H', detail: 'Award with [award docs](https://x.dev).'),
      ];
      const labels = ['callout docs', 'point docs', 'split docs', 'faq docs', 'step docs', 'award docs'];
      for (final (i, section) in sections.indexed) {
        await pumpSection(tester, section);
        for (var n = 0; n < 4; n++) {
          await tester.pump(const Duration(seconds: 2));
        }
        final link = linkNamed(tester, labels[i].split(' ').first, labels[i]);
        expect(link, isNotNull, reason: section.runtimeType.toString());
        expect(link!.recognizer, isA<TapGestureRecognizer>(), reason: section.runtimeType.toString());
        expect(link.style?.decoration, TextDecoration.underline);
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('text without markup is shown as it is, brackets and all', (tester) async {
      await pumpSection(tester, const CalloutSection(callout: CalloutKind.lesson, text: '[One line of detail]'));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('[One line of detail]'), findsOneWidget);
    });
  });

  group('optional parts', () {
    testWidgets('a callout with an empty heading shows only its text', (tester) async {
      await pumpSection(tester, const CalloutSection(callout: CalloutKind.note, heading: '', text: 'Body.'));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Note'), findsNothing);
      expect(find.text('Body.'), findsOneWidget);
    });

    testWidgets('takeaways with an empty label show no label', (tester) async {
      await pumpSection(tester, const TakeawaysSection(label: '', points: ['One']));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('In short'), findsNothing);
      expect(find.text('One'), findsOneWidget);
    });

    testWidgets('steps without details show only their titles', (tester) async {
      await pumpSection(
        tester,
        const StepsSection(
          steps: [
            StepItem(title: 'Plan'),
            StepItem(title: 'Build'),
          ],
        ),
      );
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Plan'), findsOneWidget);
      expect(find.text('Build'), findsOneWidget);
    });

    testWidgets('a timeline item without a date shows only what happened', (tester) async {
      await pumpSection(
        tester,
        const TimelineSection(
          items: [TimelineItem(when: '', what: 'Launched')],
        ),
      );
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Launched'), findsOneWidget);
    });

    testWidgets('a pull quote and an award work without their small lines', (tester) async {
      await pumpSection(tester, const QuoteSection(quote: 'Just this.'));
      expect(find.text('Just this.'), findsOneWidget);
      await pumpSection(tester, const AwardSection(rank: 'Top 3', headline: 'On the podium'));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('On the podium'), findsOneWidget);
    });

    testWidgets('a FAQ can start with every answer closed', (tester) async {
      await pumpSection(
        tester,
        const FaqSection(
          initiallyOpen: -1,
          items: [FaqItem(question: 'Q', answer: 'A')],
        ),
      );
      expect(find.text('Q'), findsOneWidget);
      expect(find.text('A'), findsNothing);
    });
  });

  group('FAQ questions', () {
    testWidgets('are buttons for screen readers, report whether they are open, and work with the keyboard', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpSection(
        tester,
        const FaqSection(
          items: [
            FaqItem(question: 'First?', answer: 'One.'),
            FaqItem(question: 'Second?', answer: 'Two.'),
          ],
        ),
      );
      await tester.pump(const Duration(seconds: 1));

      final first = tester.getSemantics(find.bySemanticsLabel('First?'));
      expect(first.flagsCollection.isButton, isTrue);
      expect(first.flagsCollection.isExpanded, Tristate.isTrue);
      final second = tester.getSemantics(find.bySemanticsLabel('Second?'));
      expect(second.flagsCollection.isButton, isTrue);
      expect(second.flagsCollection.isExpanded, Tristate.isFalse);

      // Tab to the second question and press Enter.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text('Two.'), findsOneWidget);
      expect(find.text('One.'), findsNothing);
      semantics.dispose();
    });
  });

  group('TeamSection default avatars', () {
    testWidgets('cycle tile, quarter, circle from the first member who is not you, as on the board', (tester) async {
      await pumpSection(
        tester,
        const TeamSection(
          members: [
            TeamMember(name: 'Me', role: 'a', isYou: true),
            TeamMember(name: 'B', role: 'b'),
            TeamMember(name: 'C', role: 'c'),
            TeamMember(name: 'D', role: 'd'),
            TeamMember(name: 'E', role: 'e'),
          ],
        ),
        width: 1072,
      );
      await tester.pump(const Duration(seconds: 4));
      final corners = tester
          .widgetList<ClipRRect>(find.byType(ClipRRect))
          .map((c) => (c.borderRadius as BorderRadius).topLeft.x)
          .toList();
      // circle (you), tile, quarter (56 at the top left), circle, tile.
      expect(corners, [28, 16, 56, 28, 16]);
    });

    testWidgets('a team without you starts the cycle at the first member', (tester) async {
      await pumpSection(
        tester,
        const TeamSection(
          members: [
            TeamMember(name: 'A', role: 'a'),
            TeamMember(name: 'B', role: 'b'),
          ],
        ),
      );
      await tester.pump(const Duration(seconds: 4));
      final corners = tester
          .widgetList<ClipRRect>(find.byType(ClipRRect))
          .map((c) => (c.borderRadius as BorderRadius).topLeft.x)
          .toList();
      expect(corners, [16, 56]);
    });
  });

  group('the examples in lib/sections/story/README.md', () {
    testWidgets('build and lay out', (tester) async {
      final examples = <ProjectSection>[
        TextSection(
          title: 'How the matching works',
          content: [
            const Para(
              'Each request goes through a **two-step filter**. We first narrow by '
              '`category_id`, then rank with the model. More in the '
              '[evaluation notes](https://example.com).',
            ),
            const SubHeading('Ranking'),
            const Bullets([
              ListItem('Score each candidate', children: [ListItem('Distance first, price second')]),
              ListItem('Keep the top ten'),
            ]),
            Numbered.of(const ['Collect', 'Filter', 'Rank']),
          ],
        ),
        TextSection.paragraphs(title: 'Description', paragraphs: const ['First.', 'Second.']),
        const QuoteSection(quote: 'Ship the boring version first.', attribution: 'my notes'),
        const CalloutSection(
          callout: CalloutKind.caveat,
          text:
              'The scraper breaks whenever the shop changes its markup. See the [issue](https://example.com/issues/12).',
        ),
        const CalloutSection(
          callout: CalloutKind.lesson,
          heading: 'What I would do differently',
          text: 'Write the schema before the first screen.',
        ),
        const TakeawaysSection(
          points: [
            'Teachers lose most of their week to admin work.',
            'I built an app that automates attendance and grading.',
            'Two schools used it for a full term.',
          ],
          label: 'In short',
        ),
        const SplitSection(
          problem: 'Teachers spend only 19% of their time teaching',
          problemDetail: 'The rest goes to forms, attendance and reports.',
          solution: 'One app that takes the admin work off them',
          solutionDetail: 'Attendance and reports come from one tap.',
        ),
        const FaqSection(
          items: [
            FaqItem(
              question: 'Why Flutter and not React Native?',
              answer: 'One codebase for the app and the website, and I already knew Dart.',
            ),
            FaqItem(question: 'Is it still running?', answer: 'Yes, [live here](https://example.com).'),
          ],
        ),
        const TestimonialSection(
          name: 'Jane Doe',
          role: 'Mentor, Example Labs',
          quote: 'The cleanest demo of the day.',
          initials: 'JD',
        ),
        const StepsSection(
          steps: [
            StepItem(title: 'Research', detail: 'Talked to six teachers.'),
            StepItem(title: 'Prototype', detail: 'A clickable first version.'),
            StepItem(title: 'Ship'),
          ],
        ),
        const TimelineSection(
          items: [
            TimelineItem(when: 'Aug 2023', what: 'Problem statement released'),
            TimelineItem(when: 'Sep 2023', what: 'Internal round: 1st, 78.33 points'),
            TimelineItem(when: 'Dec 2023', what: 'Grand finale'),
          ],
        ),
        const TeamSection(
          members: [
            TeamMember(name: 'Aadarsh', role: 'presenter', isYou: true),
            TeamMember(name: 'Asha', role: 'design'),
            TeamMember(name: 'Ravi', role: 'backend'),
          ],
        ),
        const AwardSection(
          rank: '1st',
          event: 'Smart India Hackathon 2023 | internal round',
          headline: 'First place, 78.33 points',
          detail: 'Team 404 Founders | I gave the presentation',
        ),
      ];
      for (final example in examples) {
        await pumpSection(tester, example);
        for (var i = 0; i < 4; i++) {
          await tester.pump(const Duration(seconds: 2));
        }
        expect(tester.takeException(), isNull, reason: example.runtimeType.toString());
      }
    });
  });

  group('AwardSection medal', () {
    testWidgets('keeps a long rank inside the medal by shrinking it', (tester) async {
      await pumpSection(tester, const AwardSection(rank: 'Finalist (top 10)', headline: 'H'));
      await tester.pump(const Duration(seconds: 4));
      final box = find.ancestor(of: find.text('Finalist (top 10)'), matching: find.byType(FittedBox));
      expect(tester.getSize(box).width, lessThanOrEqualTo(76));
      expect(tester.takeException(), isNull);
    });

    testWidgets('leaves a short rank at full size', (tester) async {
      await pumpSection(tester, const AwardSection(rank: '1st', headline: 'H'));
      await tester.pump(const Duration(seconds: 4));
      final box = find.ancestor(of: find.text('1st'), matching: find.byType(FittedBox));
      // No scaling needed: the box is as wide as the text.
      expect(tester.getSize(box).width, tester.getSize(find.text('1st')).width);
      expect(tester.getSize(box).width, lessThan(76));
    });
  });

  group('the Story sections are plain data', () {
    test('every one has a const constructor and builds blocks without being mounted first', () {
      // Built in a const context: this fails to compile if a constructor stops being const.
      const sections = <ProjectSection>[
        TextSection(content: [Para('a')]),
        QuoteSection(quote: 'a'),
        CalloutSection(callout: CalloutKind.note, text: 'a'),
        TakeawaysSection(points: ['a']),
        SplitSection(problem: 'a', solution: 'b'),
        FaqSection(
          items: [FaqItem(question: 'q', answer: 'a')],
        ),
        TestimonialSection(name: 'a', role: 'b', quote: 'c'),
        StepsSection(steps: [StepItem(title: 'a')]),
        TimelineSection(
          items: [TimelineItem(when: 'a', what: 'b')],
        ),
        TeamSection(
          members: [TeamMember(name: 'a', role: 'b')],
        ),
        AwardSection(rank: '1', headline: 'a'),
      ];
      expect(sections.map((s) => s.kind), everyElement(isNotEmpty));
    });
  });
}
