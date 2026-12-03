import 'package:flutter/widgets.dart';
import 'package:portfolio_website/pages/home/home_content.dart';
import 'package:portfolio_website/theme/app_colors.dart';
import 'package:portfolio_website/theme/app_motion.dart';
import 'package:portfolio_website/theme/app_text.dart';
import 'package:portfolio_website/widgets/dashed_line.dart';
import 'package:portfolio_website/widgets/entrance.dart';
import 'package:portfolio_website/widgets/page_wrap.dart';
import 'package:portfolio_website/widgets/shapes.dart';
import 'package:portfolio_website/widgets/tag_note.dart';

/// "02 | Journey": a heading on the left, a dashed rail with one shape per
/// milestone on the right. The rail draws itself when it scrolls into view.
/// The white panel with rounded top corners continues into About.
class JourneySection extends StatelessWidget {
  const JourneySection({super.key});

  @override
  Widget build(BuildContext context) {
    final viewport = MediaQuery.sizeOf(context).width;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
      ),
      child: PageWrap(
        padding: const EdgeInsets.symmetric(vertical: 120),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final sideBySide = constraints.maxWidth >= 300 + 56 + 520;
            final heading = Reveal(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('02 | Journey', style: AppText.mono(14)),
                  const SizedBox(height: 14),
                  Semantics(
                    header: true,
                    child: Text(
                      'From one snake game to a startup',
                      style: AppText.display((viewport * .044).clamp(36, 60).toDouble(), height: 1.02),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const TagNote(text: 'The line draws as you scroll', color: AppColors.note),
                ],
              ),
            );
            const rail = _Rail();
            if (sideBySide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 1, child: heading),
                  const SizedBox(width: 56),
                  const Expanded(flex: 2, child: rail),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [heading, const SizedBox(height: 56), rail],
            );
          },
        ),
      ),
    );
  }
}

class _Rail extends StatelessWidget {
  const _Rail();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 44),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // The dashed line sits behind the markers, inset 12px top and bottom.
          Positioned(
            left: -31,
            top: 12,
            bottom: 12,
            width: 2.5,
            child: ExcludeSemantics(
              child: _RailReveal(child: const DashedLine(color: AppColors.dashed)),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < HomeContent.journey.length; i++) ...[
                if (i > 0) const SizedBox(height: 52),
                Reveal(
                  delay: Duration(milliseconds: 60 * i),
                  child: _Stop(stop: HomeContent.journey[i]),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Grows [child] downwards from the top over 1.4s once it is on screen.
class _RailReveal extends StatefulWidget {
  const _RailReveal({required this.child});

  final Widget child;

  @override
  State<_RailReveal> createState() => _RailRevealState();
}

class _RailRevealState extends State<_RailReveal> {
  @override
  Widget build(BuildContext context) {
    return VisibleOnce(
      builder: (context, visible) => Entrance(
        play: visible,
        duration: const Duration(milliseconds: 1400),
        curve: AppMotion.inOut,
        builder: (context, t, child) => ClipRect(clipper: _TopFractionClipper(t), child: child),
        child: widget.child,
      ),
    );
  }
}

class _TopFractionClipper extends CustomClipper<Rect> {
  _TopFractionClipper(this.fraction);

  final double fraction;

  @override
  Rect getClip(Size size) => Rect.fromLTWH(0, 0, size.width, size.height * fraction.clamp(0, 1));

  @override
  bool shouldReclip(_TopFractionClipper old) => old.fraction != fraction;
}

class _Stop extends StatelessWidget {
  const _Stop({required this.stop});

  final JourneyStop stop;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: -44,
          top: 0,
          child: ExcludeSemantics(
            child: ShapeBlock(kind: stop.kind, color: stop.color, width: 28, tileRadius: 8),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(stop.when, style: AppText.mono(13)),
            const SizedBox(height: 8),
            Text(stop.title, style: AppText.display(28, height: 1.15)),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Text(stop.text, style: AppText.body(17)),
            ),
          ],
        ),
      ],
    );
  }
}
