import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../widgets/auto_fit_grid.dart';
import '../../widgets/entrance.dart';
import '../../widgets/shapes.dart';
import '../project_section.dart';
import 'data_common.dart';

/// One headline number: either a [count] that counts up when the tile comes
/// into view, or fixed [text] such as "1st".
///
/// ```dart
/// StatItem.count(404, 'Founders')
/// StatItem.count(4.5, 'average rating', decimals: 1, suffix: '/5')
/// StatItem.text('1st', 'internal round')
/// ```
class StatItem {
  const StatItem.count(num this.count, this.label, {this.decimals = 0, this.prefix = '', this.suffix = ''})
    : text = null;

  const StatItem.text(String this.text, this.label) : count = null, decimals = 0, prefix = '', suffix = '';

  final num? count;
  final String? text;
  final String label;
  final int decimals;
  final String prefix;
  final String suffix;

  /// The number as it reads once it has finished counting.
  String get finalText => text ?? '$prefix${count!.toStringAsFixed(decimals)}$suffix';
}

/// Stat tiles (board 24): two to four headline numbers. The first tile is a
/// soft wash with a strong circle, the others are white with a faded shape.
/// Tiles rise 80ms apart and the numbers count up. Real values only.
///
/// Media block: the tiles share the row, as many as fit with at least 160px
/// each, and wrap onto more rows on narrow screens. Keep each number short
/// (about eight characters, "1st", "12,345"): a longer one shrinks to fit its
/// tile.
///
/// ```dart
/// StatsSection(
///   stats: [
///     StatItem.count(78, 'points (78.33)'),
///     StatItem.text('1st', 'internal round'),
///     StatItem.count(404, 'Founders'),
///   ],
/// )
/// ```
class StatsSection extends ProjectSection {
  const StatsSection({super.title, required this.stats});

  final List<StatItem> stats;

  @override
  String get kind => 'stats';

  @override
  List<SectionBlock> blocks(BuildContext context) => [SectionBlock(_StatsGrid(stats: stats), media: true)];
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.stats});

  final List<StatItem> stats;

  @override
  Widget build(BuildContext context) {
    return VisibleOnce(
      builder: (context, visible) => AutoFitGrid(
        minCellWidth: 160,
        gap: 12,
        children: [
          for (var i = 0; i < stats.length; i++)
            // The label sits outside the entrance so it is announced even before
            // the tile has risen.
            Semantics(
              container: true,
              label: '${stats[i].finalText} ${stats[i].label}',
              excludeSemantics: true,
              child: riseIn(
                play: visible,
                delay: Duration(milliseconds: 80 * i),
                child: _StatTile(item: stats[i], index: i, visible: visible),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.item, required this.index, required this.visible});

  final StatItem item;
  final int index;
  final bool visible;

  static const List<ShapeKind> _shapes = [ShapeKind.circle, ShapeKind.tile, ShapeKind.triangle, ShapeKind.quarter];

  @override
  Widget build(BuildContext context) {
    final palette = ProjectColors.of(context);
    final first = index == 0;
    final shape = _shapes[index % _shapes.length];
    final count = item.count;
    final size = first ? 50.0 : 44.0;
    final numberStyle = AppText.display(48);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: first ? palette.soft : AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: first ? null : Border.all(color: AppColors.line),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(first ? 20 : 19),
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned(
              right: shape == ShapeKind.triangle ? -8 : (first ? -14 : -12),
              top: shape == ShapeKind.triangle ? -4 : (first ? -14 : -12),
              child: ShapeBlock(
                kind: shape,
                color: first ? palette.strong : palette.strong.withValues(alpha: .6),
                width: size,
                height: shape == ShapeKind.triangle ? 40 : size,
                tileRadius: 12,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // A long number ("12,345,678") shrinks to fit its tile instead
                  // of spilling out. An invisible copy of the final number holds
                  // the width, so the scale does not change while it counts up.
                  // (A FittedBox rather than a LayoutBuilder: the grid measures
                  // its tiles with IntrinsicHeight, which LayoutBuilder refuses.)
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Stack(
                      children: [
                        Opacity(
                          opacity: 0,
                          child: RichText(
                            text: TextSpan(text: item.finalText, style: numberStyle),
                            textScaler: MediaQuery.textScalerOf(context),
                            maxLines: 1,
                            softWrap: false,
                          ),
                        ),
                        if (count != null)
                          CountUpText(
                            play: visible,
                            end: count,
                            decimals: item.decimals,
                            prefix: item.prefix,
                            suffix: item.suffix,
                            style: numberStyle,
                          )
                        else
                          Text(item.text!, style: numberStyle, maxLines: 1, softWrap: false),
                      ],
                    ),
                  ),
                  Text(item.label, style: AppText.body(14, height: 1.4)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
