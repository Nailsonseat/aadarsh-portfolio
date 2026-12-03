import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:portfolio_website/pages/home/home_content.dart';
import 'package:portfolio_website/theme/app_colors.dart';
import 'package:portfolio_website/theme/app_text.dart';
import 'package:portfolio_website/widgets/auto_fit_grid.dart';
import 'package:portfolio_website/widgets/entrance.dart';
import 'package:portfolio_website/widgets/page_wrap.dart';

/// "03 | About": a taped-up polaroid, a few paragraphs and three fact tiles.
/// Sits on the same white panel as the journey above it.
class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  static const double _gap = 64;
  static const double _photoBasis = 280;
  static const double _photoMax = 380;
  static const double _textBasis = 480;

  @override
  Widget build(BuildContext context) {
    final viewport = MediaQuery.sizeOf(context).width;
    return ColoredBox(
      color: AppColors.white,
      child: PageWrap(
        padding: const EdgeInsets.only(top: 24, bottom: 128),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final sideBySide = width >= _photoBasis + _gap + _textBasis;
            final photoWidth = sideBySide
                ? math.min(_photoMax, _photoBasis + (width - _gap - _photoBasis - _textBasis) / 2)
                : math.min(_photoMax, width);
            final photo = SizedBox(
              width: photoWidth,
              child: const Reveal(child: _Polaroid()),
            );
            final text = _Text(headingSize: (viewport * .044).clamp(36, 60).toDouble());
            if (sideBySide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  photo,
                  const SizedBox(width: _gap),
                  Expanded(child: text),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                photo,
                const SizedBox(height: _gap),
                text,
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Polaroid extends StatelessWidget {
  const _Polaroid();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: 'Photo of Aadarsh, ${HomeContent.photoCaption}',
      child: Transform.rotate(
        angle: -3 * math.pi / 180,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(6),
                boxShadow: const [
                  BoxShadow(color: AppColors.line, offset: Offset(0, 2)),
                  BoxShadow(color: AppColors.line, spreadRadius: 1),
                ],
              ),
              child: Column(
                children: [
                  AspectRatio(
                    aspectRatio: 1,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: ExcludeSemantics(
                        child: Image.asset(
                          'lib/assets/images/profile_pic/profile_pic_flipped.png',
                          fit: BoxFit.cover,
                          cacheWidth: 760,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 12, 4, 16),
                    child: Text(
                      HomeContent.photoCaption,
                      textAlign: TextAlign.center,
                      style: AppText.mono(13, color: AppColors.ink2),
                    ),
                  ),
                ],
              ),
            ),
            // A strip of yellow tape holding it up.
            Positioned(
              top: -14,
              left: 0,
              right: 0,
              child: FractionallySizedBox(
                alignment: const Alignment(-.24, 0),
                widthFactor: .26,
                child: Transform.rotate(
                  angle: 4 * math.pi / 180,
                  child: Container(height: 28, color: AppColors.butter.withValues(alpha: .85)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Text extends StatelessWidget {
  const _Text({required this.headingSize});

  final double headingSize;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Reveal(child: Text('03 | About', style: AppText.mono(14))),
        const SizedBox(height: 18),
        Reveal(
          child: Semantics(
            header: true,
            child: Text("Namaste. I'm Aadarsh.", style: AppText.display(headingSize, height: 1.02)),
          ),
        ),
        for (final paragraph in HomeContent.aboutParagraphs) ...[
          const SizedBox(height: 18),
          Reveal(child: Text(paragraph, style: AppText.body(18, height: 1.65))),
        ],
        const SizedBox(height: 26),
        Reveal(
          child: AutoFitGrid(
            minCellWidth: 160,
            gap: 12,
            children: [for (final fact in HomeContent.aboutFacts) _Fact(fact: fact)],
          ),
        ),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.fact});

  final AboutFact fact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: fact.color, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(fact.label, style: AppText.mono(12, color: AppColors.ink2)),
          const SizedBox(height: 4),
          Text(fact.value, style: AppText.body(16, color: AppColors.ink, weight: 600, height: 1.4)),
        ],
      ),
    );
  }
}
