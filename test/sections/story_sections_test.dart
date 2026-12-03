import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_website/sections/project_section.dart';
import 'package:portfolio_website/sections/story/award_section.dart';
import 'package:portfolio_website/sections/story/callout_section.dart';
import 'package:portfolio_website/sections/story/faq_section.dart';
import 'package:portfolio_website/sections/story/quote_section.dart';
import 'package:portfolio_website/sections/story/split_section.dart';
import 'package:portfolio_website/sections/story/steps_section.dart';
import 'package:portfolio_website/sections/story/story_samples.dart';
import 'package:portfolio_website/sections/story/takeaways_section.dart';
import 'package:portfolio_website/sections/story/team_section.dart';
import 'package:portfolio_website/sections/story/testimonial_section.dart';
import 'package:portfolio_website/sections/story/timeline_section.dart';

import 'section_harness.dart';

/// Runs entrances to the end. A delayed entrance starts its animation from a
/// timer, and an animation's first frame only starts its clock, so a single
/// long pump leaves delayed ones at the beginning.
Future<void> settleAll(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(seconds: 2));
  }
}

void main() {
  expectSamplesLayOut(storySamples);

  testWidgets('every Story section returns a block and a table of contents kind', (tester) async {
    for (final sample in storySamples()) {
      expect(sample.section.kind, isNotEmpty, reason: sample.className);
    }
  });

  group('QuoteSection', () {
    testWidgets('shows the quote and who said it', (tester) async {
      await pumpSection(tester, const QuoteSection(quote: 'Ship it.', attribution: 'my notes'));
      await settleAll(tester);
      expect(find.text('Ship it.'), findsOneWidget);
      expect(find.text('my notes'), findsOneWidget);
    });

    testWidgets('shows its final state straight away with reduced motion', (tester) async {
      await pumpSection(tester, const QuoteSection(quote: 'Ship it.'), reducedMotion: true);
      expect(find.text('Ship it.'), findsOneWidget);
      expect(tester.widget<Opacity>(find.byType(Opacity).first).opacity, 1);
    });
  });

  group('CalloutSection', () {
    testWidgets('uses the heading of its kind', (tester) async {
      for (final (kind, heading) in [
        (CalloutKind.note, 'Note'),
        (CalloutKind.lesson, 'Lesson learned'),
        (CalloutKind.caveat, 'Caveat'),
      ]) {
        await pumpSection(tester, CalloutSection(callout: kind, text: 'Body for $heading.'));
        await settleAll(tester);
        expect(find.text(heading), findsOneWidget);
        expect(find.text('Body for $heading.'), findsOneWidget);
      }
    });

    testWidgets('a custom heading replaces the default', (tester) async {
      await pumpSection(tester, const CalloutSection(callout: CalloutKind.note, heading: 'Heads up', text: 'Body.'));
      await settleAll(tester);
      expect(find.text('Heads up'), findsOneWidget);
      expect(find.text('Note'), findsNothing);
    });
  });

  testWidgets('TakeawaysSection numbers its points', (tester) async {
    await pumpSection(tester, const TakeawaysSection(points: ['One', 'Two', 'Three']));
    await settleAll(tester);
    expect(find.text('In short'), findsOneWidget);
    for (final n in ['1', '2', '3']) {
      expect(find.text(n), findsOneWidget);
    }
    expect(find.text('Three'), findsOneWidget);
  });

  group('SplitSection', () {
    const split = SplitSection(problem: 'Slow', problemDetail: 'Very slow', solution: 'Fast');

    testWidgets('puts the cards side by side with a right arrow when there is room', (tester) async {
      await pumpSection(tester, split);
      await settleAll(tester);
      expect(find.text('→'), findsOneWidget);
      final problem = tester.getTopLeft(find.text('Slow'));
      final solution = tester.getTopLeft(find.text('Fast'));
      expect(problem.dy, solution.dy);
      expect(problem.dx, lessThan(solution.dx));
    });

    testWidgets('stacks the cards with a down arrow on a phone', (tester) async {
      await pumpSection(tester, split, width: 320);
      await settleAll(tester);
      expect(find.text('↓'), findsOneWidget);
      expect(tester.getTopLeft(find.text('Slow')).dy, lessThan(tester.getTopLeft(find.text('Fast')).dy));
      expect(tester.getTopLeft(find.text('Slow')).dx, tester.getTopLeft(find.text('Fast')).dx);
    });
  });

  group('FaqSection', () {
    const faq = FaqSection(
      items: [
        FaqItem(question: 'First?', answer: 'Answer one.'),
        FaqItem(question: 'Second?', answer: 'Answer two.'),
      ],
    );

    testWidgets('starts with the first answer open', (tester) async {
      await pumpSection(tester, faq);
      expect(find.text('Answer one.'), findsOneWidget);
      expect(find.text('Answer two.'), findsNothing);
    });

    testWidgets('opening another answer closes the first, tapping the open one closes it', (tester) async {
      await pumpSection(tester, faq);
      await tester.tap(find.text('Second?'));
      await tester.pumpAndSettle();
      expect(find.text('Answer two.'), findsOneWidget);
      expect(find.text('Answer one.'), findsNothing);

      await tester.tap(find.text('Second?'));
      await tester.pumpAndSettle();
      expect(find.text('Answer two.'), findsNothing);
      expect(find.text('Answer one.'), findsNothing);
    });

    testWidgets('the answer eases shut instead of vanishing at once', (tester) async {
      await pumpSection(tester, faq);
      double listHeight() => tester.getSize(find.byType(Column).first).height;
      final open = listHeight();
      await tester.tap(find.text('First?'));
      await tester.pump(); // an animation's first frame starts its clock
      await tester.pump(const Duration(milliseconds: 60));
      final during = listHeight();
      await tester.pumpAndSettle();
      final closed = listHeight();
      expect(during, lessThan(open));
      expect(during, greaterThan(closed));
    });

    testWidgets('opens instantly with reduced motion', (tester) async {
      await pumpSection(tester, faq, reducedMotion: true);
      await tester.tap(find.text('Second?'));
      await tester.pump();
      expect(find.text('Answer two.'), findsOneWidget);
    });
  });

  group('TestimonialSection', () {
    testWidgets('shows the quote in quotation marks, the name, the role and initials', (tester) async {
      await pumpSection(
        tester,
        const TestimonialSection(name: 'Asha Rao', role: 'Judge, IIT Madras', quote: 'Clear and bold.'),
      );
      await settleAll(tester);
      expect(find.text('“Clear and bold.”'), findsOneWidget);
      expect(find.textContaining('Judge, IIT Madras', findRichText: true), findsOneWidget);
      expect(find.text('AR'), findsOneWidget);
    });

    test('initials ignore brackets and stop at two letters', () {
      expect(TestimonialSection.initialsOf('Asha Rao'), 'AR');
      expect(TestimonialSection.initialsOf('[Name]'), 'N');
      expect(TestimonialSection.initialsOf('mary jane watson'), 'MJ');
      expect(TestimonialSection.initialsOf(''), '');
    });
  });

  group('StepsSection', () {
    const steps = StepsSection(
      steps: [
        StepItem(title: 'Research', detail: 'a'),
        StepItem(title: 'Prototype', detail: 'b'),
        StepItem(title: 'Test', detail: 'c'),
        StepItem(title: 'Ship', detail: 'd'),
      ],
    );

    testWidgets('lines the steps up in a row on the connector', (tester) async {
      await pumpSection(tester, steps);
      await settleAll(tester);
      final ys = ['Research', 'Prototype', 'Test', 'Ship'].map((t) => tester.getTopLeft(find.text(t)).dy).toSet();
      expect(ys, hasLength(1));
    });

    testWidgets('stacks the steps down a vertical rail on a phone', (tester) async {
      await pumpSection(tester, steps, width: 320);
      await settleAll(tester);
      final ys = ['Research', 'Prototype', 'Test', 'Ship'].map((t) => tester.getTopLeft(find.text(t)).dy).toList();
      expect(ys, orderedEquals([...ys]..sort()));
      expect(ys.toSet(), hasLength(4));
      expect(tester.takeException(), isNull);
    });

    testWidgets('numbers the steps', (tester) async {
      await pumpSection(tester, steps);
      await settleAll(tester);
      for (final n in ['1', '2', '3', '4']) {
        expect(find.text(n), findsOneWidget);
      }
    });
  });

  testWidgets('TimelineSection: first dot is soft, last is ink, the ones between are strong', (tester) async {
    const palette = ProjectPalette(soft: Color(0xFFE7F6EE), strong: Color(0xFF82D0A7));
    await pumpSection(
      tester,
      const TimelineSection(
        items: [
          TimelineItem(when: 'a', what: 'Start'),
          TimelineItem(when: 'b', what: 'Middle'),
          TimelineItem(when: 'c', what: 'End'),
        ],
      ),
      palette: palette,
    );
    await settleAll(tester);
    final dots = tester
        .widgetList<DecoratedBox>(find.byType(DecoratedBox))
        .map((d) => d.decoration)
        .whereType<BoxDecoration>()
        .where((d) => d.shape == BoxShape.circle && d.boxShadow != null)
        .map((d) => d.color)
        .toList();
    expect(dots, [palette.soft, palette.strong, const Color(0xFF16161D)]);
    expect(find.text('Middle'), findsOneWidget);
  });

  group('TeamSection', () {
    const team = TeamSection(
      members: [
        TeamMember(name: 'Aadarsh', role: 'presenter', isYou: true),
        TeamMember(name: 'Sam', role: 'backend'),
        TeamMember(name: 'Lee', role: 'design'),
      ],
    );

    testWidgets('outlines only your own card', (tester) async {
      await pumpSection(tester, team);
      await settleAll(tester);
      final outlined = tester
          .widgetList<DecoratedBox>(find.byType(DecoratedBox))
          .map((d) => d.decoration)
          .whereType<BoxDecoration>()
          .where((d) => d.border is Border && (d.border! as Border).top.width == 2)
          .length;
      expect(outlined, 1);
      expect(find.text('presenter'), findsOneWidget);
    });

    testWidgets('hovering a card morphs its avatar', (tester) async {
      await pumpSection(tester, team);
      await settleAll(tester);
      double cornerOfFirstAvatar() {
        final avatar = tester.widgetList<ClipRRect>(find.byType(ClipRRect)).first;
        return (avatar.borderRadius as BorderRadius).topLeft.x;
      }

      expect(cornerOfFirstAvatar(), 28);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.text('Aadarsh')));
      await tester.pumpAndSettle();
      expect(cornerOfFirstAvatar(), 16);
      await mouse.moveTo(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(cornerOfFirstAvatar(), 28);
    });

    testWidgets('wraps onto more rows when there are many members and little room', (tester) async {
      await pumpSection(tester, team, width: 320);
      await settleAll(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('Lee'), findsOneWidget);
    });
  });

  group('AwardSection', () {
    const award = AwardSection(rank: '1st', event: 'SIH | internal', headline: 'First place', detail: 'Team 404');

    testWidgets('shows the medal and the words', (tester) async {
      await pumpSection(tester, award);
      await settleAll(tester);
      expect(find.text('1st'), findsOneWidget);
      expect(find.text('First place'), findsOneWidget);
      expect(find.text('SIH | internal'), findsOneWidget);
      expect(find.text('Team 404'), findsOneWidget);
    });

    testWidgets('a shine band sweeps across the medal, then is gone', (tester) async {
      Finder shine() => find.byWidgetPredicate((w) => w is Positioned && w.width == 30 && w.top == -20);
      await pumpSection(tester, award);
      await tester.pump(const Duration(milliseconds: 1800));
      expect(shine(), findsOneWidget);
      await settleAll(tester);
      await tester.pump(const Duration(seconds: 2));
      expect(shine(), findsNothing);
    });

    testWidgets('has no shine and shows the medal at once with reduced motion', (tester) async {
      await pumpSection(tester, award, reducedMotion: true);
      await tester.pump(const Duration(milliseconds: 1800));
      expect(find.byWidgetPredicate((w) => w is Positioned && w.width == 30 && w.top == -20), findsNothing);
      expect(find.text('1st'), findsOneWidget);
    });
  });
}
