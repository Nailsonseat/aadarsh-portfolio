import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../widgets/entrance.dart';
import '../project_section.dart';
import 'data_common.dart';

/// One cell of a [MatrixSection]: a [caption] ("true positive") and either a
/// [value] or, until the real number is known, a `[n]` placeholder shaded by
/// [depth].
class MatrixCell {
  const MatrixCell({required this.caption, this.value, this.depth = 0});

  final String caption;

  /// The count. Cells with a value are shaded by their share of the largest
  /// value in the matrix.
  final num? value;

  /// Shade from 0 (palest) to 1 (deepest) for a cell without a [value].
  final double depth;
}

/// Confusion matrix (board 28): how a classifier gets things right and wrong.
/// Colour depth is the count: the palest cell is the project's soft colour,
/// the deepest a darkened strong colour. Cells pop in reading order.
class MatrixSection extends ProjectSection {
  const MatrixSection({
    super.title,
    required this.columnLabels,
    required this.rowLabels,
    required this.cells,
    this.sample = false,
  });

  /// The two-by-two confusion matrix of a yes/no classifier, with the board's
  /// labels and reading order.
  factory MatrixSection.binary({
    String title = '',
    required MatrixCell trueNegative,
    required MatrixCell falsePositive,
    required MatrixCell falseNegative,
    required MatrixCell truePositive,
    bool sample = false,
  }) => MatrixSection(
    title: title,
    columnLabels: const ['Predicted: no', 'Predicted: yes'],
    rowLabels: const ['Actual: no', 'Actual: yes'],
    cells: [
      [trueNegative, falsePositive],
      [falseNegative, truePositive],
    ],
    sample: sample,
  );

  final List<String> columnLabels;
  final List<String> rowLabels;

  /// Rows of cells, top to bottom.
  final List<List<MatrixCell>> cells;
  final bool sample;

  @override
  String get kind => 'matrix';

  @override
  List<SectionBlock> blocks(BuildContext context) {
    final rows = cells;
    final summary = [
      for (var r = 0; r < rows.length; r++)
        for (var c = 0; c < rows[r].length; c++)
          '${rowLabels[r]}, ${columnLabels[c]}: ${rows[r][c].caption} ${_valueText(rows[r][c])}',
    ].join('; ');
    return [
      SectionBlock(
        media: true,
        Semantics(
          image: true,
          excludeSemantics: true,
          label: chartLabel('Confusion matrix', sample: sample, description: '', summary: summary),
          child: ChartFrame(
            sample: sample,
            child: _Matrix(section: this, rows: rows),
          ),
        ),
      ),
    ];
  }

  static String _valueText(MatrixCell cell) => cell.value == null ? '[n]' : formatNumber(cell.value!);
}

class _Matrix extends StatelessWidget {
  const _Matrix({required this.section, required this.rows});

  final MatrixSection section;
  final List<List<MatrixCell>> rows;

  static const double _gap = 8;
  static const double _cellHeight = 110;

  @override
  Widget build(BuildContext context) {
    final palette = ProjectColors.of(context);
    final largest = [
      for (final row in rows)
        for (final cell in row) cell.value ?? 0,
    ].fold<num>(0, (a, b) => b > a ? b : a);
    final mid = Color.lerp(palette.soft, palette.strong, .27)!;
    final deep = Color.lerp(palette.strong, AppColors.ink, .25)!;

    // Soft, mid, strong, deep at 0, 1/3, 2/3 and 1.
    Color shade(double t) {
      final stops = [palette.soft, mid, palette.strong, deep];
      final at = t.clamp(0.0, 1.0) * 3;
      final i = at.floor().clamp(0, 2);
      return Color.lerp(stops[i], stops[i + 1], at - i)!;
    }

    return VisibleOnce(
      builder: (context, visible) => LayoutBuilder(
        builder: (context, constraints) {
          final columns = section.columnLabels.length;
          final headerWidth = constraints.maxWidth < 420 ? 76.0 : 90.0;
          final cellWidth = ((constraints.maxWidth - headerWidth - columns * _gap) / columns).clamp(60.0, 150.0);
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: _gap,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: _gap,
                  children: [
                    SizedBox(width: headerWidth),
                    for (final label in section.columnLabels)
                      SizedBox(
                        width: cellWidth,
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          style: AppText.mono(12, color: AppColors.ink2),
                        ),
                      ),
                  ],
                ),
                for (var r = 0; r < rows.length; r++)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: _gap,
                    children: [
                      SizedBox(
                        width: headerWidth,
                        child: Text(
                          section.rowLabels[r],
                          textAlign: TextAlign.right,
                          style: AppText.mono(12, color: AppColors.ink2),
                        ),
                      ),
                      for (var c = 0; c < rows[r].length; c++)
                        popIn(
                          play: visible,
                          delay: Duration(milliseconds: 100 * (r * columns + c)),
                          child: _MatrixCellView(
                            cell: rows[r][c],
                            width: cellWidth,
                            height: _cellHeight,
                            color: shade(
                              rows[r][c].value == null
                                  ? rows[r][c].depth
                                  : (largest == 0 ? 0 : rows[r][c].value! / largest).toDouble(),
                            ),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _MatrixCellView extends StatelessWidget {
  const _MatrixCellView({required this.cell, required this.width, required this.height, required this.color});

  final MatrixCell cell;
  final double width;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final fg = onColor(color);
    return Container(
      width: width,
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(18)),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(MatrixSection._valueText(cell), style: AppText.display(30, color: fg)),
          Text(
            cell.caption,
            textAlign: TextAlign.center,
            style: AppText.mono(11, color: fg),
          ),
        ],
      ),
    );
  }
}
