import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/widgets.dart';

import '../../sections/project_section.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_text.dart';
import '../../widgets/pressable.dart';
import 'fold_math.dart';

/// One row of the table of contents.
typedef TocEntry = ({String title, String kind});

/// "On this page": a white card pinned beside the text with a row per
/// section, a marker that follows the section being read and a progress bar.
/// It collapses to a pill showing only the current section.
class TocPanel extends StatelessWidget {
  const TocPanel({
    super.key,
    required this.entries,
    required this.active,
    required this.progress,
    required this.collapsed,
    required this.palette,
    required this.onToggle,
    required this.onPick,
    this.fullWidth = false,
  });

  final List<TocEntry> entries;
  final int active;
  final ValueListenable<double> progress;
  final bool collapsed;
  final ProjectPalette palette;
  final VoidCallback onToggle;
  final ValueChanged<int> onPick;

  /// Fill the available width instead of the pinned card's 260 or 240 (the
  /// narrow layout, where the card is not pinned).
  final bool fullWidth;

  static const double _rowHeight = 44;

  @override
  Widget build(BuildContext context) {
    final reduced = AppMotion.reduced(context);
    final duration = reduced ? Duration.zero : const Duration(milliseconds: 520);
    final card = Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
        boxShadow: const [
          BoxShadow(color: Color(0x5916161D), blurRadius: 30, offset: Offset(0, 10), spreadRadius: -18),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Header(
            count: entries.length,
            active: active,
            title: entries.isEmpty ? '' : entries[active.clamp(0, entries.length - 1)].title,
            collapsed: collapsed,
            onToggle: onToggle,
          ),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(end: collapsed ? 0 : 1),
            duration: duration,
            curve: AppMotion.expo,
            builder: (context, t, child) => ClipRect(
              child: Align(alignment: Alignment.topCenter, heightFactor: t.clamp(0.0, 1.0), child: child),
            ),
            child: ExcludeFocus(
              excluding: collapsed,
              child: ExcludeSemantics(
                excluding: collapsed,
                child: AnimatedOpacity(
                  opacity: collapsed ? 0 : 1,
                  duration: reduced ? Duration.zero : AppMotion.hover,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Stack(
                      children: [
                        AnimatedPositioned(
                          duration: reduced ? Duration.zero : AppMotion.hover,
                          curve: AppMotion.spring,
                          left: 10,
                          top: 15 + active * _rowHeight,
                          child: ExcludeSemantics(
                            child: DecoratedBox(
                              decoration: BoxDecoration(color: palette.strong, shape: BoxShape.circle),
                              child: const SizedBox.square(dimension: 14),
                            ),
                          ),
                        ),
                        Column(
                          children: [
                            for (final (i, entry) in entries.indexed)
                              _Row(entry: entry, current: i == active, onTap: () => onPick(i)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
            child: ExcludeSemantics(
              child: ValueListenableBuilder<double>(
                valueListenable: progress,
                builder: (context, value, _) => ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: SizedBox(
                    height: 4,
                    child: ColoredBox(
                      color: AppColors.chip,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: FractionallySizedBox(
                          widthFactor: value.clamp(0.0, 1.0),
                          child: ColoredBox(color: palette.strong, child: const SizedBox.expand()),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    return Semantics(
      container: true,
      label: 'On this page',
      child: fullWidth
          ? card
          : AnimatedContainer(
              duration: duration,
              curve: AppMotion.expo,
              width: collapsed ? FoldMath.pillWidth : FoldMath.tocWidth,
              child: card,
            ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.count,
    required this.active,
    required this.title,
    required this.collapsed,
    required this.onToggle,
  });

  final int count;
  final int active;
  final String title;
  final bool collapsed;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Row(
        children: [
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'On this page | ${count == 0 ? 0 : active + 1}/$count',
                  maxLines: 1,
                  style: AppText.mono(12, color: AppColors.muted, height: 1.3),
                ),
                if (collapsed) ...[
                  const SizedBox(height: 2),
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body(14, color: AppColors.ink, weight: 600, height: 1.3),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Pressable(
            onTap: onToggle,
            semanticLabel: collapsed ? 'Expand table of contents' : 'Collapse table of contents',
            builder: (context, hovered) => AnimatedContainer(
              duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.hover,
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: hovered ? AppColors.line : const Color(0xFFF3F1EC),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(end: collapsed ? .5 : 0),
                  duration: AppMotion.reduced(context) ? Duration.zero : const Duration(milliseconds: 520),
                  curve: AppMotion.spring,
                  builder: (context, turns, child) =>
                      Transform.rotate(angle: turns * 2 * 3.141592653589793, child: child),
                  child: const SizedBox.square(dimension: 18, child: CustomPaint(painter: _ChevronPainter())),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChevronPainter extends CustomPainter {
  const _ChevronPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    final paint = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2 * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
      Path()
        ..moveTo(6 * s, 15 * s)
        ..lineTo(12 * s, 9 * s)
        ..lineTo(18 * s, 15 * s),
      paint,
    );
  }

  @override
  bool shouldRepaint(_ChevronPainter oldDelegate) => false;
}

class _Row extends StatelessWidget {
  const _Row({required this.entry, required this.current, required this.onTap});

  final TocEntry entry;
  final bool current;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: current,
      child: Pressable(
        onTap: onTap,
        isLink: true,
        semanticLabel: entry.title,
        focusRadius: BorderRadius.circular(12),
        builder: (context, hovered) => AnimatedContainer(
          duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.hover,
          height: TocPanel._rowHeight,
          padding: const EdgeInsets.fromLTRB(36, 0, 10, 0),
          decoration: BoxDecoration(
            color: hovered ? const Color(0xFFF3F1EC) : const Color(0x00F3F1EC),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  entry.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body(
                    15,
                    weight: current ? 600 : 500,
                    height: 1.2,
                    color: current || hovered ? AppColors.ink : AppColors.muted,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(entry.kind, style: AppText.mono(11, color: AppColors.muted, height: 1)),
            ],
          ),
        ),
      ),
    );
  }
}
