# Project page sections

A project page is a list of sections. Each of the 43 section types in the
design (`design/03-sections/Comp*.dc.html`) is a plain Dart class that extends
[`ProjectSection`](project_section.dart): build it once, `const` where you can,
and put it in any project's `sections` list. Nothing in a section knows which
project it is in; its colours come from the project's palette
(`ProjectColors.of(context)`) and its width from the page.

```dart
import 'package:portfolio_website/sections/eng/stack_section.dart';
import 'package:portfolio_website/sections/text_section.dart';

List<ProjectSection> mySections() => [
  const TextSection(title: 'Description', content: [Para('What it is, in a paragraph.')]),
  const StackSection(
    title: 'Tech stack',
    items: [StackItem(name: 'Flutter', role: 'App UI', url: 'https://flutter.dev')],
  ),
];
```

Where a project's own sections live: one file per project in
[`lib/content/`](../content), a function that returns its `List<ProjectSection>`,
wired into `lib/all_projects.dart`. Copy one of those files to start a new page.

## The four families

Each family has its own README with every section's fields, an example and the
limits it was tested to (320px phone to the 1072px column).

| Family | Boards | Folder | What is in it |
| --- | --- | --- | --- |
| Story | 01 to 11 | [`story/`](story/README.md) | Rich text, pull quote, callouts, takeaways, problem and solution, FAQ, feedback quote, process steps, timeline, team, award |
| Media | 12 to 23 | [`media/`](media/README.md) | Slide deck, document, image, gallery, before and after, video, phone screens, browser screenshot, looping demo, audio, mosaic, embed |
| Data | 24 to 32 | [`data/`](data/README.md) | Stat tiles, bar chart, line chart, donut, confusion matrix, leaderboard, results table, score gauge, dataset card |
| Engineering | 33 to 43 | [`eng/`](eng/README.md) | Code, architecture, tech stack, API endpoints, data model, terminal, features, roles, links and repo, version changes, tabs |

Board 01, rich text, is `TextSection` ([`text_section.dart`](text_section.dart));
its inline markup (`**bold**`, `*italic*`, `` `code` ``, `[label](url)`) is
parsed by [`text_markup.dart`](text_markup.dart) and also works in the body
copy of the other Story sections.

## Rules every section follows

- **`title`** is optional. A titled section gets a heading and a row in the
  table of contents; an untitled one continues the section before it (no
  heading, no row, a smaller gap above).
- **Width.** Reading sections (all of Story, plus the donut, leaderboard,
  gauge, dataset card, code, endpoints, terminal, changelog, document and audio)
  stay in the 680px text column. The other media blocks and the wide data and engineering ones
  (stat tiles, bar and line charts, matrix, results table, architecture, stack,
  schema, features, roles, links, tabs) use the wider column beside the table
  of contents on a desktop screen and the full width on a phone. Each family
  README says which is which.
- **Motion** plays once when the block first scrolls into view, and is skipped
  when the system asks for reduced motion.
- **Minimal data is fine.** One item, no optional fields, or an empty list lays
  out without errors.
- **No project knowledge, no network.** Assets are Flutter asset paths declared
  in `pubspec.yaml`; links open in a new tab.

## Seeing and testing them

- **Gallery.** `/#/sections` shows every section with sample data in the
  colours of the project each board borrows. It is on in debug builds and in
  release builds made with `--dart-define=SECTION_GALLERY=true`.
- **Reuse tests.** `test/sections/{story,media,data,eng}_reuse_test.dart` put
  each section into a project of another colour with minimal, typical and
  extreme data at 320 to 1072px.
- **Project content.** `test/content/projects_test.dart` checks every asset a
  project's content names exists and is declared in the pubspec, and that each
  project page scrolls from top to bottom without errors.
- **Rendering a section to a PNG** for a quick look without a browser:
  `renderSectionPng` in `test/support/render_section.dart`.
