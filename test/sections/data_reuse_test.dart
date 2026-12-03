import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Scaffold;
import 'package:portfolio_website/sections/data/bar_chart_section.dart';
import 'package:portfolio_website/sections/data/data_samples.dart';
import 'package:portfolio_website/sections/data/dataset_section.dart';
import 'package:portfolio_website/sections/data/donut_section.dart';
import 'package:portfolio_website/sections/data/gauge_section.dart';
import 'package:portfolio_website/sections/data/leaderboard_section.dart';
import 'package:portfolio_website/sections/data/line_chart_section.dart';
import 'package:portfolio_website/sections/data/matrix_section.dart';
import 'package:portfolio_website/sections/data/stats_section.dart';
import 'package:portfolio_website/sections/data/table_section.dart';
import 'package:portfolio_website/sections/project_section.dart';

import 'section_harness.dart';

/// Reuse checks for the data family (boards 24 to 32): the sections are given
/// one item, very long text, no data, equal, negative and out-of-range values,
/// at the phone, reading and full column widths.

Future<void> advance(WidgetTester tester, int ms) async {
  for (var elapsed = 0; elapsed < ms; elapsed += 20) {
    await tester.pump(const Duration(milliseconds: 20));
  }
}

Future<void> finish(WidgetTester tester) => advance(tester, 4000);

const longText = 'An unusually long label that keeps going well past the end of any sensible column width';
const longWord = 'Supercalifragilisticexpialidocious_Supercalifragilisticexpialidocious_Supercalifragilistic';

MatrixCell cell(String caption, [num? value, double depth = 0]) =>
    MatrixCell(caption: caption, value: value, depth: depth);

final Map<String, ProjectSection> cases = {
  // 24 Stat tiles
  'StatsSection, one item': const StatsSection(stats: [StatItem.count(1, 'Founder')]),
  'StatsSection, long text': const StatsSection(
    stats: [
      StatItem.count(123456789012, longText, prefix: '₹', suffix: ' crore'),
      StatItem.text(longWord, longText),
    ],
  ),
  'StatsSection, no items': const StatsSection(stats: []),
  'StatsSection, seven items': StatsSection(stats: [for (var i = 1; i <= 7; i++) StatItem.count(i * 111, 'Stat $i')]),
  'StatsSection, negative decimals': const StatsSection(
    stats: [
      StatItem.count(-12.5, 'change', decimals: 1, suffix: '%'),
      StatItem.count(0, 'none'),
    ],
  ),
  // 25 Bar chart
  'BarChartSection, one bar': const BarChartSection(bars: [BarDatum('A', 5)]),
  'BarChartSection, long text': const BarChartSection(
    unit: ' correct predictions out of a hundred',
    bars: [BarDatum(longText, 81), BarDatum(longWord, 90), BarDatum('C', 40)],
  ),
  'BarChartSection, equal values': const BarChartSection(
    bars: [BarDatum('A', 50), BarDatum('B', 50), BarDatum('C', 50)],
  ),
  'BarChartSection, all at the axis': const BarChartSection(bars: [BarDatum('A', 0), BarDatum('B', 0)]),
  'BarChartSection, negative values': const BarChartSection(
    min: -20,
    bars: [BarDatum('A', -10), BarDatum('B', 0), BarDatum('C', 5), BarDatum('D', -40)],
  ),
  'BarChartSection, no bars': const BarChartSection(bars: []),
  'BarChartSection, max below min': const BarChartSection(
    min: 60,
    max: 50,
    bars: [BarDatum('A', 80), BarDatum('B', 100)],
  ),
  'BarChartSection, twelve bars': BarChartSection(
    bars: [for (var i = 0; i < 12; i++) BarDatum('Model $i', 50.0 + i * 4)],
  ),
  // 26 Line chart
  'LineChartSection, one point': const LineChartSection(
    series: [
      LineSeries(label: 'A', values: [3]),
    ],
  ),
  'LineChartSection, long text': const LineChartSection(
    caption: longText,
    description: longText,
    series: [
      LineSeries(label: longWord, values: [1, 2, 3]),
      LineSeries(label: longText, values: [3, 2, 1], dashed: true),
    ],
  ),
  'LineChartSection, equal values': const LineChartSection(
    series: [
      LineSeries(label: 'A', values: [5, 5, 5, 5]),
    ],
  ),
  'LineChartSection, negative values': const LineChartSection(
    series: [
      LineSeries(label: 'A', values: [-3, -1, -8]),
    ],
  ),
  'LineChartSection, a series without values': const LineChartSection(
    series: [LineSeries(label: 'A', values: [])],
  ),
  'LineChartSection, no series': const LineChartSection(series: []),
  'LineChartSection, marker out of range': const LineChartSection(
    marker: LineMarker(series: 5, index: 99),
    series: [
      LineSeries(label: 'A', values: [1, 2, 3]),
    ],
  ),
  'LineChartSection, six series': LineChartSection(
    series: [
      for (var i = 0; i < 6; i++) LineSeries(label: 'Series $i', values: [i + 1, i + 3, i + 2, i + 5]),
    ],
  ),
  // 27 Donut
  'DonutSection, one slice': const DonutSection(slices: [DonutSlice('All', 10)]),
  'DonutSection, long text': const DonutSection(slices: [DonutSlice(longText, 1), DonutSlice(longWord, 2)]),
  'DonutSection, zero total': const DonutSection(slices: [DonutSlice('A', 0), DonutSlice('B', 0)]),
  'DonutSection, negative value': const DonutSection(slices: [DonutSlice('A', -5), DonutSlice('B', 5)]),
  'DonutSection, no slices': const DonutSection(slices: []),
  'DonutSection, huge values': const DonutSection(slices: [DonutSlice('A', 1e9), DonutSlice('B', 3e9)]),
  'DonutSection, ten slices': DonutSection(
    slices: [for (var i = 1; i <= 10; i++) DonutSlice('Slice $i', i.toDouble())],
  ),
  // 28 Confusion matrix
  'MatrixSection, one cell': MatrixSection(
    columnLabels: const ['Predicted'],
    rowLabels: const ['Actual'],
    cells: [
      [cell('only', 1)],
    ],
  ),
  'MatrixSection, long text': MatrixSection.binary(
    trueNegative: cell(longText, 123456789, 1),
    falsePositive: cell(longWord, 987654321),
    falseNegative: cell('fn', -5),
    truePositive: cell('tp', 0.123456, .5),
  ),
  'MatrixSection, ragged rows and missing labels': MatrixSection(
    columnLabels: const ['One'],
    rowLabels: const [],
    cells: [
      [cell('a', 1), cell('b', 2), cell('c', 3)],
      [cell('d')],
    ],
  ),
  'MatrixSection, no cells': const MatrixSection(columnLabels: ['A'], rowLabels: ['B'], cells: []),
  'MatrixSection, three by three': MatrixSection(
    columnLabels: const ['cat', 'dog', 'bird'],
    rowLabels: const ['cat', 'dog', 'bird'],
    cells: [
      for (var r = 0; r < 3; r++)
        [for (var c = 0; c < 3; c++) cell(r == c ? 'right' : 'wrong', r == c ? 40 : 3, r == c ? 1 : .1)],
    ],
  ),
  // 29 Leaderboard
  'LeaderboardSection, one row': const LeaderboardSection(
    highlight: 0,
    rows: [LeaderboardRow(rank: '1', name: 'Me', score: '9')],
  ),
  'LeaderboardSection, long text': const LeaderboardSection(
    highlight: 1,
    rows: [
      LeaderboardRow(rank: '1000000', name: longText, score: '99.99%'),
      LeaderboardRow(rank: '#2', name: longWord, score: longText),
    ],
  ),
  'LeaderboardSection, highlight past the end': const LeaderboardSection(
    highlight: 99,
    rows: [LeaderboardRow(rank: '1', name: 'A', score: '1')],
  ),
  'LeaderboardSection, negative highlight': const LeaderboardSection(
    highlight: -1,
    rows: [LeaderboardRow(rank: '1', name: 'A', score: '1')],
  ),
  'LeaderboardSection, no rows': const LeaderboardSection(rows: []),
  // 30 Results table
  'TableSection, one cell': const TableSection(
    columns: [MetricColumn('X')],
    rows: [
      MetricRow('a', ['1']),
    ],
  ),
  'TableSection, long text': const TableSection(
    rowHeader: longText,
    columns: [
      MetricColumn(longText, best: BestOf.highest),
      MetricColumn(longWord, best: BestOf.lowest),
    ],
    rows: [
      MetricRow(longText, [longWord, longText], bold: true),
      MetricRow(longWord, ['1', '2']),
    ],
  ),
  'TableSection, rows with fewer cells than columns': const TableSection(
    columns: [
      MetricColumn('A', best: BestOf.highest),
      MetricColumn('B', best: BestOf.highest),
      MetricColumn('C'),
    ],
    rows: [
      MetricRow('one', ['1']),
      MetricRow('two', []),
      MetricRow('three', ['3', '4', '5', 'extra']),
    ],
  ),
  'TableSection, no rows': const TableSection(columns: [MetricColumn('A')], rows: []),
  'TableSection, no columns': const TableSection(columns: [], rows: [MetricRow('a', [])]),
  'TableSection, ties and negatives': const TableSection(
    columns: [
      MetricColumn('dB', best: BestOf.lowest),
      MetricColumn('same', best: BestOf.highest),
    ],
    rows: [
      MetricRow('a', ['-0.5 dB', '1']),
      MetricRow('b', ['-12 dB', '1']),
      MetricRow('c', ['n/a', '1']),
    ],
  ),
  // 31 Gauge
  'GaugeSection, value only': const GaugeSection(value: 50),
  'GaugeSection, long text': const GaugeSection(
    value: 1234567.891,
    valueText: longWord,
    unit: longText,
    headline: longText,
    caption: longWord,
  ),
  'GaugeSection, max of zero': const GaugeSection(value: 5, max: 0),
  'GaugeSection, negative value': const GaugeSection(value: -20),
  'GaugeSection, over the max': const GaugeSection(value: 250, unit: 'of 100'),
  // 32 Dataset card
  'DatasetSection, name and headline only': const DatasetSection(name: 'N', headline: 'H'),
  'DatasetSection, long text': const DatasetSection(
    name: longText,
    headline: longText,
    facts: [DatasetFact('Rows', longWord), DatasetFact.text(longText, longWord)],
    features: [longWord, longText, 'ok'],
    target: longWord,
  ),
  'DatasetSection, one fact': const DatasetSection(name: 'N', headline: 'H', facts: [DatasetFact('Rows', '5')]),
  'DatasetSection, nine facts': DatasetSection(
    name: 'N',
    headline: 'H',
    facts: [for (var i = 0; i < 9; i++) DatasetFact('Fact $i', '${i * 1000}')],
    features: [for (var i = 0; i < 20; i++) 'feature $i'],
    target: 'y',
  ),
};

/// Finds a [CustomPaint] by the private name of its painter.
Finder paintedBy(String painter) =>
    find.byWidgetPredicate((w) => w is CustomPaint && w.painter.runtimeType.toString() == painter);

void main() {
  group('small, long and odd data lays out without errors', () {
    for (final entry in cases.entries) {
      for (final width in const [320.0, 680.0, 1072.0]) {
        testWidgets('${entry.key} at ${width.toInt()}px', (tester) async {
          await pumpSection(tester, entry.value, width: width);
          await finish(tester);
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('every case is a block the page can place', (tester) async {
      await pumpSection(tester, cases.values.first);
      final context = tester.element(find.byType(Scaffold));
      for (final entry in cases.entries) {
        expect(entry.value.blocks(context), hasLength(1), reason: entry.key);
      }
    });
  });

  group('every sample', () {
    for (final sample in dataSamples()) {
      testWidgets('${sample.className} lays out with reduced motion at 320px', (tester) async {
        await pumpSection(tester, sample.section, width: 320, palette: sample.palette, reducedMotion: true);
        await tester.pump(const Duration(milliseconds: 50));
        expect(tester.takeException(), isNull);
      });

      testWidgets('${sample.className} is read out as text', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpSection(tester, sample.section, palette: sample.palette);
        await finish(tester);
        final labels = <String>[];
        void visit(SemanticsNode node) {
          if (node.label.isNotEmpty) labels.add(node.label);
          node.visitChildren((child) {
            visit(child);
            return true;
          });
        }

        visit(tester.getSemantics(find.byType(Scaffold).first));
        expect(labels.join(' '), isNotEmpty);
        handle.dispose();
      });
    }

    testWidgets('can be built from the const data without hard-coded content in the widgets', (tester) async {
      // The same section twice shows the same text; a widget that held sample
      // text of its own would show it in both.
      const a = StatsSection(stats: [StatItem.text('A1', 'alpha')]);
      const b = StatsSection(stats: [StatItem.text('B1', 'beta')]);
      await pumpSection(tester, a);
      await finish(tester);
      expect(find.text('A1'), findsOneWidget);
      await pumpSection(tester, b);
      await finish(tester);
      expect(find.text('A1'), findsNothing);
      expect(find.text('B1'), findsOneWidget);
    });
  });

  group('StatsSection', () {
    testWidgets('three tiles share a row at the board width', (tester) async {
      await pumpSection(
        tester,
        const StatsSection(
          stats: [StatItem.count(78, 'points'), StatItem.text('1st', 'round'), StatItem.count(404, 'Founders')],
        ),
        width: 528,
      );
      await finish(tester);
      final tops = {
        for (final t in ['78', '1st', '404']) tester.getTopLeft(find.text(t)).dy,
      };
      expect(tops, hasLength(1));
    });

    testWidgets('tiles wrap onto more rows on a phone', (tester) async {
      await pumpSection(
        tester,
        const StatsSection(stats: [StatItem.count(78, 'points'), StatItem.text('1st', 'round')]),
        width: 320,
      );
      await finish(tester);
      expect(tester.getTopLeft(find.text('1st')).dy, greaterThan(tester.getTopLeft(find.text('78')).dy));
    });

    testWidgets('a long number shrinks to its tile instead of spilling out', (tester) async {
      await pumpSection(tester, const StatsSection(stats: [StatItem.count(123456789012, 'big')]), width: 320);
      await finish(tester);
      expect(tester.takeException(), isNull);
      // The text is scaled down inside a FittedBox, which is as wide as the tile's content.
      final fitted = find.ancestor(of: find.text('123456789012'), matching: find.byType(FittedBox)).first;
      expect(tester.getSize(fitted).width, lessThanOrEqualTo(320 - 40 + .5));
    });

    testWidgets('shows no tiles and no error for an empty list', (tester) async {
      await pumpSection(tester, const StatsSection(stats: []));
      await finish(tester);
      expect(tester.takeException(), isNull);
    });
  });

  group('BarChartSection', () {
    double heightOf(WidgetTester tester, int i) => tester.getSize(find.byKey(ValueKey('bar-$i'))).height;

    testWidgets('the bars stand on the axis, which has the label row below it', (tester) async {
      await pumpSection(tester, const BarChartSection(bars: [BarDatum('A', 10)]));
      await finish(tester);
      final bar = tester.getRect(find.byKey(const ValueKey('bar-0')));
      final label = tester.getTopLeft(find.text('A'));
      // 1.5px axis plus the 8px gap above the labels.
      expect(label.dy - bar.bottom, closeTo(9.5, .01));
      expect(heightOf(tester, 0), closeTo(220, .01));
    });

    testWidgets('equal values give equal bars', (tester) async {
      await pumpSection(tester, cases['BarChartSection, equal values']!);
      await finish(tester);
      expect({for (var i = 0; i < 3; i++) heightOf(tester, i)}, hasLength(1));
      expect(heightOf(tester, 0), closeTo(220, .01));
    });

    testWidgets('values at or below the axis have no height', (tester) async {
      await pumpSection(tester, cases['BarChartSection, negative values']!);
      await finish(tester);
      // The axis is at -20: -10 is a third of the way up a -20..5 range.
      expect(heightOf(tester, 0), closeTo(220 * 10 / 25, .01));
      expect(heightOf(tester, 1), closeTo(220 * 20 / 25, .01));
      expect(heightOf(tester, 2), closeTo(220, .01));
      expect(heightOf(tester, 3), 0);
    });

    testWidgets('a bar above the max stops at the top of the plot', (tester) async {
      await pumpSection(tester, const BarChartSection(max: 50, bars: [BarDatum('A', 80), BarDatum('B', 25)]));
      await finish(tester);
      expect(heightOf(tester, 0), closeTo(220, .01));
      expect(heightOf(tester, 1), closeTo(110, .01));
    });

    testWidgets('a max that is not above the axis value is ignored', (tester) async {
      await pumpSection(tester, cases['BarChartSection, max below min']!);
      await finish(tester);
      expect(heightOf(tester, 1), closeTo(220, .01));
      expect(heightOf(tester, 0), closeTo(110, .01));
    });

    testWidgets('shows the value tag when a bar takes keyboard focus', (tester) async {
      FocusManager.instance.highlightStrategy = FocusHighlightStrategy.alwaysTraditional;
      addTearDown(() => FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic);
      await pumpSection(tester, const BarChartSection(bars: [BarDatum('A', 10), BarDatum('B', 20)]));
      await finish(tester);
      double tagOpacity(int i) => tester
          .widget<Opacity>(find.descendant(of: find.byKey(ValueKey('bar-tip-$i')), matching: find.byType(Opacity)))
          .opacity;
      expect(tagOpacity(0), 0);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await advance(tester, 500);
      expect(tagOpacity(0), 1);
      expect(tagOpacity(1), 0);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await advance(tester, 500);
      expect(tagOpacity(0), 0);
      expect(tagOpacity(1), 1);
    });

    testWidgets('long labels are cut with an ellipsis on one line', (tester) async {
      await pumpSection(tester, cases['BarChartSection, long text']!, width: 320);
      await finish(tester);
      expect(tester.takeException(), isNull);
      final label = tester.widget<Text>(find.text(longText));
      expect(label.maxLines, 1);
      expect(label.overflow, TextOverflow.ellipsis);
    });
  });

  group('LineChartSection', () {
    testWidgets('a series of one value is drawn as a dot', (tester) async {
      await pumpSection(tester, cases['LineChartSection, one point']!);
      await finish(tester);
      expect(paintedBy('_SeriesPainter'), paints..circle());
    });

    testWidgets('the chart height follows its width but stays between 160 and 320px', (tester) async {
      final grid = paintedBy('_GridPainter');
      await pumpSection(tester, cases['LineChartSection, equal values']!, width: 520);
      expect(tester.getSize(grid).height, closeTo(200, .01));
      await pumpSection(tester, cases['LineChartSection, equal values']!, width: 1072);
      expect(tester.getSize(grid).height, 320);
      await pumpSection(tester, cases['LineChartSection, equal values']!, width: 280);
      expect(tester.getSize(grid).height, 160);
    });

    testWidgets('a marker that points nowhere is left out', (tester) async {
      await pumpSection(tester, cases['LineChartSection, marker out of range']!);
      await finish(tester);
      expect(paintedBy('_MarkerPainter'), findsNothing);
    });

    testWidgets('a valid marker is drawn and follows its series toggle', (tester) async {
      await pumpSection(
        tester,
        const LineChartSection(
          marker: LineMarker(series: 0, index: 1),
          series: [
            LineSeries(label: 'A', values: [1, 2, 3]),
          ],
        ),
      );
      await finish(tester);
      expect(paintedBy('_MarkerPainter'), findsOneWidget);
      double markerOpacity() => tester
          .widget<AnimatedOpacity>(
            find.ancestor(of: paintedBy('_MarkerPainter'), matching: find.byType(AnimatedOpacity)),
          )
          .opacity;
      expect(markerOpacity(), 1);
      await tester.tap(find.text('A'));
      await advance(tester, 400);
      expect(markerOpacity(), closeTo(.25, .001));
    });

    testWidgets('the toggles reset when the number of series changes', (tester) async {
      await pumpSection(tester, cases['LineChartSection, six series']!);
      await finish(tester);
      await pumpSection(tester, cases['LineChartSection, one point']!);
      await finish(tester);
      expect(tester.takeException(), isNull);
    });
  });

  group('DonutSection', () {
    testWidgets('a single slice is a whole ring and says 100%', (tester) async {
      await pumpSection(tester, cases['DonutSection, one slice']!);
      await finish(tester);
      expect(find.text('100%'), findsOneWidget);
    });

    testWidgets('a zero total shows no shares and no error', (tester) async {
      await pumpSection(tester, cases['DonutSection, zero total']!);
      await finish(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('NaN%'), findsNothing);
    });

    testWidgets('a negative value counts as zero, so the others share the whole', (tester) async {
      await pumpSection(tester, const DonutSection(slices: [DonutSlice('A', -5), DonutSlice('B', 10)]));
      await finish(tester);
      expect(find.text('0%'), findsOneWidget);
      expect(find.text('100%'), findsOneWidget);
    });

    testWidgets('long legend labels wrap or cut instead of overflowing', (tester) async {
      await pumpSection(tester, cases['DonutSection, long text']!, width: 320);
      await finish(tester);
      expect(tester.takeException(), isNull);
    });
  });

  group('MatrixSection', () {
    testWidgets('ragged rows and missing labels still show every cell', (tester) async {
      await pumpSection(tester, cases['MatrixSection, ragged rows and missing labels']!);
      await finish(tester);
      for (final caption in ['a', 'b', 'c', 'd']) {
        expect(find.text(caption), findsOneWidget, reason: caption);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('a cell is never wider than the board cell', (tester) async {
      await pumpSection(tester, cases['MatrixSection, three by three']!, width: 1072);
      await finish(tester);
      expect(tester.getSize(find.text('right').first).width, lessThanOrEqualTo(130));
    });

    testWidgets('is announced as a confusion matrix with every cell', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSection(tester, cases['MatrixSection, three by three']!);
      expect(find.bySemanticsLabel(RegExp(r'^Confusion matrix: cat, cat: right.*dog, bird: wrong')), findsOneWidget);
      handle.dispose();
    });
  });

  group('LeaderboardSection', () {
    testWidgets('a highlight outside the rows marks nothing', (tester) async {
      for (final highlight in [99, -1]) {
        await pumpSection(
          tester,
          LeaderboardSection(
            highlight: highlight,
            rows: const [LeaderboardRow(rank: '1', name: 'A', score: '1')],
          ),
        );
        await finish(tester);
        expect(tester.takeException(), isNull);
        expect(find.text('A'), findsOneWidget);
      }
    });

    testWidgets('a long rank widens the rank column so names still line up', (tester) async {
      await pumpSection(
        tester,
        const LeaderboardSection(
          rows: [
            LeaderboardRow(rank: '1', name: 'First', score: '9'),
            LeaderboardRow(rank: '1,000,000', name: 'Last', score: '1'),
          ],
        ),
      );
      await finish(tester);
      expect(tester.takeException(), isNull);
      expect(tester.getTopLeft(find.text('First')).dx, tester.getTopLeft(find.text('Last')).dx);
    });

    testWidgets('a row grows to fit a long name instead of clipping it', (tester) async {
      await pumpSection(tester, cases['LeaderboardSection, long text']!, width: 320);
      await finish(tester);
      expect(tester.takeException(), isNull);
    });
  });

  group('TableSection', () {
    testWidgets('a row with too few cells shows dashes', (tester) async {
      await pumpSection(tester, cases['TableSection, rows with fewer cells than columns']!);
      await finish(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('–'), findsNWidgets(2 + 3));
    });

    test('best-in-column ignores a missing cell', () {
      final section = cases['TableSection, rows with fewer cells than columns']! as TableSection;
      expect(section.bestRows(0), [2]);
      expect(section.bestRows(1), [2]);
    });

    test('a row reads its cell or a dash', () {
      const row = MetricRow('a', ['1']);
      expect(row.cell(0), '1');
      expect(row.cell(1), '–');
    });

    test('ties and negatives are compared as numbers', () {
      final section = cases['TableSection, ties and negatives']! as TableSection;
      expect(section.bestRows(0), [1]);
      expect(section.bestRows(1), [0, 1, 2]);
    });
  });

  group('GaugeSection', () {
    testWidgets('works with only a value: no unit, headline or caption', (tester) async {
      await pumpSection(tester, const GaugeSection(value: 50));
      await finish(tester);
      expect(find.text('50'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('announces just the number when there is no unit', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSection(tester, const GaugeSection(value: 50));
      expect(find.bySemanticsLabel('Gauge: 50'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('a long number shrinks inside the arc', (tester) async {
      await pumpSection(tester, const GaugeSection(value: 1, valueText: '1,234,567,890.5', unit: 'points'));
      await finish(tester);
      expect(tester.takeException(), isNull);
      final fitted = find.ancestor(of: find.text('1,234,567,890.5'), matching: find.byType(FittedBox)).first;
      expect(tester.getSize(fitted).width, lessThanOrEqualTo(150.5));
    });
  });

  group('DatasetSection', () {
    testWidgets('leaves out the rows it has no data for', (tester) async {
      await pumpSection(tester, const DatasetSection(name: 'N', headline: 'H'));
      await finish(tester);
      expect(find.text('Features'), findsNothing);
      expect(find.textContaining('target:'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('only a target shows no Features label', (tester) async {
      await pumpSection(tester, const DatasetSection(name: 'N', headline: 'H', target: 'y'));
      await finish(tester);
      expect(find.text('Features'), findsNothing);
      expect(find.text('target: y'), findsOneWidget);
    });

    testWidgets('is announced with only the parts it has', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSection(tester, const DatasetSection(name: 'N', headline: 'H', target: 'y'));
      expect(find.bySemanticsLabel('Dataset, N: H. Target: y.'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('a long chip is cut with an ellipsis on one line', (tester) async {
      await pumpSection(tester, cases['DatasetSection, long text']!, width: 320);
      await finish(tester);
      expect(tester.takeException(), isNull);
      final chip = tester.widget<Text>(find.text(longWord).last);
      expect(chip.overflow, TextOverflow.ellipsis);
    });
  });
}
