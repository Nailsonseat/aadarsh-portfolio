# Media sections (boards 12 to 23)

Twelve sections for pictures, video, audio and embeds. Each is a `ProjectSection`: give it plain `const`
data and put it in the list a project hands to the project page.

```dart
import 'package:portfolio_website/sections/media/device_section.dart';
import 'package:portfolio_website/sections/media/image_section.dart';

List<ProjectSection> mySections() => [
  const ImageSection(asset: '…', caption: '…'),
  const DeviceSection.phone(screens: [DeviceScreen(label: '…', asset: '…')]),
];
```

Things that are true for every section here:

- **Plain data, no sample content.** A section never invents text or pictures. The "[bracket]" sample content
  lives in `media_samples.dart` and `device_samples.dart` (used by the section gallery at `#/sections`), not in the widgets.
- **Pictures are optional.** Leave `asset` out and the section draws a labelled placeholder, so a page can be laid
  out before its screenshots exist. Asset paths are Flutter assets (`lib/assets/images/...`, declared in
  `pubspec.yaml`); PNG, JPEG and SVG all work (`SectionImage` / `AssetPicture` pick by file extension).
- **Lazy.** Pictures load when the section scrolls into view, players and iframes only when the reader presses
  play / "Load it here". Nothing is requested at page load.
- **Block width.** Sections marked *column* fill the full 1072px column (`SectionBlock(media: true)`); the
  others (*reading*) keep to the 680px reading width. Both follow the width they are given, down to 320px.
- **Motion.** Entrances play once when the section is first seen. With reduced motion (the system setting, read
  through `AppMotion.reduced`) everything shows its final state at once, nothing glides and nothing auto-plays.
- **Accessibility.** Every picture has a semantic label (the `label` you give), every control a name, and the
  decks, galleries and sliders answer the arrow keys with a visible focus ring.
- **Tests.** `test/sections/media_sections_test.dart`, `media_extra_sections_test.dart` (behaviour) and
  `media_reuse_test.dart` (one item, long text, 320 / 680 / 1072px). Look at a section without a web build with
  `renderSectionPng` from `test/support/render_section.dart`.

Shared pieces: `MediaPicture(asset:, label:, color:)` is one picture (slides, gallery, compare); `DeviceScreen`,
`MosaicTile` and `VideoChapter` (a `(label, seconds)` record) are the other small data types.

---

## 12. Slide deck: `SlidesSection` (*column*)

A pitch or presentation, one slide at a time with a filmstrip underneath. Use it for a PDF export that is meant to
be read as slides. Arrows, thumbnails, swipe and the left/right keys move the deck, and it wraps around at both ends.

```dart
const SlidesSection(
  title: 'Pitch deck',
  slides: [
    MediaPicture(label: 'Cover', asset: 'lib/assets/images/project_images/trance/login_page.png'),
    MediaPicture(label: 'The player', asset: 'lib/assets/images/project_images/trance/player_page.png'),
    MediaPicture(label: 'The admin page', asset: 'lib/assets/images/project_images/trance/admin_page.png'),
  ],
)
```

- Slides are 16:9, shown whole (`contain`). The filmstrip shows thumbnails of the pictures (a placeholder's colour,
  not its label) and scrolls sideways when there are too many for 28px each.
- One slide works (the arrows just stay put); an empty list draws nothing.

## 13. Document: `DocumentSection` (*reading*)

A report, paper or certificate to open, not to flip through: a stacked-pages card with the file's facts, opening the
file in a new tab. (It replaces the old embedded PDF viewer.)

```dart
const DocumentSection(
  title: 'Report',
  url: 'https://example.com/trance-report.pdf',
  label: 'Trance, final report',
  pages: 24,
  size: '1.2 MB',
  summary: 'Architecture, schema and the results of the user tests.',
  chapters: ['Overview', 'Architecture', 'Results'],
)
```

- Without `label` the card is named after the file in `url`; `meta:` replaces the generated "PDF | 24 pages | 1.2 MB" line.
- `chapters` become numbered chips as wide as their text. The whole card is one link (focus ring, "Open in a new tab" for
  screen readers). On a narrow column the "Open" button moves under the text.

## 14. Image: `ImageSection` (*column*)

One screenshot or photo with a caption; tap opens it full screen (hero animation, Esc closes).

```dart
const ImageSection(
  asset: 'lib/assets/images/project_images/acharya_setu/Acharya_Setu_Question_Distribution.png',
  caption: 'Teachers hand out questions as assignments, tests or exams',
  figure: 3, // "Fig. 3"; leave out for a plain caption
  natural: true,
)
```

- By default the frame is `aspectRatio` (16:10) and the picture is cropped to it (`fit` changes how).
- `natural: true` takes the shape from the picture itself once it is on screen: a portrait screenshot gets a frame
  narrower than the column (at most `maxHeight`, default 720px), centred, caption included; wide ones keep the full width.
  Use it for diagrams and phone screenshots that must not be cropped.
- `label` is the picture's accessible description for placeholders; the caption doubles as the full-screen button's name.

## 15. Gallery: `GallerySection` (*column*)

Several screens of one flow. Each image takes 82% of the strip so the next one peeks in; arrows, swipe, the keys and
a tap (full screen) all work, and it wraps at the ends. Dots underneath show where you are.

```dart
const GallerySection(
  title: 'Admin flow',
  images: [
    MediaPicture(label: 'Student entry', asset: 'lib/assets/images/project_images/foss_overflow/student_entry.png'),
    MediaPicture(label: 'View students', asset: 'lib/assets/images/project_images/foss_overflow/view_students.png'),
  ],
  aspectRatio: 16 / 10, // the whole strip; images are cropped to 82% of it
)
```

- The 82% holds at any width (the pager refits when the column changes). One image works too.
- For phone screenshots prefer `DeviceSection.phone`; the gallery is for landscape screens.

## 16. Before and after: `CompareSection` (*column*)

Drag a handle to compare an old and a new UI, raw and cleaned data, v1 and v2. The first time it scrolls into view the
handle sweeps to 30%, 70% and back so the reader sees it moves. Drag the picture, or use the arrow keys on the slider.

```dart
const CompareSection(
  title: 'The email page',
  before: MediaPicture(label: 'Old', asset: 'lib/assets/images/project_images/acharya_setu/email_old.png'),
  after: MediaPicture(label: 'New', asset: 'lib/assets/images/project_images/acharya_setu/email_new.png'),
  initial: .5,
  aspectRatio: 16 / 10,
)
```

- The Old / New tags are the pictures' `label`s. Reduced motion skips the sweep.
- For two phone screens side by side with captions, `DeviceSection.phone` with `caption: 'Old'` / `'New'` is the better fit.

## 17. Video with chapters: `VideoSection` (*column*)

A demo video with chapter chips that jump to the part the reader cares about. It shows a poster and a play button;
the YouTube player (and its controller) is created only when the reader presses play or a chapter, and closed when
the section leaves the page.

```dart
const VideoSection(
  title: 'Demo',
  videoLink: 'https://youtu.be/dQw4w9WgXcQ', // or just the id
  chapters: [('Intro', 0), ('Sign up', 42), ('Main flow', 90)], // VideoChapter = (label, seconds)
  length: Duration(minutes: 3, seconds: 20),
  poster: MediaPicture(label: 'Demo poster', asset: 'lib/assets/images/project_images/trance/player_page.png'),
)
```

- No `poster`: the video's YouTube thumbnail. No `chapters`: no chips and no progress line. `length` places the
  chapters on the progress line (without it the last one sits at 82%).
- A link that is not YouTube (Vimeo, Loom, …) opens in a new tab when play is pressed; there is no player for it.
- Very long chapter names end in an ellipsis; their full text is the chip's accessible name.

## 18. Phone screens: `DeviceSection.phone` (*column*)

Screenshots in phone frames, for the Flutter apps.

```dart
const DeviceSection.phone(
  title: 'Adding students',
  screens: [
    DeviceScreen(
      label: 'Student entry form', // what a screen reader says
      caption: 'Student Entry', // written under the phone (optional)
      asset: 'lib/assets/images/project_images/foss_overflow/student_entry.png',
    ),
    DeviceScreen(
      label: 'Multi choice role picker',
      caption: 'Multi Choice Roles',
      asset: 'lib/assets/images/project_images/foss_overflow/multi_choice_roles.png',
    ),
    DeviceScreen(
      label: 'Student list',
      caption: 'View Students',
      asset: 'lib/assets/images/project_images/foss_overflow/view_students.png',
    ),
  ],
)
```

- **1 to 5+ screens.** One phone stands alone in the middle, three fan out with the middle one larger, an even
  number fans out evenly. Phones grow with the column up to 1.6x (230px wide for a single phone) and never shrink
  below 0.8x: when they would, they wrap instead. Four phones are one row from about 500px and two rows of two on a
  320px screen; three become two and one, the lone phone centred.
- **Captions** (`DeviceScreen.caption`) are written under the phone in 12px DM Mono, as wide as the phone and
  wrapping onto more lines on narrow columns; they keep their size while the phones scale. Without one nothing is
  drawn. `showLabels: true` writes every screen's `label` as its caption (a caption of its own wins).
- **Screenshots** should be portrait phone screenshots of about 9:19.5 to 9:20, which fill the screen almost exactly
  (anything else is cropped to fill it, aligned to the top: a little at the sides for wider pictures, at the bottom
  for taller ones). They are decoded at most 720px wide and **before** the phones rise, so a phone never
  shows an empty frame; if one takes longer than 2s the phones rise anyway and the picture fades in.
- Without `asset` the phone shows a white placeholder with `label`.

## 19. Browser screenshot: `DeviceSection.browser` (*column*)

One tall full-page screenshot in a browser window. It glides up while the pointer is over it (a tap toggles it on
touch screens), so the reader sees the whole page; reduced motion keeps it at the top.

```dart
const DeviceSection.browser(
  title: 'The admin page',
  url: 'trance.example.com', // shown in the address bar
  screenshot: 'lib/assets/images/project_images/trance/admin_page.png',
  screenshotLabel: 'Dashboard with user, song and report totals',
  screenshotCaption: 'Hover to scroll through the page', // optional, under the window
)
```

- The scroll distance is measured from the real picture; `screenshotAspect` only shapes the placeholder.
- Long addresses are cut with an ellipsis in the bar.

## 20. Looping demo: `LoopSection` (*column*)

A short silent clip of one interaction, like a GIF, from `video_player`. It plays only while on screen, loops, and
always has a pause button; with reduced motion it starts paused.

```dart
const LoopSection(
  title: 'Drag and drop',
  asset: 'lib/assets/videos/drag_drop.mp4', // add the file and declare it in pubspec.yaml; or url: 'https://…'
  poster: 'lib/assets/images/project_images/trance/player_page.png', // shown until it loads
  label: 'A card being dragged from one column to another',
)
```

- With neither `asset` nor `url` it draws the board's stand-in (a dot travelling between two cards), so a page can
  be laid out first. Tests pass `videoFactory` to avoid the real player.

## 21. Audio: `AudioSection` (*reading*)

A track or recording: play / pause, a waveform that doubles as a seek bar, and the time.

```dart
const AudioSection(
  title: 'Sample output',
  name: 'Generated greeting, Hindi',
  asset: 'lib/assets/audio/greeting_hi.mp3', // add the file and declare it in pubspec.yaml; or url: 'https://…'
)
```

- The waveform fills the width it is given (tap or drag it to seek). A clip that cannot be loaded shows "unavailable"
  instead of the time, and logs a warning; nothing throws. Without `asset` / `url` it is the board's silent stand-in.
- Tests pass `playerFactory`. Long names wrap; the control stays 56px.

## 22. Mosaic: `MosaicSection` (*column*)

Several pictures at once in mixed sizes, e.g. event photos from a hackathon. Tiles pop in 80ms apart.

```dart
const MosaicSection(
  title: 'At the hackathon',
  tiles: [
    MosaicTile(label: 'The team on stage', asset: 'lib/assets/images/project_images/smart_india_hackathon_2023/team.jpg', rows: 2),
    MosaicTile(label: 'Badge', shape: MosaicShape.circle),
    MosaicTile(label: 'Results board', columns: 2),
  ],
)
```

- A grid of `columnWeights` (default `2fr 1fr 1fr`); tiles are placed in reading order in the first free spot
  (like CSS `grid-auto-flow: row`). `columns` / `rows` set how many cells a tile covers; `rowHeight` overrides the
  row height (130px in the reading column, up to 260px full width).
- `MosaicShape.tile` (rounded corners), `circle` (the biggest circle that fits the cell, centred, so it is round
  in any cell) and `pill` (fully rounded ends: a circle in a square cell, a pill in a wide one).
- A single tile is fine. Placeholders cycle through the project's colours unless `color:` is given.

## 23. Embed: `EmbedSection` (*column*)

A live thing that cannot be screenshotted well: a Kaggle notebook, a Colab, a Figma file, a deployed demo. It is a
card with a "Load it here" button: nothing from the other site is requested until it is pressed, then the card grows
to `embedHeight` and the frame fades in. "Open on …" always opens the page itself.

```dart
const EmbedSection(
  title: 'The notebook',
  provider: 'Kaggle notebook',
  heading: 'Exploring IPL data',
  embedUrl: 'https://www.kaggle.com/embed/example/ipl-data',
  openLink: 'https://www.kaggle.com/code/example/ipl-data',
  openLabel: 'Open on Kaggle',
  embedHeight: 520,
)
```

- Only `https` addresses are ever put in a frame; for anything else the "Load it here" button is left out and only
  the "Open" link (`openLink`) remains.
- The iframe is the web build's; `frameBuilder` replaces it in tests and previews.
