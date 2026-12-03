# Data sections (boards 24 to 32)

Numbers and results: headline stats, charts, a confusion matrix, a leaderboard, a
metrics table, a score gauge and a dataset card. Spec:
`design/03-sections/CompData.dc.html`. Every section here is plain, `const`-able
data (except `MatrixSection.binary`, a factory): put it in a project's
`sections` list and the page asks it for its blocks when it is shown. No
controller or timer exists until then. Samples of all of them are in
[`data_samples.dart`](data_samples.dart) and in the section gallery
(`#/sections`).

```dart
import 'package:portfolio_website/sections/data/bar_chart_section.dart';
import 'package:portfolio_website/sections/data/stats_section.dart';

Project(
  title: 'Example',
  // ...
  sections: [
    StatsSection(stats: [StatItem.count(404, 'Founders'), StatItem.text('1st', 'internal round')]),
    BarChartSection(
      title: 'Model comparison',
      description: 'accuracy of three models',
      min: 60,
      bars: [BarDatum('LogReg', 81), BarDatum('SVM', 84), BarDatum('XGBoost', 89)],
    ),
  ],
)
```

## Rules that hold for every section

- **`title`** (optional, on every section) is the heading above the section and
  its row in the table of contents. Leave it empty for a section that belongs to
  the one before it.
- **Width.** Stat tiles, Bar chart, Line chart, Confusion matrix and Results
  table are media blocks: they fill the column and scale between the narrow
  column beside the table of contents and the full width below it. Donut,
  Leaderboard, Gauge and Dataset card are blocks of reading width (680px at
  most).
- **Real values only.** A chart that only shows a shape takes `sample: true`
  (Gauge, Bar, Line, Donut, Matrix, Table) and wears the small "sample data"
  pill, which screen readers also hear. Replace the numbers and drop the flag
  together. Stat tiles and the Dataset card have no such flag: leave them out
  until the numbers are real.
- **Colours** come from the project (`ProjectColors.of(context)`): the strong
  colour for the best bar, the first line, the gauge arc; the soft colour for
  highlights. Slices, lines and bars also take their own `color` or `tone`.
- **Motion.** Entrances play once, when the section first scrolls into view
  (bars grow, lines draw, slices sweep, numbers count up, the gauge fills). With
  reduced motion (system setting) everything is drawn in its final state at
  once and hover and focus tags switch instantly.
- **Small, long and odd data is fine.** One item, no optional parts, text far
  longer than the board shows, equal values, zero, negative or out-of-range
  numbers, ragged rows, or no items at all lay out from 320px to 1072px without
  overflow or errors. Where text is cut it is cut with an ellipsis and the full
  text stays in the screen reader label. These are tested in
  `test/sections/data_reuse_test.dart`.
- **Screen readers.** Each chart is one image with a sentence that carries its
  numbers ("Bar chart: accuracy of five models: LogReg 81%, ..."); stat tiles,
  leaderboard rows and the dataset card read as one sentence each, and the
  table reads row by row, saying which values are the best.
- **Keyboard.** The Line chart's series pills are buttons: tab stops that toggle
  with Enter or Space. The Bar chart's bars are tab stops too: focusing one
  shows its value, as hovering does. Nothing else is interactive.
- **No sample data lives in the widgets.** Everything shown comes from the
  section's fields.

---

## 24 Stat tiles: `StatsSection`

[`stats_section.dart`](stats_section.dart)

Two to four headline numbers side by side. The first tile is a soft wash with a
strong shape; the others are white with a faded shape. Use it for the numbers a
reader should remember, once, near the top of the write-up.

```dart
import 'package:portfolio_website/sections/data/stats_section.dart';

StatsSection(
  stats: [
    StatItem.count(78.33, 'points, highest in the internal round', decimals: 2),
    StatItem.text('1st', 'Smart India Hackathon 2023'),
    StatItem.count(404, 'Founders', prefix: '#'),
    StatItem.count(92, 'accuracy', suffix: '%'),
  ],
)
```

- `StatItem.count` counts up from 0 to the number (1.4s, ease-out) when the tile
  comes into view; `prefix`, `suffix` and `decimals` shape it. `StatItem.text`
  shows fixed text ("1st", "A+").
- The tiles share the row, each at least 160px wide, and wrap onto more rows on
  a phone (three tiles fit at the board's 528px).
- Keep numbers short (about eight characters). A longer one shrinks to fit its
  tile; it never spills out.
- Tiles rise 80ms apart. Screen readers hear "78.33 points, highest ...".

## 25 Bar chart: `BarChartSection`

[`bar_chart_section.dart`](bar_chart_section.dart)

Compare a few values, such as the accuracy of each model tried.

```dart
import 'package:portfolio_website/sections/data/bar_chart_section.dart';

BarChartSection(
  title: 'Model comparison',
  description: 'accuracy of five models on the test set',
  min: 60,
  max: 100,
  unit: '%',
  bars: [
    BarDatum('LogReg', 81),
    BarDatum('KNN', 78),
    BarDatum('SVM', 84),
    BarDatum('Forest', 86),
    BarDatum('XGBoost', 89),
  ],
)
```

- The axis starts at `min` (default 0) and ends at `max`, or at the tallest bar
  when `max` is left out or not above `min`. Starting above zero keeps small
  gaps visible: **say so in `description`** when you do.
- Bars at or below `min` have no height; bars above `max` stop at the top.
- The best bar is the strong colour, the next two are halfway, the rest soft;
  give a `BarDatum.tone` to override. Equal values give equal bars.
- Bars grow from the axis with a small bounce, 80ms apart. Hovering or tabbing
  to a bar shows its value on a tag above it (`unit` is appended).
- Labels are one line each and are cut with an ellipsis, so keep them short:
  five or six bars suit a phone, twelve lay out at the full width.

## 26 Line chart: `LineChartSection`

[`line_chart_section.dart`](line_chart_section.dart)

Change over time: training and validation loss, runs per over, users per week.

```dart
import 'package:portfolio_website/sections/data/line_chart_section.dart';

LineChartSection(
  description: 'training and validation loss over 10 epochs',
  caption: 'Epoch | the ring marks where validation stops improving',
  marker: LineMarker(series: 1, index: 7),
  series: [
    LineSeries(label: 'Training', values: [1.0, .7, .5, .35, .25, .2, .17, .15, .13, .12]),
    LineSeries(label: 'Validation', dashed: true, values: [1.0, .75, .55, .42, .36, .33, .32, .33, .35, .38]),
  ],
)
```

- Each series takes the project's strong colour, then coral, indigo and amber, or
  its own `color`. Give the second series `dashed: true` so the two stay
  apart without colour.
- The chart has no numeric axis: the lines share one scale from the smallest to
  the largest value over all series (equal values draw a flat line). Say what
  the numbers are in `description` and `caption`.
- `marker` rings one value. A marker that points at a series or index that does
  not exist is ignored. A series of one value is drawn as a dot; a series with
  no values is skipped.
- A pill above the chart shows or hides each series (the line fades to 25%).
  Keep to four series or fewer.
- Lines draw over 1.6s, 300ms apart, then the marker pops. The chart is 520 by
  200 units scaled to the column and kept between 160px and 320px tall.

## 27 Donut: `DonutSection`

[`donut_section.dart`](donut_section.dart)

Parts of a whole: a train/validation/test split, class balance, time spent. Three
to five slices.

```dart
import 'package:portfolio_website/sections/data/donut_section.dart';

DonutSection(
  description: 'train, validation and test split',
  slices: [
    DonutSlice('Training', 70),
    DonutSlice('Validation', 15),
    DonutSlice('Test', 15),
  ],
)
```

- Values are shares of their total, not percentages: counts work
  (`DonutSlice('Spam', 1204)`) and the legend works the percentage out.
- Negative values count as zero. If everything is zero the ring is empty and
  the legend shows 0%. A single slice is a whole ring without a gap.
- Slices without a `color` take a ramp from the project's strong colour. The
  legend marker alternates square, circle and triangle, so the chart does not
  rely on colour alone.
- The 180px ring sits beside the legend; the legend wraps under it on a phone.
  Long labels wrap in the legend and the percentage column is as wide as the
  widest percentage.
- Slices sweep in one after another and each legend row rises as its slice
  starts.

## 28 Confusion matrix: `MatrixSection`

[`matrix_section.dart`](matrix_section.dart)

How a classifier gets things right and wrong. `MatrixSection.binary` is the
two-by-two yes/no case; `MatrixSection` takes any number of rows and columns for
a multi-class model.

```dart
import 'package:portfolio_website/sections/data/matrix_section.dart';

MatrixSection.binary(
  trueNegative: MatrixCell(caption: 'true negative', value: 9120),
  falsePositive: MatrixCell(caption: 'false positive', value: 412),
  falseNegative: MatrixCell(caption: 'false negative', value: 733),
  truePositive: MatrixCell(caption: 'true positive', value: 1204),
)

// Three classes:
MatrixSection(
  columnLabels: ['cat', 'dog', 'bird'],
  rowLabels: ['cat', 'dog', 'bird'],
  cells: [
    [MatrixCell(caption: 'right', value: 48), MatrixCell(caption: 'wrong', value: 2), MatrixCell(caption: 'wrong', value: 0)],
    [MatrixCell(caption: 'wrong', value: 5), MatrixCell(caption: 'right', value: 41), MatrixCell(caption: 'wrong', value: 4)],
    [MatrixCell(caption: 'wrong', value: 1), MatrixCell(caption: 'wrong', value: 3), MatrixCell(caption: 'right', value: 46)],
  ],
)
```

- Colour depth is the count: a cell with a `value` is shaded by its share of
  the largest value, from the project's soft colour to a darkened strong colour.
  A cell without a value shows `[n]` and takes its shade from `depth` (0 to 1);
  keep the placeholders and `sample: true` until you have real counts.
- Cells are at most 130px wide and 110px tall (the board's size) and shrink to
  fit a phone, down to 60px. A long count shrinks to its cell; a caption is cut
  after two lines, so keep captions to a few words.
- Rows of different lengths and short label lists are fine: a missing cell is
  left blank and a missing label is left empty.
- `MatrixSection.binary` is a factory, not a `const` constructor.
- Cells pop in reading order. Screen readers hear every cell as "row, column:
  caption value".

## 29 Leaderboard: `LeaderboardSection`

[`leaderboard_section.dart`](leaderboard_section.dart)

Where you placed against others: a Kaggle competition, Shell AI, a hackathon
round.

```dart
import 'package:portfolio_website/sections/data/leaderboard_section.dart';

LeaderboardSection(
  highlight: 0,
  rows: [
    LeaderboardRow(rank: '1', name: '404 Founders (us)', score: '78.33'),
    LeaderboardRow(rank: '2', name: 'WhiteHats 001', score: '73.00'),
    LeaderboardRow(rank: '3', name: 'ByteBeetles', score: '71.33'),
    LeaderboardRow(rank: '4', name: 'Team Quasar', score: '69.67'),
  ],
)
```

- `highlight` is the index of your row (soft colour and an ink outline). Leave it
  out for a plain list; an index outside the rows is ignored.
- Ranks and scores are printed exactly as given: "12th", "0.9134" and "[score]"
  all work. The rank column is as wide as the longest rank (up to 56px).
- Rows are 52px tall, taller with a larger text size. Long names and scores are
  cut with an ellipsis (a score keeps at most 160px).
- The other rows rise top to bottom, 80ms apart; your row slides in last from
  the side. Each row reads as "Rank 1, 404 Founders (us), score 78.33, your row".
- Five to ten rows is the sweet spot: show your neighbours, not the whole table.

## 30 Results table: `TableSection`

[`table_section.dart`](table_section.dart)

Several models or versions across several metrics, with the best value in each
column marked.

```dart
import 'package:portfolio_website/sections/data/table_section.dart';

TableSection(
  rowHeader: 'Model',
  columns: [
    MetricColumn('Accuracy', best: BestOf.highest),
    MetricColumn('F1', best: BestOf.highest),
    MetricColumn('Train time', best: BestOf.lowest),
    MetricColumn('Notes'),
  ],
  rows: [
    MetricRow('Logistic regression', ['0.81', '0.62', '4s', 'baseline']),
    MetricRow('Random forest', ['0.86', '0.68', '41s', '']),
    MetricRow('XGBoost', ['0.89', '0.71', '28s', 'shipped'], bold: true),
  ],
)
```

- Cells are text as you want them printed. The best value is found from the
  first number in each cell ("41s" is 41, "-0.5 dB" is -0.5); cells without a
  number are never marked. A tie marks every tied row.
- `best` is `BestOf.highest`, `BestOf.lowest` or `BestOf.none` (the default: no
  mark, for a notes column).
- `bold: true` makes a row label heavier, for the model you shipped.
- A row with fewer cells than there are columns shows a dash for the rest;
  extra cells are ignored.
- The table fills the column and scrolls sideways when it does not fit a phone.
  Rows fade in 80ms apart and the marks pop last. The legend "Highlight = best
  in column" sits under it.
- Screen readers hear each row with its values, saying "(best)" after the marked
  ones.

## 31 Score gauge: `GaugeSection`

[`gauge_section.dart`](gauge_section.dart)

One score out of a maximum: judges' points, accuracy, a Lighthouse score.

```dart
import 'package:portfolio_website/sections/data/gauge_section.dart';

GaugeSection(
  value: 78.33,
  max: 100,
  unit: 'of 100 points',
  headline: 'Highest in the internal round',
  caption: 'Smart India Hackathon 2023',
)

// A score that is not out of 100:
GaugeSection(value: 4.5, max: 5, valueText: '4.5 / 5', unit: 'average rating')
```

- Only `value` is required. `max` defaults to 100; a `value` above `max` fills
  the arc, below zero leaves it empty, and a `max` of zero or less leaves it
  empty too.
- `valueText` replaces the printed number ("92.4%", "A+"); the arc still follows
  `value`. A long number shrinks to fit inside the arc (150px).
- `unit` sits under the number (two short lines at most); `headline` and
  `caption` sit beside the gauge, or under it on a phone. All three are optional.
- The arc fills over 1.4s with a long ease-out and the caption rises once it
  lands.

## 32 Dataset card: `DatasetSection`

[`dataset_section.dart`](dataset_section.dart)

What the model learned from: source, size, features and target. It sits before
the results.

```dart
import 'package:portfolio_website/sections/data/dataset_section.dart';

DatasetSection(
  name: 'Data Into IPL',
  headline: 'Every IPL season, ball by ball',
  facts: [
    DatasetFact('Rows', '260,920'),
    DatasetFact('Columns', '17'),
    DatasetFact.text('Source', 'Kaggle'),
  ],
  features: ['batting team', 'venue', 'players'],
  target: 'powerplay runs',
)
```

- Only `name` and `headline` are required. A card without `facts`, `features` or
  a `target` leaves that row out: no empty "Features" label and no empty chip.
- `DatasetFact` sets the value large, for a number; `DatasetFact.text` sets it
  smaller, for a word or two ("Kaggle", "own, scraped"). Up to four facts fit a
  row at the full width; more wrap onto another row.
- Feature chips wrap and a chip longer than the card is cut with an ellipsis;
  the dark `target:` chip always comes last.
- The card rises, the chips pop in and the target chip comes last. The whole
  card reads as one sentence to screen readers.
- Not for a data dictionary: name the five or six features that matter, then
  link the notebook ([Links](../eng/README.md#41-links-and-repo-linkssection)).
