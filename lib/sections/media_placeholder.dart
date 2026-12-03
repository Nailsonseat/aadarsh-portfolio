import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../widgets/lazy_asset_image.dart';

/// A labelled box standing in for a picture that has not been added yet (the
/// `.ph` boxes of the boards): the label is centred in DM Mono.
class MediaPlaceholder extends StatelessWidget {
  const MediaPlaceholder({
    super.key,
    required this.label,
    this.color = AppColors.chip,
    this.textColor = AppColors.ink2,
    this.alignment = Alignment.center,
  });

  final String label;
  final Color color;
  final Color textColor;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: color,
    child: Align(
      alignment: alignment,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: AppText.mono(12, color: textColor),
        ),
      ),
    ),
  );
}

/// Fills its box with the asset picture, or with a [MediaPlaceholder] showing
/// [label] while [asset] is null. Sections use this for every picture so a page
/// can be laid out before its screenshots exist.
class SectionImage extends StatelessWidget {
  const SectionImage({
    super.key,
    this.asset,
    required this.label,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.topCenter,
    this.placeholderColor = AppColors.chip,
    this.cacheWidth = 1600,
  });

  /// Flutter asset path (`lib/assets/images/...`), or null for a placeholder.
  final String? asset;

  /// Placeholder text, and the accessible description of the picture.
  final String label;
  final BoxFit fit;
  final Alignment alignment;
  final Color placeholderColor;
  final int? cacheWidth;

  @override
  Widget build(BuildContext context) {
    final asset = this.asset;
    if (asset == null) return MediaPlaceholder(label: label, color: placeholderColor);
    return LazyAssetImage(asset, fit: fit, alignment: alignment, cacheWidth: cacheWidth, semanticLabel: label);
  }
}
