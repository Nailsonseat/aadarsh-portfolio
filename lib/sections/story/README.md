# Story sections (boards 01 to 11)

Words, context and people: the sections a project write-up is mostly made of.
Spec: `design/03-sections/CompStory.dc.html`. Every section here is plain,
`const`-able data: build it once in a project's `sections` list and the page
asks it for its blocks when it is shown. Samples of all of them, in the colours
of the project each board borrows, are in [`story_samples.dart`](story_samples.dart)
and in the section gallery (`#/sections`).

```dart
Project(
  title: 'Example',
  // ...
  sections: [
    TextSection(title: 'Description', content: [Para('What it is, in a paragraph.')]),
    TakeawaysSection(points: ['The problem', 'What I built', 'The result']),
    QuoteSection(quote: 'Ship the boring version first.', attribution: 'my notes'),
  ],
)
```

## Rules that hold for every section

- **`title`** (optional, on every section) is the heading above the section and
  its row in the table of contents. Leave it empty for a section that belongs
  to the one before it (a pull quote or a callout under "Results"): it gets no
  heading, no row, and sits close to the section above.
- **Width.** All Story sections are blocks of reading width (680px at most).
  They are not media blocks, so on a wide screen they stay in the text column.
- **Colours** come from the project: soft washes and strong shapes from its
  palette (`ProjectColors.of(context)`). Nothing to configure.
- **Motion.** Entrances play once, when the block first scrolls into view, and
  are shown in their final state at once when the system asks for reduced
  motion.
- **Inline markup.** Body copy (the text of a callout, a takeaway point, a
  problem or solution detail, an FAQ answer, a step detail and the award's
  detail line) can carry `**bold**`, `*italic*`, `` `code` `` and
  `[label](https://url)`. Use `\*`, `` \` `` or `\[` for the character itself.
  Text with none of these is shown as it is, brackets and all
  (`[One line of detail]`). Headlines, questions and quotes are plain text.
- **Empty and minimal content** is fine: one item, no optional lines, or no
  items at all lays out without errors from 320px to 1072px.

---

## 01 Rich text: `TextSection`

[`../text_section.dart`](../text_section.dart), inline markup in
[`../text_markup.dart`](../text_markup.dart).

The workhorse for everything that is words: paragraphs, sub-headings, bulleted
and numbered lists, with bold, italic, code and links inside. Bullets are small
shapes in the project's colour; a nested list alternates circle and square.
Every paragraph, heading and list is its own block, so a long write-up moves
past the table of contents piece by piece; paragraphs rise 16px as they enter.

```dart
TextSection(
  title: 'How the matching works',
  content: [
    Para(
      'Each request goes through a **two-step filter**. We first narrow by '
      '`category_id`, then rank with the model. More in the '
      '[evaluation notes](https://example.com).',
    ),
    SubHeading('Ranking'),
    Bullets([
      ListItem('Score each candidate', children: [ListItem('Distance first, price second')]),
      ListItem('Keep the top ten'),
    ]),
    Numbered.of(['Collect', 'Filter', 'Rank']),
  ],
)

// Only paragraphs:
TextSection.paragraphs(title: 'Description', paragraphs: ['First.', 'Second.'])
```

Blocks: `Para(markup)`, `SubHeading(text, level: 3 | 4)`, `Bullets` and `Numbered`
(`.of(List<String>)` for items without nested lists, or `ListItem(markup,
children: [...])`). Notes: a sub-heading gets room above it and little below;
links open in a new tab and turn cobalt on hover.

## 02 Pull quote: `QuoteSection`

One sentence worth remembering, on a soft card with a strong circle in the
corner. Use it once per page at most.

```dart
QuoteSection(
  quote: 'Ship the boring version first.',
  attribution: 'my notes', // optional
)
```

The card rises, the circle pops with a spring.

## 03 Callouts: `CalloutSection`

A side note that does not break the flow, in three kinds, each with its own
wash and shape: `note` (blue circle), `lesson` (amber tile), `caveat` (red
triangle). One section per callout. The field is `callout`, not `kind`
(`ProjectSection.kind` is the table of contents label).

```dart
CalloutSection(
  callout: CalloutKind.caveat,
  text: 'The scraper breaks whenever the shop changes its markup. See the '
      '[issue](https://example.com/issues/12).',
)

CalloutSection(
  callout: CalloutKind.lesson,
  heading: 'What I would do differently', // replaces "Lesson learned"; '' hides it
  text: 'Write the schema before the first screen.',
)
```

Callouts rise in order as they come into view.

## 04 Key takeaways: `TakeawaysSection`

The TL;DR at the top of a long write-up: three to five numbered points on a
soft card with a quarter circle in the corner.

```dart
TakeawaysSection(
  points: [
    'Teachers lose most of their week to admin work.',
    'I built an app that automates attendance and grading.',
    'Two schools used it for a full term.',
  ],
  label: 'In short', // default; '' hides it
)
```

The points rise 80ms apart.

## 05 Problem and solution: `SplitSection`

Two cards joined by an arrow. Side by side when there is room (about 470px),
stacked with a down arrow on a phone.

```dart
SplitSection(
  problem: 'Teachers spend only 19% of their time teaching',
  problemDetail: 'The rest goes to forms, attendance and reports.',
  solution: 'One app that takes the admin work off them',
  solutionDetail: 'Attendance and reports come from one tap.',
)
```

The problem rises, the arrow pops, the solution follows 450ms later. The detail
lines are optional.

## 06 FAQ: `FaqSection`

Questions people actually ask about the project. One answer is open at a time;
tapping the open one closes it. The first starts open (`initiallyOpen: -1` for
none).

```dart
FaqSection(
  items: [
    FaqItem(
      question: 'Why Flutter and not React Native?',
      answer: 'One codebase for the app and the website, and I already knew Dart.',
    ),
    FaqItem(question: 'Is it still running?', answer: 'Yes, [live here](https://example.com).'),
  ],
)
```

Accessibility: every question is a button (Tab, then Enter or Space) that tells
screen readers whether it is expanded. The answer eases open (450ms) and the
plus turns into an x with a spring; with reduced motion both are instant.

## 07 Feedback quote: `TestimonialSection`

What a judge, mentor, client or user said, on a white card with an avatar. Use
the exact words, never a paraphrase.

```dart
TestimonialSection(
  name: 'Jane Doe',
  role: 'Mentor, Example Labs',
  quote: 'The cleanest demo of the day.', // quotation marks are added
  photo: 'lib/assets/images/project_images/example/jane.jpg', // optional
  initials: 'JD', // optional; defaults to the first letters of the name
)
```

Without a photo the avatar shows the initials on the project's soft colour. The
card rises and the avatar pops.

## 08 Process steps: `StepsSection`

How you went from idea to result, in three to five steps: numbered badges on a
connector line. On a column too narrow for the steps in a row (under 120px each)
they stack and the line runs down the left.

```dart
StepsSection(
  steps: [
    StepItem(title: 'Research', detail: 'Talked to six teachers.'),
    StepItem(title: 'Prototype', detail: 'A clickable first version.'),
    StepItem(title: 'Ship'), // the detail is optional
  ],
)
```

The line draws first, then each step rises 120ms apart. The badges cycle
through four shapes and colours.

## 09 Project timeline: `TimelineSection`

Dates and milestones on a dashed rail, such as the rounds of a hackathon. The
first dot is soft, the last is ink (the outcome), the ones between are strong.

```dart
TimelineSection(
  items: [
    TimelineItem(when: 'Aug 2023', what: 'Problem statement released'),
    TimelineItem(when: 'Sep 2023', what: 'Internal round: 1st, 78.33 points'),
    TimelineItem(when: 'Dec 2023', what: 'Grand finale'),
  ],
)
```

The rail draws down and each milestone rises as it is reached. An empty `when`
leaves the date line out.

## 10 Team: `TeamSection`

Who built it with you, as a row of cards. The card with `isYou: true` is
outlined so roles are clear. Hovering a card morphs its avatar's shape.

```dart
TeamSection(
  members: [
    TeamMember(name: 'Aadarsh', role: 'presenter', isYou: true),
    TeamMember(name: 'Asha', role: 'design'),
    TeamMember(name: 'Ravi', role: 'backend', photo: 'lib/assets/images/example/ravi.jpg'),
  ],
)
```

Avatars without a `photo` are plain shapes. By default your own is an amber
circle and the others cycle through tile, quarter and circle in sky, blush,
aqua, butter and lilac, starting with the first member who is not you; set
`shape` (`AvatarShape`) or `color` on a member to choose. The cards pop in 80ms
apart and wrap onto more rows when the column is narrow.

## 11 Award: `AwardSection`

A result worth celebrating, shown once, near the top or in the results.

```dart
AwardSection(
  rank: '1st', // printed on the medal; a long one such as 'Finalist' shrinks to fit
  event: 'Smart India Hackathon 2023 | internal round', // optional
  headline: 'First place, 78.33 points',
  detail: 'Team 404 Founders | I gave the presentation', // optional
)
```

The medal swings in with a spring, a shine sweeps across it twice, then the
words rise. The card is a light tint of the project's soft colour and the medal
is its strong colour; with reduced motion the medal is simply there, no shine.
