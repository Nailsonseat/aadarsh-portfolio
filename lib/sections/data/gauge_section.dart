import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_text.dart';
import '../../widgets/entrance.dart';
import '../project_section.dart';
import 'data_common.dart';

/// Score gauge (board 31): one score out of a maximum, such as a judges' total,
/// an accuracy or a Lighthouse score. The arc fills with a long ease-out and the
/// caption rises once it lands.
///
/// Reading-width block: the 240 by 140 gauge with the number inside and the
/// [headline] and [caption] beside it (below it on narrow screens). A [value]
/// above [max] fills the arc, below zero leaves it empty. Pass [valueText]
/// when the printed number should differ from [value] ("92.4%", "A+").
///
/// ```dart
/// GaugeSection(
///   value: 78.33,
///   unit: 'of 100 points',
///   headline: 'Highest in the internal round',
///   caption: 'Smart India Hackathon 2023',
/// )
/// ```
class GaugeSection extends ProjectSection {
  const GaugeSection({
    super.title,
    required this.value,
    this.max = 100,
    this.valueText,
    this.unit = '',
    this.headline,
    this.caption,
    this.sample = false,
  });

  final double value;
  final double max;

  /// The big number as printed; defaults to [value].
  final String? valueText;

  /// Under the number ("of 100 points"); nothing when empty. Two short lines
  /// at most.
  final String unit;

  /// Beside the gauge ("Highest in the internal round").
  final String? headline;

  /// Under the headline ("Smart India Hackathon 2023").
  final String? caption;

  /// Shows the "sample data" badge.
  final bool sample;

  @override
  String get kind => 'gauge';

  @override
  List<SectionBlock> blocks(BuildContext context) => [
    SectionBlock(
      ChartFrame(
        sample: sample,
        child: _Gauge(section: this),
      ),
    ),
  ];
}

class _Gauge extends StatelessWidget {
  const _Gauge({required this.section});

  final GaugeSection section;

  static const double _width = 240;
  static const double _height = 140;

  @override
  Widget build(BuildContext context) {
    final palette = ProjectColors.of(context);
    final text = section.valueText ?? formatNumber(section.value);
    final fraction = section.max <= 0 ? 0.0 : (section.value / section.max).clamp(0.0, 1.0);
    return VisibleOnce(
      builder: (context, visible) => Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 28,
        runSpacing: 20,
        children: [
          Semantics(
            image: true,
            excludeSemantics: true,
            label: chartLabel(
              'Gauge',
              sample: section.sample,
              description: '$text ${section.unit}'.trim(),
              summary: section.headline ?? '',
            ),
            child: SizedBox(
              width: _width,
              height: _height,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Entrance(
                      play: visible,
                      delay: const Duration(milliseconds: 200),
                      duration: const Duration(milliseconds: 1400),
                      curve: AppMotion.expo,
                      builder: (context, t, _) => CustomPaint(
                        painter: _GaugePainter(fraction: fraction * t.clamp(0.0, 1.0), color: palette.strong),
                      ),
                      child: const SizedBox.shrink(),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 4,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Inside the arc there is room for about 150px; a longer
                        // number shrinks to fit.
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 150),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(text, style: AppText.display(40)),
                          ),
                        ),
                        // Two lines at most, inside the arc.
                        if (section.unit.isNotEmpty)
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 150),
                            child: Text(
                              section.unit,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.mono(12, color: AppColors.ink2, height: 1.3),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (section.headline != null || section.caption != null)
            riseIn(
              play: visible,
              delay: const Duration(milliseconds: 900),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 200),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 6,
                  children: [
                    if (section.headline != null) Text(section.headline!, style: AppText.display(20, height: 1.15)),
                    if (section.caption != null) Text(section.caption!, style: AppText.body(14, height: 1.4)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A half-circle track with a rounded arc on it, drawn on the board's 220 by
/// 125 unit canvas (arc radius 90, 22 thick) scaled to fit.
class _GaugePainter extends CustomPainter {
  _GaugePainter({required this.fraction, required this.color});

  final double fraction;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width / 220, size.height / 125);
    final origin = Offset((size.width - 220 * scale) / 2, (size.height - 125 * scale) / 2);
    final rect = Rect.fromCircle(center: origin + Offset(110 * scale, 115 * scale), radius: 90 * scale);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 22 * scale
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, math.pi, math.pi, false, paint..color = AppColors.chip);
    if (fraction > 0) canvas.drawArc(rect, math.pi, math.pi * fraction, false, paint..color = color);
  }

  @override
  bool shouldRepaint(_GaugePainter old) => old.fraction != fraction || old.color != color;
}
