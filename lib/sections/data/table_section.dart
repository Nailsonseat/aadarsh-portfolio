import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_text.dart';
import '../../widgets/entrance.dart';
import '../project_section.dart';
import 'data_common.dart';

/// Which value of a metric column is the best one.
enum BestOf {
  /// No value is marked.
  none,

  /// The largest number wins (accuracy, F1).
  highest,

  /// The smallest number wins (loss, training time).
  lowest,
}

/// A metric column of a [TableSection].
///
/// ```dart
/// MetricColumn('Accuracy', best: BestOf.highest)
/// MetricColumn('Train time', best: BestOf.lowest)
/// ```
class MetricColumn {
  const MetricColumn(this.label, {this.best = BestOf.none});

  final String label;
  final BestOf best;
}

/// One model or version: its [label] and one printed value per metric column.
///
/// ```dart
/// MetricRow('XGBoost', ['0.89', '0.71', '28s'], bold: true)
/// ```
class MetricRow {
  const MetricRow(this.label, this.cells, {this.bold = false});

  final String label;

  /// Values as printed ("0.89", "28s", "[n]"). Best-in-column is decided from
  /// the first number in each text; cells without a number are never marked.
  /// A row with fewer cells than there are columns shows a dash for the rest.
  final List<String> cells;

  /// Draws the row label heavier, for the row to look at.
  final bool bold;

  /// The value in column [column], or a dash when the row has none.
  String cell(int column) => column < cells.length ? cells[column] : '–';
}

/// Metrics table (board 30): several models or versions across several metrics.
/// The best value of each column is marked with the project's soft colour. Rows
/// fade in 80ms apart and the marks pop last. Scrolls sideways when narrow.
///
/// Media block. The first column is a little wider than the metric columns and
/// holds the model or version names; every metric column is right-aligned in
/// DM Mono so the digits line up. Set each column's [MetricColumn.best] to say
/// whether high (accuracy) or low (time, loss) wins.
///
/// ```dart
/// TableSection(
///   columns: [
///     MetricColumn('Accuracy', best: BestOf.highest),
///     MetricColumn('F1', best: BestOf.highest),
///     MetricColumn('Train time', best: BestOf.lowest),
///   ],
///   rows: [
///     MetricRow('Logistic regression', ['0.81', '0.62', '4s']),
///     MetricRow('Random forest', ['0.86', '0.68', '41s']),
///     MetricRow('XGBoost', ['0.89', '0.71', '28s'], bold: true),
///   ],
/// )
/// ```
class TableSection extends ProjectSection {
  const TableSection({
    super.title,
    this.rowHeader = 'Model',
    required this.columns,
    required this.rows,
    this.sample = false,
  });

  /// Header of the first column ("Model", "Version", "Team").
  final String rowHeader;
  final List<MetricColumn> columns;
  final List<MetricRow> rows;

  /// Shows the "sample data" badge.
  final bool sample;

  @override
  String get kind => 'table';

  /// Indexes of the rows holding the best value of column [column], more than
  /// one on a tie.
  List<int> bestRows(int column) {
    final best = columns[column].best;
    if (best == BestOf.none) return const [];
    final numbers = [for (final row in rows) _firstNumber(row.cell(column))];
    final known = [for (final n in numbers) ?n];
    if (known.isEmpty) return const [];
    final target = best == BestOf.highest ? known.reduce(math.max) : known.reduce(math.min);
    return [
      for (var i = 0; i < numbers.length; i++)
        if (numbers[i] == target) i,
    ];
  }

  static final RegExp _number = RegExp(r'-?\d+(?:\.\d+)?');

  static double? _firstNumber(String text) {
    final match = _number.firstMatch(text);
    return match == null ? null : double.parse(match.group(0)!);
  }

  @override
  List<SectionBlock> blocks(BuildContext context) => [
    SectionBlock(
      media: true,
      ChartFrame(
        sample: sample,
        child: _MetricTable(section: this),
      ),
    ),
  ];
}

class _MetricTable extends StatelessWidget {
  const _MetricTable({required this.section});

  final TableSection section;

  static const double _firstMin = 160;
  static const double _otherMin = 96;

  @override
  Widget build(BuildContext context) {
    final palette = ProjectColors.of(context);
    final columns = section.columns;
    final best = [for (var c = 0; c < columns.length; c++) section.bestRows(c)];
    final hasBest = best.any((rows) => rows.isNotEmpty);
    final marksDelay = 80 * section.rows.length + 300;
    return VisibleOnce(
      builder: (context, visible) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final minWidth = _firstMin + _otherMin * columns.length;
              final width = math.max(constraints.maxWidth, minWidth);
              // The first column is a little wider than the metric columns.
              final unit = width / (1.6 + columns.length);
              final widths = [unit * 1.6, for (var c = 0; c < columns.length; c++) unit];
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: width,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _HeaderRow(rowHeader: section.rowHeader, columns: columns, widths: widths),
                      for (var r = 0; r < section.rows.length; r++)
                        // Read out outside the fade-in, so the row is announced
                        // before it has come into view.
                        Semantics(
                          container: true,
                          excludeSemantics: true,
                          label: _rowLabel(section.rows[r], columns, [
                            for (var c = 0; c < columns.length; c++) best[c].contains(r),
                          ]),
                          child: Entrance(
                            play: visible,
                            delay: Duration(milliseconds: 80 * r),
                            builder: (context, t, child) => Opacity(opacity: t.clamp(0.0, 1.0), child: child),
                            child: _BodyRow(
                              row: section.rows[r],
                              columns: columns,
                              widths: widths,
                              marked: [for (var c = 0; c < columns.length; c++) best[c].contains(r)],
                              markColor: palette.soft,
                              marksPlay: visible,
                              marksDelay: Duration(milliseconds: marksDelay),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
          if (hasBest)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text('Highlight = best in column', style: AppText.mono(11, color: AppColors.ink2, height: 1.4)),
            ),
        ],
      ),
    );
  }
}

/// "XGBoost: Accuracy 0.89 (best), F1 0.71 (best), Train time 28s".
String _rowLabel(MetricRow row, List<MetricColumn> columns, List<bool> marked) =>
    '${row.label}: ${[for (var c = 0; c < columns.length; c++) '${columns[c].label} ${row.cell(c)}${marked[c] ? ' (best)' : ''}'].join(', ')}';

class _HeaderRow extends StatelessWidget {
  const _HeaderRow({required this.rowHeader, required this.columns, required this.widths});

  final String rowHeader;
  final List<MetricColumn> columns;
  final List<double> widths;

  @override
  Widget build(BuildContext context) {
    final style = AppText.mono(12, color: AppColors.ink, weight: 500, height: 1.3);
    return ExcludeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.ink, width: 1.5)),
        ),
        child: Row(
          children: [
            SizedBox(
              width: widths[0],
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(rowHeader, style: style),
              ),
            ),
            for (var c = 0; c < columns.length; c++)
              SizedBox(
                width: widths[c + 1],
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(columns[c].label, textAlign: TextAlign.right, style: style),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BodyRow extends StatefulWidget {
  const _BodyRow({
    required this.row,
    required this.columns,
    required this.widths,
    required this.marked,
    required this.markColor,
    required this.marksPlay,
    required this.marksDelay,
  });

  final MetricRow row;
  final List<MetricColumn> columns;
  final List<double> widths;
  final List<bool> marked;
  final Color markColor;
  final bool marksPlay;
  final Duration marksDelay;

  @override
  State<_BodyRow> createState() => _BodyRowState();
}

class _BodyRowState extends State<_BodyRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final row = widget.row;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.hover,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: _hovered ? const Color(0xFFF3F1EC) : const Color(0x00F3F1EC),
          border: const Border(bottom: BorderSide(color: AppColors.line)),
        ),
        child: Row(
          children: [
            SizedBox(
              width: widget.widths[0],
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  row.label,
                  style: AppText.body(14, color: AppColors.ink, weight: row.bold ? 600 : 500, height: 1.4),
                ),
              ),
            ),
            for (var c = 0; c < widget.columns.length; c++)
              SizedBox(
                width: widget.widths[c + 1],
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: _Cell(
                      text: row.cell(c),
                      marked: widget.marked[c],
                      color: widget.markColor,
                      play: widget.marksPlay,
                      delay: widget.marksDelay,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A value; when it is the best of its column, a rounded wash pops in behind it.
class _Cell extends StatelessWidget {
  const _Cell({required this.text, required this.marked, required this.color, required this.play, required this.delay});

  final String text;
  final bool marked;
  final Color color;
  final bool play;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    final label = Text(text, style: AppText.mono(14, color: AppColors.ink, height: 1.4));
    if (!marked) return Padding(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), child: label);
    return Stack(
      children: [
        Positioned.fill(
          child: popIn(
            play: play,
            delay: delay,
            child: DecoratedBox(
              decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), child: label),
      ],
    );
  }
}
