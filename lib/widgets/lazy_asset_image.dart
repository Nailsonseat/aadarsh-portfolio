import 'package:flutter/widgets.dart';
import 'package:visibility_detector/visibility_detector.dart';

/// An asset image that is only loaded once it scrolls into view, then fades
/// in. Keeps the first load of long pages light.
class LazyAssetImage extends StatefulWidget {
  const LazyAssetImage(
    this.asset, {
    super.key,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.topCenter,
    this.cacheWidth,
    this.semanticLabel,
  });

  final String asset;
  final BoxFit fit;
  final Alignment alignment;

  /// Decode width in physical pixels; the banners are far larger than they
  /// are shown.
  final int? cacheWidth;
  final String? semanticLabel;

  @override
  State<LazyAssetImage> createState() => _LazyAssetImageState();
}

class _LazyAssetImageState extends State<LazyAssetImage> {
  final Key _detectorKey = UniqueKey();
  bool _load = false;

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: _detectorKey,
      onVisibilityChanged: (info) {
        if (!_load && info.visibleFraction > 0 && mounted) setState(() => _load = true);
      },
      child: _load
          ? Image.asset(
              widget.asset,
              fit: widget.fit,
              alignment: widget.alignment,
              cacheWidth: widget.cacheWidth,
              width: double.infinity,
              height: double.infinity,
              semanticLabel: widget.semanticLabel,
              excludeFromSemantics: widget.semanticLabel == null,
              frameBuilder: (context, child, frame, wasSynchronouslyLoaded) => AnimatedOpacity(
                opacity: frame == null && !wasSynchronouslyLoaded ? 0 : 1,
                duration: const Duration(milliseconds: 300),
                child: child,
              ),
            )
          : const SizedBox.expand(),
    );
  }
}
