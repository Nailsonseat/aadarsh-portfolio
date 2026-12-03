import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// A handwritten-style note: a white pill with a 1.5px outline, tilted a few
/// degrees. The scheme allows at most one per section.
class TagNote extends StatelessWidget {
  const TagNote({super.key, required this.text, required this.color, this.angle = -2});

  final String text;
  final Color color;

  /// Tilt in degrees.
  final double angle;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle * math.pi / 180,
      child: Container(
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: color, width: 1.5),
        ),
        // widthFactor keeps the note as wide as its text instead of filling the row.
        child: Center(
          widthFactor: 1,
          child: Text(text, style: AppText.body(14, color: color, weight: 600, height: 1)),
        ),
      ),
    );
  }
}
