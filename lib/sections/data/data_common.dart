import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_text.dart';
import '../../widgets/entrance.dart';

/// The small "sample data" pill that marks a chart whose numbers only show
/// its shape. Real values replace the data and drop the flag.
class SampleBadge extends StatelessWidget {
  const SampleBadge({super.key});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: AppColors.line),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      child: Text('sample data', style: AppText.mono(11, height: 1.4)),
    ),
  );
}

/// Room for the [SampleBadge] above a chart: the badge sits in the top right
/// corner and [child] starts below it.
class ChartFrame extends StatelessWidget {
  const ChartFrame({super.key, required this.sample, required this.child});

  final bool sample;
  final Widget child;

  /// Height the badge takes above the chart.
  static const double badgeSpace = 30;

  @override
  Widget build(BuildContext context) {
    if (!sample) return child;
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.only(top: badgeSpace),
          child: child,
        ),
        const Positioned(right: 0, top: 0, child: ExcludeSemantics(child: SampleBadge())),
      ],
    );
  }
}

/// "Bar chart, sample data: ..." / "Bar chart: ...": the accessible name of a
/// chart, which also carries a summary of its numbers.
String chartLabel(String kind, {required bool sample, required String description, String summary = ''}) {
  final head = sample ? '$kind, sample data' : kind;
  return [head, description, summary].where((part) => part.isNotEmpty).join(': ');
}

/// Shows a number as short as it can be: `81`, `0.5`, `78.33`.
String formatNumber(num value, {int maxDecimals = 2}) {
  final fixed = value.toStringAsFixed(maxDecimals);
  if (!fixed.contains('.')) return fixed;
  return fixed.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
}

/// A number that counts up from 0 to [end] once [play] turns true, ending on
/// exactly `end.toStringAsFixed(decimals)`. With reduced motion it shows the
/// final number straight away.
class CountUpText extends StatelessWidget {
  const CountUpText({
    super.key,
    required this.play,
    required this.end,
    required this.style,
    this.decimals = 0,
    this.prefix = '',
    this.suffix = '',
    this.delay = const Duration(milliseconds: 200),
    this.duration = const Duration(milliseconds: 1400),
  });

  final bool play;
  final num end;
  final TextStyle style;
  final int decimals;
  final String prefix;
  final String suffix;
  final Duration delay;
  final Duration duration;

  @override
  Widget build(BuildContext context) => Entrance(
    play: play,
    delay: delay,
    duration: duration,
    curve: AppMotion.expo,
    builder: (context, t, _) => Text(
      '$prefix${(end * t.clamp(0.0, 1.0)).toStringAsFixed(decimals)}$suffix',
      style: style,
      maxLines: 1,
      softWrap: false,
    ),
    child: const SizedBox.shrink(),
  );
}

/// Rises 16px while fading in, after [delay] (the board's `.rise`).
Widget riseIn({required bool play, Duration delay = Duration.zero, required Widget child}) =>
    Entrance.rise(play: play, delay: delay, distance: 16, child: child);

/// Scales up from [from] with a spring and fades in (the board's `.pop`).
Widget popIn({
  required bool play,
  Duration delay = Duration.zero,
  Duration duration = const Duration(milliseconds: 500),
  double from = .5,
  Alignment alignment = Alignment.center,
  required Widget child,
}) => Entrance(
  play: play,
  delay: delay,
  duration: duration,
  curve: AppMotion.spring,
  builder: (context, t, child) => Opacity(
    opacity: t.clamp(0.0, 1.0),
    child: Transform.scale(scale: from + (1 - from) * t, alignment: alignment, child: child),
  ),
  child: child,
);

/// Width of [text] set in [style] on one line, at the reader's text size. Used
/// to keep columns that line up (ranks, percentages) as wide as their widest
/// entry.
double measureText(BuildContext context, String text, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

/// Whether the text colour on [background] should be ink (light washes) or
/// white (strong colours).
Color onColor(Color background) => background.computeLuminance() > .45 ? AppColors.ink : AppColors.white;
