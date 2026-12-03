import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../media_placeholder.dart';

/// A picture of a media section: an asset, or a labelled placeholder while the
/// asset does not exist yet.
class MediaPicture {
  const MediaPicture({this.asset, required this.label, this.color = AppColors.chip});

  /// Flutter asset path (`lib/assets/images/...`), or null for a placeholder.
  final String? asset;

  /// Placeholder text, and the accessible description of the picture.
  final String label;

  /// Placeholder fill.
  final Color color;

  /// Fills its box with the picture or the placeholder.
  Widget build({BoxFit fit = BoxFit.cover, Alignment alignment = Alignment.topCenter, int cacheWidth = 1600}) =>
      SectionImage(
        asset: asset,
        label: label,
        fit: fit,
        alignment: alignment,
        placeholderColor: color,
        cacheWidth: cacheWidth,
      );

  /// A small version of the picture for a filmstrip: the picture itself, or
  /// just its colour while it is a placeholder (a label would not fit).
  Widget buildThumb({Alignment alignment = Alignment.center}) => asset == null
      ? ColoredBox(color: color, child: const SizedBox.expand())
      : SectionImage(asset: asset, label: label, alignment: alignment, cacheWidth: 240);
}
