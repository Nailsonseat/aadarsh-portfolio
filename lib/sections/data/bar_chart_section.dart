import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_text.dart';
import '../../widgets/entrance.dart';
import '../project_section.dart';
import 'data_common.dart';

/// How strongly a bar is coloured: a wash, halfway, or the project's strong
/// colour (the best result).
enum BarTone { soft, mid, strong }

/// One bar: a [label] under it and a [value] on its hover tag.
class BarDatum {
  const BarDatum(this.label, this.value, {this.tone});

  final String label;
  final double value;

  /// Left out, the tallest bar is strong, the next two are mid and the rest
  /// soft.
  final BarTone? tone;
}

/// Bar chart (board 25): compare a few values, such as the accuracy of each
/// model tried. Bars grow from the axis with a small bounce, 80ms apart; a
/// value tag pops above a bar on hover or keyboard focus.
class BarChartSection extends ProjectSection {
  const BarChartSection({
    super.title,
    required this.bars,
    this.description = 'values compared',
    this.unit = '%',
    this.min = 0,
    this.max,
    this.sample = false,
  });

  final List<BarDatum> bars;

  /// What the chart shows, for screen readers ("accuracy of five models").
  final String description;

  /// Appended to the value tag ("81%").
  final String unit;

  /// Value at the axis. The board starts at 60 so small gaps stay visible.
  final double min;

  /// Value at the top of the chart; defaults to the tallest bar.
  final double? max;

  /// Shows the "sample data" badge.
  final bool sample;

  @override
  String get kind => 'chart';

  @override
  List<SectionBlock> blocks(BuildContext context) => [
    SectionBlock(
      media: true,
      Semantics(
        image: true,
        label: chartLabel(
          'Bar chart',
          sample: sample,
          description: description,
          summary: [for (final b in bars) '${b.label} ${formatNumber(b.value)}$unit'].join(', '),
        ),
        excludeSemantics: true,
        child: ChartFrame(
          sample: sample,
          child: _BarChart(section: this),
        ),
      ),
    ),
  ];

  BarTone toneOf(int index) {
    final explicit = bars[index].tone;
    if (explicit != null) return explicit;
    final rank = bars.where((b) => b.value > bars[index].value).length;
    return rank == 0
        ? BarTone.strong
        : rank <= 2
        ? BarTone.mid
        : BarTone.soft;
  }
}

class _BarChart extends StatelessWidget {
  const _BarChart({required this.section});

  final BarChartSection section;

  static const double _plotHeight = 220;

  /// Room above the plot for the value tag of the tallest bar.
  static const double _tagSpace = 30;
  static const double _gap = 14;

  @override
  Widget build(BuildContext context) {
    final palette = ProjectColors.of(context);
    final bars = section.bars;
    final top = section.max ?? bars.fold<double>(section.min + 1, (m, b) => b.value > m ? b.value : m);
    final range = top - section.min;
    Color colorOf(int i) => switch (section.toneOf(i)) {
      BarTone.soft => palette.soft,
      BarTone.mid => Color.lerp(palette.soft, palette.strong, .27)!,
      BarTone.strong => palette.strong,
    };
    return VisibleOnce(
      builder: (context, visible) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: _tagSpace + _plotHeight,
            child: Stack(
              children: [
                Positioned.fill(
                  top: _tagSpace,
                  child: const CustomPaint(painter: _PlotPainter()),
                ),
                Positioned.fill(
                  left: 4,
                  right: 4,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < bars.length; i++) ...[
                        if (i > 0) const SizedBox(width: _gap),
                        Expanded(
                          child: _BarColumn(
                            index: i,
                            fraction: ((bars[i].value - section.min) / range).clamp(0.0, 1.0),
                            color: colorOf(i),
                            tag: '${formatNumber(bars[i].value)}${section.unit}',
                            play: visible,
                            plotHeight: _plotHeight,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
            child: Row(
              children: [
                for (var i = 0; i < bars.length; i++) ...[
                  if (i > 0) const SizedBox(width: _gap),
                  Expanded(
                    child: Text(
                      bars[i].label,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.mono(11, color: AppColors.ink2),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Gridlines every 55px and the axis under the bars.
class _PlotPainter extends CustomPainter {
  const _PlotPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = AppColors.line
      ..strokeWidth = 1;
    for (var k = 1; k <= 4; k++) {
      final y = size.height - k * (size.height / 4) + .5;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    final axis = Paint()
      ..color = AppColors.ink
      ..strokeWidth = 1.5;
    canvas.drawLine(Offset(0, size.height - .75), Offset(size.width, size.height - .75), axis);
  }

  @override
  bool shouldRepaint(_PlotPainter oldDelegate) => false;
}

class _BarColumn extends StatefulWidget {
  const _BarColumn({
    required this.index,
    required this.fraction,
    required this.color,
    required this.tag,
    required this.play,
    required this.plotHeight,
  });

  final int index;
  final double fraction;
  final Color color;
  final String tag;
  final bool play;
  final double plotHeight;

  @override
  State<_BarColumn> createState() => _BarColumnState();
}

class _BarColumnState extends State<_BarColumn> {
  bool _hovered = false;
  bool _focused = false;

  bool get _active => _hovered || _focused;

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.reduced(context) ? Duration.zero : const Duration(milliseconds: 300);
    final barHeight = widget.fraction * widget.plotHeight;
    return FocusableActionDetector(
      onShowHoverHighlight: (value) => setState(() => _hovered = value),
      onShowFocusHighlight: (value) => setState(() => _focused = value),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: barHeight,
            child: Entrance(
              play: widget.play,
              delay: Duration(milliseconds: 80 * widget.index),
              duration: AppMotion.hero,
              curve: AppMotion.spring,
              builder: (context, t, child) => Transform(
                alignment: Alignment.bottomCenter,
                transform: Matrix4.diagonal3Values(1, t < 0 ? 0 : t, 1),
                child: child,
              ),
              child: AnimatedContainer(
                key: ValueKey('bar-${widget.index}'),
                duration: duration,
                decoration: BoxDecoration(
                  color: _active ? Color.lerp(widget.color, const Color(0xFF000000), .08) : widget.color,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12), bottom: Radius.circular(4)),
                ),
              ),
            ),
          ),
          Positioned(
            left: -20,
            right: -20,
            bottom: barHeight + 6,
            child: IgnorePointer(
              child: Center(
                child: TweenAnimationBuilder<double>(
                  key: ValueKey('bar-tip-${widget.index}'),
                  tween: Tween<double>(end: _active ? 1 : 0),
                  duration: duration,
                  curve: AppMotion.spring,
                  builder: (context, t, child) => Opacity(
                    opacity: t.clamp(0.0, 1.0),
                    child: Transform.translate(offset: Offset(0, 6 * (1 - t)), child: child),
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: AppColors.ink, borderRadius: BorderRadius.circular(8)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      child: Text(widget.tag, style: AppText.mono(12, color: AppColors.paper, height: 1.3)),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
