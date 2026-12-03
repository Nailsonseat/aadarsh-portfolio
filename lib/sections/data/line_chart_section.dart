import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_text.dart';
import '../../widgets/entrance.dart';
import '../../widgets/pressable.dart';
import '../project_section.dart';
import 'data_common.dart';

/// One line of a [LineChartSection]: [values] are spread evenly from left to
/// right (epochs, weeks, overs). A series of one value is drawn as a dot.
///
/// ```dart
/// LineSeries(label: 'Training', values: [1.0, .6, .3, .12, .05])
/// ```
class LineSeries {
  const LineSeries({required this.label, required this.values, this.color, this.dashed = false});

  final String label;
  final List<double> values;

  /// Defaults to the project's strong colour for the first line, then coral,
  /// indigo and amber.
  final Color? color;

  /// Dashed lines read as the "other" series (validation next to training).
  final bool dashed;
}

/// A ring drawn on one point of a series, to point at something ("where
/// validation stops improving").
class LineMarker {
  const LineMarker({required this.series, required this.index});

  final int series;
  final int index;
}

/// Line chart (board 26): change over time, with a pill to show or hide each
/// series. The lines draw left to right over 1.6 seconds, the second one 300ms
/// behind, then the [marker] pops.
///
/// Media block. Each series gets the project's strong colour, then coral,
/// indigo and amber, unless it brings its own; give the "other" series
/// `dashed: true` so the two stay apart without colour. The chart is 520 by 200
/// units scaled to the column and never taller than 320px.
///
/// ```dart
/// LineChartSection(
///   description: 'training and validation loss over 10 epochs',
///   caption: 'Epoch | the ring marks where validation stops improving',
///   marker: LineMarker(series: 1, index: 7),
///   series: [
///     LineSeries(label: 'Training', values: [1, .7, .5, .3, .2, .1]),
///     LineSeries(label: 'Validation', dashed: true, values: [.9, .7, .5, .35, .3, .3]),
///   ],
/// )
/// ```
class LineChartSection extends ProjectSection {
  const LineChartSection({
    super.title,
    required this.series,
    this.caption,
    this.description = 'values over time',
    this.marker,
    this.sample = false,
  });

  final List<LineSeries> series;

  /// Small line under the chart ("Epoch | the ring marks where...").
  final String? caption;

  /// What the chart shows, for screen readers ("loss falling over 10 epochs").
  final String description;

  /// A ring on one point, drawn once the lines have finished. Ignored when it
  /// points at a series or a value that does not exist.
  final LineMarker? marker;

  /// Shows the "sample data" badge.
  final bool sample;

  @override
  String get kind => 'chart';

  @override
  List<SectionBlock> blocks(BuildContext context) => [
    SectionBlock(
      media: true,
      ChartFrame(
        sample: sample,
        child: _LineChart(section: this),
      ),
    ),
  ];
}

class _LineChart extends StatefulWidget {
  const _LineChart({required this.section});

  final LineChartSection section;

  @override
  State<_LineChart> createState() => _LineChartState();
}

class _LineChartState extends State<_LineChart> {
  late List<bool> _shown = List.filled(widget.section.series.length, true);

  /// The chart is drawn on a 520 by 200 board that scales with its width.
  static const double _aspect = 520 / 200;

  /// Wide columns get a flatter chart instead of a very tall one.
  static const double _minHeight = 160;
  static const double _maxHeight = 320;

  void _toggle(int i) => setState(() => _shown = [..._shown]..[i] = !_shown[i]);

  @override
  void didUpdateWidget(_LineChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_shown.length != widget.section.series.length) _shown = List.filled(widget.section.series.length, true);
  }

  @override
  Widget build(BuildContext context) {
    final section = widget.section;
    final palette = ProjectColors.of(context);
    final defaults = [palette.strong, AppColors.coral, AppColors.indigo, AppColors.amber];
    final colors = [for (var i = 0; i < section.series.length; i++) section.series[i].color ?? defaults[i % 4]];
    final geometry = _Geometry.of(section.series);
    final marker = _validMarker(section);
    final duration = AppMotion.reduced(context) ? Duration.zero : const Duration(milliseconds: 300);
    final lastDelay = 300 * (section.series.length > 1 ? section.series.length - 1 : 0);
    final total = Duration(milliseconds: 1600 + lastDelay > 2100 ? 1600 + lastDelay : 2100);
    return VisibleOnce(
      builder: (context, visible) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (var i = 0; i < section.series.length; i++)
                _SeriesToggle(
                  label: section.series[i].label,
                  color: colors[i],
                  shown: _shown[i],
                  duration: duration,
                  onTap: () => _toggle(i),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Semantics(
            image: true,
            excludeSemantics: true,
            label: chartLabel(
              'Line chart',
              sample: widget.section.sample,
              description: section.description,
              summary: [
                for (final s in section.series)
                  if (s.values.isNotEmpty)
                    '${s.label} from ${formatNumber(s.values.first)} to ${formatNumber(s.values.last)}',
              ].join(', '),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) => SizedBox(
                height: constraints.maxWidth.isFinite
                    ? (constraints.maxWidth / _aspect).clamp(_minHeight, _maxHeight)
                    : 200.0,
                child: Entrance(
                  play: visible,
                  duration: total,
                  curve: Curves.linear,
                  builder: (context, t, _) {
                    final ms = t * total.inMilliseconds;
                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        const CustomPaint(painter: _GridPainter()),
                        for (var i = 0; i < section.series.length; i++)
                          AnimatedOpacity(
                            opacity: _shown[i] ? 1 : .25,
                            duration: duration,
                            child: CustomPaint(
                              painter: _SeriesPainter(
                                values: section.series[i].values,
                                geometry: geometry,
                                color: colors[i],
                                dashed: section.series[i].dashed,
                                progress: AppMotion.inOut.transform(((ms - 300 * i) / 1600).clamp(0.0, 1.0)),
                              ),
                            ),
                          ),
                        if (marker != null)
                          AnimatedOpacity(
                            opacity: _shown[marker.series] ? 1 : .25,
                            duration: duration,
                            child: CustomPaint(
                              painter: _MarkerPainter(
                                series: section.series[marker.series],
                                index: marker.index,
                                geometry: geometry,
                                color: colors[marker.series],
                                pop: AppMotion.spring.transform(((ms - 1600) / 500).clamp(0.0, 1.0)),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                  child: const SizedBox.shrink(),
                ),
              ),
            ),
          ),
          if (section.caption != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(section.caption!, style: AppText.mono(11, color: AppColors.ink2, height: 1.4)),
            ),
        ],
      ),
    );
  }
}

/// The section's marker when it points at a real value.
LineMarker? _validMarker(LineChartSection section) {
  final marker = section.marker;
  if (marker == null || marker.series < 0 || marker.series >= section.series.length) return null;
  final values = section.series[marker.series].values;
  return marker.index >= 0 && marker.index < values.length ? marker : null;
}

/// A pill that shows or hides one series; the row's hit area is 44px tall.
class _SeriesToggle extends StatelessWidget {
  const _SeriesToggle({
    required this.label,
    required this.color,
    required this.shown,
    required this.duration,
    required this.onTap,
  });

  final String label;
  final Color color;
  final bool shown;
  final Duration duration;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    semanticLabel: '$label line, ${shown ? 'shown' : 'hidden'}',
    builder: (context, hovered) => SizedBox(
      height: 44,
      child: Center(
        // Without a width factor the pill would take the whole row.
        widthFactor: 1,
        child: AnimatedOpacity(
          opacity: shown ? 1 : .25,
          duration: duration,
          child: Container(
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppColors.line),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 14,
                  height: 4,
                  decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
                ),
                const SizedBox(width: 8),
                // A long series name is cut instead of pushing the pill out of
                // the column.
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body(13, color: AppColors.ink, weight: 500, height: 1),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// Where values land on the 520 by 200 board: the plot runs from y 20 (the
/// largest value) down to y 174 (the smallest), above the axis at y 190.
class _Geometry {
  const _Geometry(this.min, this.max);

  factory _Geometry.of(List<LineSeries> series) {
    final all = [for (final s in series) ...s.values];
    if (all.isEmpty) return const _Geometry(0, 1);
    final lo = all.reduce(math.min);
    final hi = all.reduce(math.max);
    return _Geometry(lo, hi == lo ? lo + 1 : hi);
  }

  final double min;
  final double max;

  Offset point(Size size, List<double> values, int i) {
    final x = values.length < 2 ? size.width / 2 : size.width * i / (values.length - 1);
    final unit = (values[i] - min) / (max - min);
    final y = (174 - unit * 154) * size.height / 200;
    return Offset(x, y);
  }
}

class _GridPainter extends CustomPainter {
  const _GridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = AppColors.line
      ..strokeWidth = 1;
    for (final y in const [40.0, 90.0, 140.0]) {
      final dy = y * size.height / 200;
      canvas.drawLine(Offset(0, dy), Offset(size.width, dy), grid);
    }
    final axis = Paint()
      ..color = AppColors.ink
      ..strokeWidth = 1.5;
    final dy = 190 * size.height / 200;
    canvas.drawLine(Offset(0, dy), Offset(size.width, dy), axis);
  }

  @override
  bool shouldRepaint(_GridPainter oldDelegate) => false;
}

class _SeriesPainter extends CustomPainter {
  _SeriesPainter({
    required this.values,
    required this.geometry,
    required this.color,
    required this.dashed,
    required this.progress,
  });

  final List<double> values;
  final _Geometry geometry;
  final Color color;
  final bool dashed;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty || progress <= 0) return;
    if (values.length == 1) {
      // One value has no line to draw: a dot where it lands.
      canvas.drawCircle(geometry.point(size, values, 0), 5 * progress, Paint()..color = color);
      return;
    }
    canvas.clipRect(Offset.zero & size);
    final path = _smoothPath([for (var i = 0; i < values.length; i++) geometry.point(size, values, i)]);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final metric in path.computeMetrics()) {
      final visible = metric.length * progress;
      if (!dashed) {
        canvas.drawPath(metric.extractPath(0, visible), paint);
        continue;
      }
      for (var at = 0.0; at < visible; at += 16) {
        canvas.drawPath(metric.extractPath(at, math.min(at + 8, visible)), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_SeriesPainter old) =>
      old.progress != progress || old.color != color || old.dashed != dashed || old.values != values;
}

class _MarkerPainter extends CustomPainter {
  _MarkerPainter({
    required this.series,
    required this.index,
    required this.geometry,
    required this.color,
    required this.pop,
  });

  final LineSeries series;
  final int index;
  final _Geometry geometry;
  final Color color;
  final double pop;

  @override
  void paint(Canvas canvas, Size size) {
    if (pop <= 0 || index < 0 || index >= series.values.length) return;
    final center = geometry.point(size, series.values, index);
    final radius = 7 * pop.clamp(0.0, 1.4);
    canvas.drawCircle(center, radius, Paint()..color = AppColors.white);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(_MarkerPainter old) => old.pop != pop || old.index != index || old.color != color;
}

/// A smooth curve through [points] that never overshoots between them
/// (monotone cubic interpolation), so a loss curve does not dip below itself.
Path _smoothPath(List<Offset> points) {
  final n = points.length;
  final path = Path()..moveTo(points.first.dx, points.first.dy);
  final slope = <double>[
    for (var i = 0; i < n - 1; i++) (points[i + 1].dy - points[i].dy) / (points[i + 1].dx - points[i].dx),
  ];
  final tangent = List<double>.filled(n, 0);
  tangent[0] = slope.first;
  tangent[n - 1] = slope.last;
  for (var i = 1; i < n - 1; i++) {
    tangent[i] = slope[i - 1] * slope[i] <= 0 ? 0 : (slope[i - 1] + slope[i]) / 2;
  }
  for (var i = 0; i < n - 1; i++) {
    if (slope[i] == 0) {
      tangent[i] = 0;
      tangent[i + 1] = 0;
      continue;
    }
    final a = tangent[i] / slope[i];
    final b = tangent[i + 1] / slope[i];
    final h = math.sqrt(a * a + b * b);
    if (h > 3) {
      tangent[i] = 3 * a / h * slope[i];
      tangent[i + 1] = 3 * b / h * slope[i];
    }
  }
  for (var i = 0; i < n - 1; i++) {
    final dx = (points[i + 1].dx - points[i].dx) / 3;
    path.cubicTo(
      points[i].dx + dx,
      points[i].dy + tangent[i] * dx,
      points[i + 1].dx - dx,
      points[i + 1].dy - tangent[i + 1] * dx,
      points[i + 1].dx,
      points[i + 1].dy,
    );
  }
  return path;
}
