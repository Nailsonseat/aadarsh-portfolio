import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_text.dart';
import '../../widgets/entrance.dart';
import '../../widgets/shapes.dart';
import '../project_section.dart';
import 'data_common.dart';

/// One slice of a [DonutSection]. The legend shows its share of the total, so
/// [value] can be a count or a percentage.
///
/// ```dart
/// DonutSlice('Training', 70)
/// DonutSlice('Test', 15, color: Color(0xFF5F78EB))
/// ```
class DonutSlice {
  const DonutSlice(this.label, this.value, {this.color});

  final String label;

  /// Its size, in any unit: only the ratio to the other slices matters. A
  /// negative value counts as zero.
  final double value;

  /// Defaults to a ramp built from the project's strong colour.
  final Color? color;
}

/// Donut (board 27): parts of a whole, such as a train/validation/test split,
/// with a legend beside it. Three to five slices. The slices sweep in one
/// after another and each legend row rises as its slice starts.
///
/// Reading-width block: the ring (180px) sits beside the legend and the legend
/// wraps under it on narrow screens. Slices without a [DonutSlice.color] take a
/// ramp from the project's strong colour; the legend marker alternates square,
/// circle and triangle so it does not rely on colour alone.
///
/// ```dart
/// DonutSection(
///   description: 'train, validation and test split',
///   slices: [
///     DonutSlice('Training', 70),
///     DonutSlice('Validation', 15),
///     DonutSlice('Test', 15),
///   ],
/// )
/// ```
class DonutSection extends ProjectSection {
  const DonutSection({super.title, required this.slices, this.description = 'parts of a whole', this.sample = false});

  final List<DonutSlice> slices;

  /// What the chart shows, for screen readers ("train, validation and test split").
  final String description;

  /// Shows the "sample data" badge.
  final bool sample;

  @override
  String get kind => 'chart';

  @override
  List<SectionBlock> blocks(BuildContext context) => [
    SectionBlock(
      ChartFrame(
        sample: sample,
        child: _Donut(section: this),
      ),
    ),
  ];
}

class _Donut extends StatelessWidget {
  const _Donut({required this.section});

  final DonutSection section;

  static const double _size = 180;

  @override
  Widget build(BuildContext context) {
    final palette = ProjectColors.of(context);
    final slices = section.slices;
    // A negative value counts as zero: a part cannot be smaller than nothing.
    final amounts = [for (final s in slices) s.value > 0 ? s.value : 0.0];
    final total = amounts.fold<double>(0, (sum, v) => sum + v);
    final ramp = [
      palette.strong,
      Color.lerp(palette.strong, AppColors.ink, .3)!,
      Color.lerp(palette.strong, AppColors.white, .45)!,
      Color.lerp(palette.strong, AppColors.ink, .6)!,
      Color.lerp(palette.strong, AppColors.white, .7)!,
    ];
    final colors = [for (var i = 0; i < slices.length; i++) slices[i].color ?? ramp[i % ramp.length]];
    final shares = [for (final v in amounts) total <= 0 ? 0.0 : v / total];
    // Each slice sweeps for longer the bigger it is and starts a little before
    // the previous one ends.
    final starts = <double>[];
    final lengths = <double>[];
    var cursor = 100.0;
    for (final share in shares) {
      final length = 500 + 500 * share;
      starts.add(cursor);
      lengths.add(length);
      cursor += length - 200;
    }
    final totalMs = starts.isEmpty ? 1.0 : starts.last + lengths.last;
    String percent(int i) => '${formatNumber(shares[i] * 100, maxDecimals: 1)}%';
    // The percentages line up in a column as wide as the widest one.
    final percentStyle = AppText.display(22, height: 1.2);
    final percentWidth = [
      56.0,
      for (var i = 0; i < slices.length; i++) measureText(context, percent(i), percentStyle).ceilToDouble() + 2,
    ].reduce(math.max);
    return VisibleOnce(
      builder: (context, visible) => Wrap(
        spacing: 28,
        runSpacing: 20,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Semantics(
            image: true,
            excludeSemantics: true,
            label: chartLabel(
              'Donut chart',
              sample: section.sample,
              description: section.description,
              summary: [for (var i = 0; i < slices.length; i++) '${percent(i)} ${slices[i].label}'].join(', '),
            ),
            child: SizedBox.square(
              dimension: _size,
              child: Entrance(
                play: visible,
                duration: Duration(milliseconds: totalMs.round()),
                curve: Curves.linear,
                builder: (context, t, _) => CustomPaint(
                  painter: _DonutPainter(
                    shares: shares,
                    colors: colors,
                    progress: [
                      for (var i = 0; i < shares.length; i++)
                        AppMotion.inOut.transform(((t * totalMs - starts[i]) / lengths[i]).clamp(0.0, 1.0)),
                    ],
                  ),
                ),
                child: const SizedBox.shrink(),
              ),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              for (var i = 0; i < slices.length; i++)
                riseIn(
                  play: visible,
                  delay: Duration(milliseconds: (starts[i] - 100).round()),
                  child: ExcludeSemantics(
                    // The chart's label already reads out every share.
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _LegendMarker(index: i, color: colors[i]),
                        const SizedBox(width: 10),
                        SizedBox(
                          width: percentWidth,
                          child: Text(percent(i), style: percentStyle),
                        ),
                        Flexible(child: Text(slices[i].label, style: AppText.body(14, height: 1.4))),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Square, circle, then triangle, repeating: the legend marker of slice [index].
class _LegendMarker extends StatelessWidget {
  const _LegendMarker({required this.index, required this.color});

  final int index;
  final Color color;

  @override
  Widget build(BuildContext context) => switch (index % 3) {
    0 => ShapeBlock(kind: ShapeKind.tile, color: color, width: 14, tileRadius: 4),
    1 => ShapeBlock(kind: ShapeKind.circle, color: color, width: 14),
    _ => ShapeBlock(kind: ShapeKind.triangle, color: color, width: 14, height: 13),
  };
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({required this.shares, required this.colors, required this.progress});

  final List<double> shares;
  final List<Color> colors;
  final List<double> progress;

  @override
  void paint(Canvas canvas, Size size) {
    // The board draws a 160 unit square: ring radius 60, 26 thick, slices
    // separated by 2 units of the 377 unit circumference.
    final scale = size.width / 160;
    final stroke = 26 * scale;
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: 60 * scale);
    final track = Paint()
      ..color = AppColors.chip
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawCircle(rect.center, rect.width / 2, track);
    final circumference = 2 * math.pi * 60;
    // A lone slice is the whole ring: no gap to leave for a neighbour.
    final gap = shares.where((share) => share > 0).length > 1 ? 2 / circumference * 2 * math.pi : 0.0;
    var start = -math.pi / 2;
    for (var i = 0; i < shares.length; i++) {
      final full = shares[i] * 2 * math.pi;
      final sweep = math.max(0.0, full - gap) * progress[i];
      if (sweep > 0) {
        canvas.drawArc(
          rect,
          start,
          sweep,
          false,
          Paint()
            ..color = colors[i]
            ..style = PaintingStyle.stroke
            ..strokeWidth = stroke,
        );
      }
      start += full;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) => old.progress != progress || old.shares != shares || old.colors != colors;
}
