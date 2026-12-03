import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// An asset picture, raster or SVG by its file extension.
///
/// Logos are SVG and screenshots are PNG or JPEG; sections hand over a path
/// and do not care which it is.
class AssetPicture extends StatelessWidget {
  const AssetPicture(
    this.asset, {
    super.key,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.topCenter,
    this.cacheWidth,
    this.semanticLabel,
    this.frameBuilder,
  });

  final String asset;
  final BoxFit fit;
  final Alignment alignment;

  /// Decode width in physical pixels, for rasters only.
  final int? cacheWidth;
  final String? semanticLabel;

  /// For rasters only: wraps the decoded picture, to fade it in.
  final ImageFrameBuilder? frameBuilder;

  static bool isSvg(String asset) => asset.toLowerCase().endsWith('.svg');

  @override
  Widget build(BuildContext context) {
    if (isSvg(asset)) {
      return SvgPicture.asset(asset, fit: fit, alignment: alignment, semanticsLabel: semanticLabel);
    }
    return Image.asset(
      asset,
      fit: fit,
      alignment: alignment,
      cacheWidth: cacheWidth,
      width: double.infinity,
      height: double.infinity,
      semanticLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
      frameBuilder: frameBuilder,
    );
  }
}
