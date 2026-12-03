import 'package:flutter/painting.dart';

import '../project_section.dart';
import '../section_sample.dart';
import '../text_section.dart';
import 'award_section.dart';
import 'callout_section.dart';
import 'faq_section.dart';
import 'quote_section.dart';
import 'split_section.dart';
import 'steps_section.dart';
import 'takeaways_section.dart';
import 'team_section.dart';
import 'testimonial_section.dart';
import 'timeline_section.dart';

// Palettes the Story board borrows from the projects.
const _smartIndia = ProjectPalette(soft: Color(0xFF80FFB1), strong: Color(0xFF00BA48));
const _acharyaSetu = ProjectPalette(soft: Color(0xFFEBDDFF), strong: Color(0xFFB388FF));
const _fossOverflow = ProjectPalette(soft: Color(0xFFC3DBF7), strong: Color(0xFF4075E6));
const _groceryMandi = ProjectPalette(soft: Color(0xFF9EFFDD), strong: Color(0xFF00C781));
const _classicSnake = ProjectPalette(soft: Color(0xFFE7F6EE), strong: Color(0xFF82D0A7));
const _shellAi = ProjectPalette(soft: Color(0xFFFFE98C), strong: Color(0xFFFF584F));

/// The Story boards' sections (design/03-sections/CompStory) with their
/// sample content. Each one is shown in the colours of a different project.
List<SectionSample> storySamples() => const [
  SectionSample(
    number: 1,
    name: 'Rich text',
    className: 'TextSection',
    palette: _fossOverflow,
    section: TextSection(
      content: [
        SubHeading('How the matching works'),
        Para(
          'Each request goes through a **two-step filter**. We first narrow by `category_id`, '
          'then rank with the model. More in the [evaluation notes](https://example.com).',
        ),
        Bullets([
          ListItem(
            "Bullets are small shapes in the project's colour",
            children: [ListItem('Nested lists alternate circle and square')],
          ),
          ListItem('Links, *italic* and `code` work inside list items too'),
        ]),
      ],
    ),
  ),
  SectionSample(
    number: 2,
    name: 'Pull quote',
    className: 'QuoteSection',
    palette: _shellAi,
    section: QuoteSection(
      quote: '[A sentence that sums up what this project taught you.]',
      attribution: '[Who said it, or "my notes"]',
    ),
  ),
  SectionSample(
    number: 3,
    name: 'Callouts: note',
    className: 'CalloutSection(note)',
    palette: _fossOverflow,
    section: CalloutSection(callout: CalloutKind.note, text: 'Extra context the reader can skip.'),
  ),
  SectionSample(
    number: 3,
    name: 'Callouts: lesson',
    className: 'CalloutSection(lesson)',
    palette: _fossOverflow,
    section: CalloutSection(callout: CalloutKind.lesson, text: "What you'd do differently next time."),
  ),
  SectionSample(
    number: 3,
    name: 'Callouts: caveat',
    className: 'CalloutSection(caveat)',
    palette: _fossOverflow,
    section: CalloutSection(callout: CalloutKind.caveat, text: 'A limit or known issue, stated plainly.'),
  ),
  SectionSample(
    number: 4,
    name: 'Key takeaways',
    className: 'TakeawaysSection',
    palette: _acharyaSetu,
    section: TakeawaysSection(
      points: ['[The problem, in one line]', '[What you built]', '[The result or what you learned]'],
    ),
  ),
  SectionSample(
    number: 5,
    name: 'Problem and solution',
    className: 'SplitSection',
    palette: _acharyaSetu,
    section: SplitSection(
      problem: 'Teachers spend only 19% of their time teaching',
      problemDetail: '[One line of detail]',
      solution: 'One app that takes the admin work off them',
      solutionDetail: '[One line of detail]',
    ),
  ),
  SectionSample(
    number: 6,
    name: 'FAQ',
    className: 'FaqSection',
    palette: _fossOverflow,
    section: FaqSection(
      items: [
        FaqItem(question: 'Why Flutter and not React Native?', answer: '[Your real reason, in two sentences.]'),
        FaqItem(question: 'What would you change now?', answer: '[One honest improvement.]'),
        FaqItem(question: 'Is it still running?', answer: '[Status and link, if any.]'),
      ],
    ),
  ),
  SectionSample(
    number: 7,
    name: 'Feedback quote',
    className: 'TestimonialSection',
    palette: _groceryMandi,
    section: TestimonialSection(
      name: '[Name]',
      role: '[Role, organisation]',
      quote: '[Exact words from the judge or mentor.]',
      initials: 'JN',
    ),
  ),
  SectionSample(
    number: 8,
    name: 'Process steps',
    className: 'StepsSection',
    palette: _shellAi,
    section: StepsSection(
      steps: [
        StepItem(title: 'Research', detail: '[What you looked into]'),
        StepItem(title: 'Prototype', detail: '[First version]'),
        StepItem(title: 'Test', detail: '[Who tried it]'),
        StepItem(title: 'Ship', detail: '[Where it went]'),
      ],
    ),
  ),
  SectionSample(
    number: 9,
    name: 'Project timeline',
    className: 'TimelineSection',
    palette: _classicSnake,
    section: TimelineSection(
      items: [
        TimelineItem(when: '[Date]', what: 'Problem statement released'),
        TimelineItem(when: '[Date]', what: 'Internal round: 1st, 78.33 points'),
        TimelineItem(when: '[Date]', what: '[Next round]'),
        TimelineItem(when: '[Date]', what: '[Outcome]'),
      ],
    ),
  ),
  SectionSample(
    number: 10,
    name: 'Team',
    className: 'TeamSection',
    palette: _smartIndia,
    section: TeamSection(
      members: [
        TeamMember(name: 'Aadarsh', role: 'presenter', isYou: true),
        TeamMember(name: '[Name]', role: '[role]'),
        TeamMember(name: '[Name]', role: '[role]'),
        TeamMember(name: '[Name]', role: '[role]'),
      ],
    ),
  ),
  SectionSample(
    number: 11,
    name: 'Award',
    className: 'AwardSection',
    palette: _smartIndia,
    section: AwardSection(
      rank: '1st',
      event: 'Smart India Hackathon 2023 | internal round',
      headline: 'First place, 78.33 points',
      detail: 'Team 404 Founders | I gave the presentation',
    ),
  ),
];
