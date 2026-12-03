# Engineering sections (boards 33 to 43)

How a thing is built: code, architecture, stack, API, data model, terminal
output, features, roles, links, version changes, and tabs that hold other
sections. Spec: `design/03-sections/CompEng.dc.html`. Every section here is
plain, `const`-able data: put it in a project's `sections` list and the page
asks it for its blocks when it is shown. No controller, timer or player exists
until then. Samples of all of them are in [`eng_samples.dart`](eng_samples.dart)
and in the section gallery (`#/sections`).

```dart
import 'package:portfolio_website/sections/eng/code_section.dart';
import 'package:portfolio_website/sections/eng/stack_section.dart';

Project(
  title: 'Example',
  // ...
  sections: [
    StackSection(
      title: 'Tech stack',
      items: [StackItem(name: 'Flutter', role: 'App UI', asset: 'lib/assets/icons/tech_stack/flutter.svg')],
    ),
    CodeSection(title: 'Key wrapping', files: [CodeFile(name: 'vault.dart', code: 'final key = await rsa.decrypt(w);')]),
  ],
)
```

## Rules that hold for every section

- **`title`** (optional, on every section) is the heading above the section and
  its row in the table of contents. Leave it empty for a section that belongs to
  the one before it.
- **Width.** Code, Endpoints, Terminal and Version changes are blocks of reading
  width (680px at most). Diagram, Tech stack, Data model, Features, Roles, Links
  and Tabs are media blocks: they fill the column and scale between the narrow
  column beside the table of contents and the full width below it.
- **Colours** come from the project (`ProjectColors.of(context)`): soft washes
  and strong shapes. Most items also take their own `color` to override one.
- **Motion.** Entrances play once, when the section first scrolls into view.
  With reduced motion (system setting) everything is drawn in its final state at
  once: no entrance, no travelling dots, no typing; the tab pill and button
  states switch instantly.
- **Sideways scrolling, never overflow.** Code, Terminal and the Roles table
  scroll horizontally when their content is wider than the column. Everything
  else wraps text. From 320px to 1072px nothing overflows.
- **Minimal and long content** is fine: one item, no optional lines, text far
  longer than the board shows, or no items at all (an empty section draws
  nothing) lay out without errors.
- **Keyboard and screen readers.** Anything you can press (tabs, Copy, links) is
  a tab stop, activates with Enter or Space and shows a cobalt focus ring. The
  non-interactive pictures (Diagram, Data model, Terminal) read as one sentence.
- **No sample data lives in the widgets.** Everything shown comes from the
  section's fields.

---

## 33 Code: `CodeSection`

[`code_section.dart`](code_section.dart), colouring in
[`code_highlighter.dart`](code_highlighter.dart).

A short, meaningful snippet in a dark card, with one tab per file when the same
idea exists in several. A Copy button copies the file that is open. The language
is coloured from the file name (`.dart`, `.py`, `.js`, `.ts`, `.json`, `.yaml`,
`.sql`, `.sh`, `.cpp`; anything else is shown plain) or from `CodeFile.language`.

```dart
CodeSection(
  title: 'Key wrapping',
  files: [
    CodeFile(name: 'vault.dart', code: 'final key = await rsa.decrypt(wrapped);'),
    CodeFile(name: 'schema.sql', code: 'create table users (id uuid primary key);'),
    CodeFile(name: 'notes.txt', code: 'plain text', language: CodeLanguage.plain),
  ],
)
```

- Long lines scroll sideways; so do the tabs when there are many or the names are
  long. A single file still shows its tab, which doubles as the caption.
- Switching file cross-fades (150ms). Copy turns aqua and reads "Copied" for
  1.6 seconds.
- The code is one text for screen readers; the tab bar is a tab list and the open
  tab is marked selected.
- Not for pages of code: a snippet is a few lines. Link the repository instead
  ([Links](#41-links-and-repo-linkssection)).

## 34 Architecture: `DiagramSection`

[`diagram_section.dart`](diagram_section.dart)

The system in one picture: boxes for services and lines for how data moves.

```dart
DiagramSection(
  nodes: [
    DiagramNode(kind: 'client', name: 'Flutter app', detail: 'Riverpod'),
    DiagramNode(kind: 'api', name: 'Node.js', detail: 'Express'),
    DiagramNode(kind: 'data', name: 'MongoDB', shape: DiagramShape.store),
  ],
  links: [DiagramLink(label: 'REST'), DiagramLink(label: 'query')],
  note: 'Auth: Firebase | sits beside the API',
)
```

- `links` has one entry per gap (`nodes.length - 1`); a missing one is a plain
  line. `note` is the dashed pill underneath, for something beside the chain.
- Boxes pop in left to right, the lines draw, and a dot travels each line three
  times, then rests at the start. Reduced motion: the dot never travels.
- Boxes sit in a row when the column fits `120px` per box and `72px` per line,
  otherwise they stack with vertical lines (on a phone).
- Screen readers get the whole diagram as one sentence
  (`DiagramSection.description`): "Flutter app Riverpod, sends REST to, ...".
- Keep it to three to five boxes. One node and an empty list both draw.

## 35 Tech stack: `StackSection`

[`stack_section.dart`](stack_section.dart)

Every tool with the job it did, which says more than a row of logos.

```dart
StackSection(
  title: 'Tech stack',
  items: [
    StackItem(
      name: 'Flutter',
      role: 'Cross-platform app UI',
      asset: 'lib/assets/icons/tech_stack/flutter.svg',
      url: 'https://flutter.dev', // optional: the tile becomes a link
    ),
    StackItem(name: 'Firestore', role: 'Real-time data'), // no logo: a shape in the project colours
  ],
)
```

- **Logo.** `asset` is a Flutter asset path, SVG or raster (PNG, JPEG, WebP),
  shown in a 40px square with `BoxFit.contain`. The logos used on the site are
  in `lib/assets/icons/tech_stack/`. `logo` takes any widget instead (also 40px).
  Without either, a shape in the project colours is drawn (circle, tile,
  quarter, half in turn; `shape` and `color` override).
- **Link (`url`).** Set it and the tile is a link: it opens the address in a new
  tab, shows a pointer cursor, the border turns cobalt and a small ↗ steps up on
  hover, and it is a tab stop that opens with Enter or Space. Screen readers hear
  "Flutter: Cross-platform app UI, link to flutter.dev". An empty `url` is the
  same as none: the tile stays plain.
- Tiles rise 60ms apart: two per row in the full column, one per row on a phone.

## 36 API endpoints: `EndpointsSection`

[`endpoints_section.dart`](endpoints_section.dart)

The routes that matter, with method and one line each.

```dart
EndpointsSection(
  title: 'API',
  routes: [
    Endpoint(method: 'GET', path: '/products', what: 'List products by category'),
    Endpoint(method: 'POST', path: '/orders', what: 'Place an order'),
    Endpoint(method: 'DELETE', path: '/orders/:id', what: 'Cancel an order'),
  ],
)
```

- The method chip is coloured by what the method does: `GET` sky, `POST` aqua,
  `PUT` and `PATCH` butter, `DELETE` salmon (`Endpoint.color`).
- Rows rise 50ms apart and darken slightly on hover. Long paths and descriptions
  wrap.
- List the five or six that explain the system, not every route.

## 37 Data model: `SchemaSection`

[`schema_section.dart`](schema_section.dart)

The main tables or collections and how they link: three or four, not the whole
database.

```dart
SchemaSection(
  tables: [
    SchemaTable(name: 'users', fields: [SchemaField('id', 'uuid', key: true), SchemaField('name', 'text')]),
    SchemaTable(name: 'orders', fields: [SchemaField('id', 'uuid', key: true), SchemaField('user_id', 'fk')]),
  ],
  links: ['1:n'],
)
```

- `links` has one label per gap ("1:n", "n:m"); a missing one is a plain line.
  `key: true` marks the primary key. `SchemaTable.color` replaces the header
  colour.
- Tables sit in a row when the column fits them and stack on a phone. Tables pop
  in and the lines draw with their labels.
- One sentence for screen readers (`SchemaSection.description`): "users with id
  uuid, name text; linked 1:n to; orders with ...".

## 38 Terminal: `TerminalSection`

[`terminal_section.dart`](terminal_section.dart)

A command and its real output: a training run, a benchmark, a deploy.

```dart
TerminalSection(
  command: 'python train.py --epochs 10',
  lines: [
    TerminalLine('epoch 10/10 | loss 0.21 | val_acc 0.94'),
    TerminalLine('done in 4m 12s', highlight: true),
  ],
)
```

- `prompt` defaults to `$`. `highlight: true` colours the line that matters (the
  result).
- The command types itself once, then the lines appear 200ms apart. Reduced
  motion: all of it at once.
- **Lines never wrap.** The command and each output line scroll sideways when
  wider than the card, as in a real terminal; the card keeps its width.
- Read as one text: "Terminal. $ command. line. line." Output only: pass real
  output, not invented numbers.

## 39 Features: `FeaturesSection`

[`features_section.dart`](features_section.dart)

What the product does, as cards.

```dart
FeaturesSection(
  title: 'What it does',
  items: [
    FeatureItem(title: 'RSA-wrapped keys', text: 'Every secret has its own key.'),
    FeatureItem(title: 'Cards and notes', text: 'More than passwords.', color: AppColors.sky),
  ],
)
```

- Cards rise 60ms apart. On hover a card lifts 5px and its circle turns into a
  rounded square. They sit side by side in the full column (250px minimum per
  card) and one under the other on a phone.
- Titles and text wrap. Four to six cards read best.

## 40 Roles and permissions: `RolesSection`

[`roles_section.dart`](roles_section.dart)

Who can do what, for apps with several kinds of user.

```dart
RolesSection(
  roles: [RoleColumn(name: 'Admin'), RoleColumn(name: 'Seller'), RoleColumn(name: 'Buyer')],
  actions: [
    RoleAction('Browse products', [true, true, true]),
    RoleAction('See all statistics', [true, false, false]),
  ],
)
```

- `RoleAction.can` has one flag per role, in the order of `roles`; a missing
  flag is "cannot". A dark dot is "can", a pale one "cannot"; a legend sits
  under the table. Rows pop in one after another.
- The table keeps a minimum width (420px, 100px more per role past three) and
  **scrolls sideways** in a narrower column instead of squeezing.
- Each row is named after its action and each dot reads "Admin can" or "Admin
  cannot", so a screen reader gets "See all statistics: Admin can, Seller
  cannot, ...".

## 41 Links and repo: `LinksSection`

[`links_section.dart`](links_section.dart)

Where to see it for real. Put it last on a page, just above the next project.

```dart
LinksSection(
  links: [
    ProjectLink.repo(title: 'vaulto', url: 'https://github.com/me/vaulto', detail: 'Dart | 12 stars'),
    ProjectLink.demo(url: 'https://vaulto.example.com', detail: 'vaulto.example.com'),
    ProjectLink.store(url: 'https://play.google.com/store/apps/details?id=x', detail: '1k installs'),
  ],
)
```

- Presets: `.repo` (ink card, "GitHub"), `.demo` (soft, "Live demo"), `.store`
  (strong, "Play Store"; `label:` renames it). The plain `ProjectLink(label:,
  title:, url:, tone:, color:)` makes any other card.
- Cards share the row in **equal columns** (200px minimum per card), rise 80ms
  apart and lift on hover. They open in a new tab and are announced as links:
  "GitHub: vaulto, Dart | 12 stars".
- An empty `url` draws the card but it opens nothing and is not a tab stop.

## 42 Version changes: `ChangelogSection`

[`changelog_section.dart`](changelog_section.dart)

How the project grew, from v1 to v2 or from the hackathon build to the final one.

```dart
ChangelogSection(
  from: 'Hackathon build',
  to: 'Final',
  entries: [
    ChangelogEntry(ChangeKind.added, 'Seller dashboard'),
    ChangelogEntry(ChangeKind.changed, 'Cart moved to the server, so it survives a reinstall'),
    ChangelogEntry(ChangeKind.removed, 'Guest checkout'),
  ],
)
```

- The line between the two version pills draws, the second pill pops, then the
  rows rise 60ms apart. `ChangeKind` is `added` (pale green), `changed` (pale
  yellow) or `removed` (pale red).
- A long version label is cut with an ellipsis (a pill takes up to half the
  column) rather than pushing the line out; long entries wrap.
- Read as "From <from> to <to>" followed by "added: ...", "changed: ...".

## 43 Tabs: `TabsSection`

[`tabs_section.dart`](tabs_section.dart)

A container that holds other sections and switches between them: one tab per
role, platform or version. It keeps a long page short.

```dart
TabsSection(
  title: 'Two kinds of user',
  tabs: [
    TabEntry(
      label: 'Seller',
      sections: [
        TextSection(title: 'What sellers do', content: [Para('Lists products and ships orders.')]),
        FeaturesSection(items: [FeatureItem(title: 'Dashboard', text: 'Sales by day.')]),
      ],
    ),
    TabEntry(label: 'Buyer', soft: AppColors.sky, sections: [StatsSection(...)]),
  ],
)
```

- **Any section can go inside**, from any family (text, charts, code, images).
  Their blocks are shown one under the other, spaced as on the page: 24px, or
  the block's own `gapBefore` (so a text section keeps its tighter and looser
  gaps). Text blocks keep the reading width, media blocks fill the tab.
- **A section with a `title` shows it as a sub-heading** inside the tab. The
  page's table of contents only lists the `TabsSection` itself.
- `TabEntry.soft` and `.strong` recolour everything under that tab (the page
  colours apply when null).
- The black pill slides to the chosen tab with a spring; the new panel rises in
  and replays its sections' entrances. Tabs are 120px wide at least, wider for a
  long label, and the bar scrolls sideways if they do not fit.
- The bar is a tab list and the open tab is selected; the panel is named after
  its tab. Tabs are tab stops and open with Enter or Space.
- Only the open tab is built; the others cost nothing until chosen. A tab with
  no sections shows an empty panel, and no tabs draws nothing.

---

## Tests

[`test/sections/eng_sections_test.dart`](../../../test/sections/eng_sections_test.dart)
covers each section's behaviour and its samples at 320, 680 and 1072px.
[`test/sections/eng_reuse_test.dart`](../../../test/sections/eng_reuse_test.dart)
holds every section to the rules above: one item, long text, empty, and the
details called out in this file (stack logos and links, equal link columns, tab
spacing and sub-headings, terminal scrolling, role semantics).

## Known limits

- Code is drawn, not selectable; use Copy. Tabs and the Code file tabs are
  reached with Tab and activated with Enter or Space, not with the arrow keys.
- The terminal types by character, so an emoji in a command may flicker for a
  frame while it types.
- A very long label on a Diagram or Data model line is not shortened; it
  extends past its line. Keep line labels to a word or two.
