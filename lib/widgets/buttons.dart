import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_text.dart';
import 'nudge.dart';
import 'pressable.dart';

/// The glyph that steps forward on hover.
class ArrowGlyph extends StatelessWidget {
  const ArrowGlyph({super.key, required this.active, this.glyph = '→', this.size = 18, this.color = AppColors.ink});

  final bool active;
  final String glyph;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Nudge(
      active: active,
      offset: const Offset(6, 0),
      child: Text(glyph, style: AppText.body(size, color: color, height: 1)),
    ),
  );
}

enum _PillStyle { ink, line }

/// Pill button with an ink fill: turns cobalt on hover.
class InkButton extends StatelessWidget {
  const InkButton({super.key, required this.label, required this.onTap, this.height = 56, this.showArrow = false});

  final String label;
  final VoidCallback onTap;
  final double height;
  final bool showArrow;

  @override
  Widget build(BuildContext context) =>
      _PillButton(style: _PillStyle.ink, label: label, onTap: onTap, height: height, showArrow: showArrow);
}

/// Outlined pill button: fills with ink on hover. [showDownloadIcon] draws a
/// download arrow before the label.
class LineButton extends StatelessWidget {
  const LineButton({
    super.key,
    required this.label,
    required this.onTap,
    this.height = 56,
    this.showDownloadIcon = false,
  });

  final String label;
  final VoidCallback onTap;
  final double height;
  final bool showDownloadIcon;

  @override
  Widget build(BuildContext context) => _PillButton(
    style: _PillStyle.line,
    label: label,
    onTap: onTap,
    height: height,
    showDownloadIcon: showDownloadIcon,
  );
}

class _PillButton extends StatelessWidget {
  const _PillButton({
    required this.style,
    required this.label,
    required this.onTap,
    required this.height,
    this.showArrow = false,
    this.showDownloadIcon = false,
  });

  final _PillStyle style;
  final String label;
  final VoidCallback onTap;
  final double height;
  final bool showArrow;
  final bool showDownloadIcon;

  @override
  Widget build(BuildContext context) {
    final compact = height < 50;
    return Pressable(
      onTap: onTap,
      semanticLabel: label,
      builder: (context, hovered) => Nudge(
        active: hovered,
        offset: const Offset(0, -3),
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: hovered ? 1 : 0),
          duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.hover,
          curve: Curves.ease,
          builder: (context, t, _) {
            final (bg, fg) = switch (style) {
              _PillStyle.ink => (
                Color.lerp(AppColors.ink, AppColors.cobalt, t)!,
                Color.lerp(AppColors.paper, AppColors.white, t)!,
              ),
              _PillStyle.line => (
                Color.lerp(const Color(0x0016161D), AppColors.ink, t)!,
                Color.lerp(AppColors.ink, AppColors.paper, t)!,
              ),
            };
            return Container(
              height: height,
              padding: EdgeInsets.symmetric(horizontal: compact ? 20 : 28),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(999),
                border: style == _PillStyle.line ? Border.all(color: AppColors.ink, width: 1.5) : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (showDownloadIcon) ...[
                    CustomPaint(size: const Size.square(16), painter: _DownloadPainter(fg)),
                    const SizedBox(width: 10),
                  ],
                  Text(label, style: AppText.body(compact ? 15 : 16, color: fg, weight: 600, height: 1)),
                  if (showArrow) ...[const SizedBox(width: 10), ArrowGlyph(active: hovered, color: fg)],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _DownloadPainter extends CustomPainter {
  _DownloadPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2 * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path()
      ..moveTo(12 * s, 4 * s)
      ..lineTo(12 * s, 15 * s)
      ..moveTo(7 * s, 10 * s)
      ..lineTo(12 * s, 15 * s)
      ..lineTo(17 * s, 10 * s)
      ..moveTo(5 * s, 20 * s)
      ..lineTo(19 * s, 20 * s);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_DownloadPainter old) => old.color != color;
}

/// Text link with a cobalt underline and a forward arrow ("All 21 projects →").
class ArrowLink extends StatelessWidget {
  const ArrowLink({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    isLink: true,
    semanticLabel: label,
    focusRadius: BorderRadius.circular(8),
    builder: (context, hovered) => Nudge(
      active: hovered,
      offset: const Offset(0, -3),
      child: SizedBox(
        height: 46,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.only(bottom: 3),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.cobalt, width: 2)),
              ),
              child: Text(label, style: AppText.body(16, color: AppColors.ink, weight: 600, height: 1.2)),
            ),
            const SizedBox(width: 8),
            ArrowGlyph(active: hovered),
          ],
        ),
      ),
    ),
  );
}

/// Navigation text link: a cobalt underline grows in from the left on hover.
class NavTextLink extends StatelessWidget {
  const NavTextLink({super.key, required this.label, required this.onTap, this.current = false});

  final String label;
  final VoidCallback onTap;

  /// The page the visitor is on: the underline stays drawn.
  final bool current;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    isLink: true,
    semanticLabel: current ? '$label, current page' : label,
    focusRadius: BorderRadius.circular(6),
    builder: (context, hovered) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 12),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(label, style: AppText.body(16, color: AppColors.ink, weight: 500, height: 1.4)),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 2,
            child: AnimatedFractionallySizedBox(
              duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.hover,
              curve: AppMotion.expo,
              alignment: Alignment.centerLeft,
              widthFactor: hovered || current ? 1 : 0,
              child: const ColoredBox(color: AppColors.cobalt),
            ),
          ),
        ],
      ),
    ),
  );
}
