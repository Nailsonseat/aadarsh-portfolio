import 'package:flutter/widgets.dart';

/// A grid of equal-width, equal-height cells: as many columns as fit with at
/// least [minCellWidth] each (CSS `repeat(auto-fit, minmax(min, 1fr))`).
///
/// Columns that would stay empty collapse, so a short last page of items still
/// fills the row when there are fewer items than columns.
class AutoFitGrid extends StatelessWidget {
  const AutoFitGrid({
    super.key,
    required this.minCellWidth,
    required this.gap,
    required this.children,
    this.fill = false,
  });

  final double minCellWidth;
  final double gap;
  final List<Widget> children;

  /// Keep the empty columns, so a single item is one column wide instead of
  /// stretching over the row (CSS `auto-fill`).
  final bool fill;

  /// Number of columns for a container [width] wide.
  static int columnsFor({
    required double width,
    required double minCellWidth,
    required double gap,
    required int count,
    bool fill = false,
  }) {
    final fit = ((width + gap) / (minCellWidth + gap)).floor();
    if (fill) return fit < 1 ? 1 : fit;
    return fit.clamp(1, count < 1 ? 1 : count);
  }

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = columnsFor(
          width: constraints.maxWidth,
          minCellWidth: minCellWidth,
          gap: gap,
          count: children.length,
          fill: fill,
        );
        final rows = <Widget>[];
        for (var start = 0; start < children.length; start += columns) {
          final cells = <Widget>[];
          for (var c = 0; c < columns; c++) {
            if (c > 0) cells.add(SizedBox(width: gap));
            final index = start + c;
            cells.add(Expanded(child: index < children.length ? children[index] : const SizedBox.shrink()));
          }
          if (rows.isNotEmpty) rows.add(SizedBox(height: gap));
          rows.add(
            IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: cells),
            ),
          );
        }
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: rows);
      },
    );
  }
}
