import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../all_projects.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_text.dart';
import 'lazy_asset_image.dart';
import 'shapes.dart';

/// A frame cut off at the bottom edge of its parent with the project banner
/// in it: the "screenshot" peeking out of a card. Tilts up on hover.
class ProjectShot extends StatelessWidget {
  const ProjectShot({
    super.key,
    required this.hovered,
    required this.project,
    required this.radius,
    this.fit = BoxFit.cover,
  });

  final bool hovered;
  final Project project;
  final double radius;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: hovered ? 1 : 0),
      duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.reveal,
      curve: AppMotion.expo,
      builder: (context, t, child) => Transform.translate(
        offset: Offset(0, -8 * t),
        child: Transform.rotate(angle: -1.5 * math.pi / 180 * t, child: child),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(radius)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: ExcludeSemantics(child: LazyAssetImage(project.image, fit: fit, cacheWidth: 1100)),
        ),
      ),
    );
  }
}

/// The category line on a card: its glyph and name in DM Mono.
class CategoryLabel extends StatelessWidget {
  const CategoryLabel({super.key, required this.glyph, required this.label});

  final ShapeKind glyph;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CategoryGlyph(kind: glyph, color: AppColors.ink),
        const SizedBox(width: 8),
        Flexible(
          child: Text(label, style: AppText.mono(13, color: AppColors.ink2)),
        ),
      ],
    );
  }
}
