import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import '../../widgets/entrance.dart';
import '../media_placeholder.dart';
import '../project_section.dart';

/// The outline of a mosaic tile.
enum MosaicShape {
  /// Rounded corners (18px radius).
  tile,

  /// A circle: the picture is cut to the biggest circle that fits the tile's
  /// cell and centred in it, however wide or tall the cell is.
  circle,

  /// Fully rounded ends: a circle in a square cell, a pill in a wide one.
  pill,
}

/// One picture of a [MosaicSection].
class MosaicTile {
  const MosaicTile({
    required this.label,
    this.asset,
    this.columns = 1,
    this.rows = 1,
    this.shape = MosaicShape.tile,
    this.color,
  });

  /// Placeholder text and accessible description of the picture.
  final String label;

  /// Flutter asset path, or null for a placeholder.
  final String? asset;

  /// How many grid columns and rows the tile covers.
  final int columns;
  final int rows;
  final MosaicShape shape;

  /// Placeholder colour (default: cycles through the project's colours).
  final Color? color;
}

/// Several pictures at once with mixed sizes, e.g. event photos from a
/// hackathon (board 22). Tiles pop in 80ms apart; one may be a circle for
/// rhythm.
///
/// The grid follows the board's `2fr 1fr 1fr` columns. Tiles are placed in
/// reading order, each in the first free spot, like CSS `grid-auto-flow: row`.
///
/// ```dart
/// MosaicSection(
///   tiles: [
///     MosaicTile(label: 'The team on stage', asset: 'lib/assets/images/project_images/smart_india_hackathon_2023/team.jpg', rows: 2),
///     MosaicTile(label: 'Badge', shape: MosaicShape.circle),
///     MosaicTile(label: 'Results board', columns: 2),
///   ],
/// )
/// ```
class MosaicSection extends ProjectSection {
  const MosaicSection({super.title, required this.tiles, this.columnWeights = const [2, 1, 1], this.rowHeight});

  final List<MosaicTile> tiles;

  /// Relative widths of the grid columns.
  final List<double> columnWeights;

  /// Height of one grid row. By default it follows the width: 130px in the
  /// reading column, up to 260px at full width.
  final double? rowHeight;

  @override
  String get kind => 'mosaic';

  @override
  List<SectionBlock> blocks(BuildContext context) => [
    SectionBlock(_Mosaic(tiles: tiles, weights: columnWeights, rowHeight: rowHeight), media: true),
  ];

  /// Where each tile goes: its first column and row. Exposed for tests.
  static List<({int column, int row})> place(List<MosaicTile> tiles, int columns) {
    final taken = <(int, int)>{};
    var column = 0;
    var row = 0;
    final placed = <({int column, int row})>[];
    for (final tile in tiles) {
      final span = tile.columns.clamp(1, columns);
      while (true) {
        final fits =
            column + span <= columns &&
            [
              for (var r = 0; r < tile.rows; r++)
                for (var c = 0; c < span; c++) (row + r, column + c),
            ].every((cell) => !taken.contains(cell));
        if (fits) break;
        column++;
        if (column >= columns) {
          column = 0;
          row++;
        }
      }
      for (var r = 0; r < tile.rows; r++) {
        for (var c = 0; c < span; c++) {
          taken.add((row + r, column + c));
        }
      }
      placed.add((column: column, row: row));
      column += span;
      if (column >= columns) {
        column = 0;
        row++;
      }
    }
    return placed;
  }
}

class _Mosaic extends StatelessWidget {
  const _Mosaic({required this.tiles, required this.weights, required this.rowHeight});

  final List<MosaicTile> tiles;
  final List<double> weights;
  final double? rowHeight;

  static const double _gap = 10;

  @override
  Widget build(BuildContext context) {
    if (tiles.isEmpty) return const SizedBox.shrink();
    final palette = ProjectColors.of(context);
    final washes = [palette.soft, AppColors.butter, AppColors.salmon, AppColors.sky];
    return VisibleOnce(
      builder: (context, visible) => LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final row = rowHeight ?? (width * .224).clamp(84.0, 260.0);
          final placed = MosaicSection.place(tiles, weights.length);
          final unit = (width - _gap * (weights.length - 1)) / weights.fold<double>(0, (a, b) => a + b);
          final columnX = <double>[];
          var x = 0.0;
          for (final weight in weights) {
            columnX.add(x);
            x += weight * unit + _gap;
          }
          var rows = 0;
          for (var i = 0; i < tiles.length; i++) {
            rows = math.max(rows, placed[i].row + tiles[i].rows);
          }
          return SizedBox(
            width: width,
            height: rows * row + (rows - 1) * _gap,
            child: Stack(
              children: [
                for (var i = 0; i < tiles.length; i++)
                  Positioned(
                    left: columnX[placed[i].column],
                    top: placed[i].row * (row + _gap),
                    width:
                        weights
                                .sublist(placed[i].column, placed[i].column + tiles[i].columns.clamp(1, weights.length))
                                .fold<double>(0, (a, b) => a + b) *
                            unit +
                        (tiles[i].columns.clamp(1, weights.length) - 1) * _gap,
                    height: tiles[i].rows * row + (tiles[i].rows - 1) * _gap,
                    child: _PoppingTile(
                      tile: tiles[i],
                      color: tiles[i].color ?? washes[i % washes.length],
                      delay: Duration(milliseconds: 80 * i),
                      visible: visible,
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _PoppingTile extends StatelessWidget {
  const _PoppingTile({required this.tile, required this.color, required this.delay, required this.visible});

  final MosaicTile tile;
  final Color color;
  final Duration delay;
  final bool visible;

  @override
  Widget build(BuildContext context) {
    return Entrance(
      play: visible,
      delay: delay,
      duration: AppMotion.reveal,
      curve: AppMotion.spring,
      builder: (context, t, child) => Opacity(
        opacity: t.clamp(0.0, 1.0),
        child: Transform.scale(scale: .6 + .4 * t, child: child),
      ),
      child: _shape(
        SizedBox.expand(
          child: SectionImage(
            asset: tile.asset,
            label: tile.label,
            placeholderColor: color,
            alignment: Alignment.center,
          ),
        ),
      ),
    );
  }

  Widget _shape(Widget picture) {
    switch (tile.shape) {
      case MosaicShape.tile:
        return ClipRRect(borderRadius: BorderRadius.circular(18), child: picture);
      case MosaicShape.pill:
        return ClipRRect(borderRadius: BorderRadius.circular(999), child: picture);
      case MosaicShape.circle:
        // The biggest square in the cell, centred, so the circle is round.
        return Center(
          child: AspectRatio(
            aspectRatio: 1,
            child: ClipRRect(borderRadius: BorderRadius.circular(999), child: picture),
          ),
        );
    }
  }
}
