import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_text.dart';
import '../../widgets/asset_picture.dart';
import '../../widgets/entrance.dart';
import '../../widgets/pressable.dart';
import '../project_section.dart';
import 'lightbox.dart';
import 'media_colors.dart';
import 'media_nav_button.dart';
import 'media_picture.dart';

/// Image (board 14): a single screenshot or photo with a caption. It rises in,
/// zooms slowly on hover and opens full screen when tapped.
///
/// The frame is 16:10 unless you say otherwise. Give [aspectRatio] when you
/// know the picture's shape (a phone screenshot is about 0.46), or set
/// [natural] to take it from the picture itself. A frame narrower than the
/// column (a portrait picture, capped at [maxHeight]) is centred, caption
/// included.
///
/// ```dart
/// ImageSection(
///   asset: 'lib/assets/images/project_images/acharya_setu/Acharya_Setu_Question_Distribution.png',
///   caption: 'Teachers hand out questions as assignments, tests or exams',
///   figure: 3,
///   natural: true,
/// )
/// ```
class ImageSection extends ProjectSection {
  const ImageSection({
    super.title,
    this.asset,
    required this.caption,
    this.figure,
    this.label = 'screenshot',
    this.aspectRatio = 16 / 10,
    this.fit = BoxFit.cover,
    this.natural = false,
    this.maxHeight = 720,
  });

  /// Flutter asset path, or null to show a placeholder.
  final String? asset;

  /// What the reader should notice. Also the picture's accessible description.
  final String caption;

  /// Figure number shown before the caption ("Fig. 1").
  final int? figure;

  /// Placeholder text while [asset] is null.
  final String label;

  /// Shape of the frame; the picture is cropped to it unless [fit] says otherwise.
  final double aspectRatio;
  final BoxFit fit;

  /// Use the picture's own shape for the frame, so nothing is cropped. Until
  /// the picture has loaded (and for SVG) [aspectRatio] is used.
  final bool natural;

  /// The frame is never taller than this; a narrower frame is centred in the column.
  final double maxHeight;

  @override
  String get kind => 'image';

  @override
  List<SectionBlock> blocks(BuildContext context) => [
    SectionBlock(
      ImageFigure(
        asset: asset,
        caption: caption,
        figure: figure,
        label: label,
        aspectRatio: aspectRatio,
        fit: fit,
        natural: natural,
        maxHeight: maxHeight,
      ),
      media: true,
    ),
  ];
}

/// The figure of an [ImageSection]: frame, zoom badge and caption.
class ImageFigure extends StatefulWidget {
  const ImageFigure({
    super.key,
    this.asset,
    required this.caption,
    this.figure,
    this.label = 'screenshot',
    this.aspectRatio = 16 / 10,
    this.fit = BoxFit.cover,
    this.natural = false,
    this.maxHeight = 720,
  });

  final String? asset;
  final String caption;
  final int? figure;
  final String label;
  final double aspectRatio;
  final BoxFit fit;
  final bool natural;
  final double maxHeight;

  @override
  State<ImageFigure> createState() => _ImageFigureState();
}

class _ImageFigureState extends State<ImageFigure> {
  final Object _heroTag = Object();
  ImageStream? _stream;
  ImageStreamListener? _listener;
  double? _naturalAspect;
  bool _seen = false;

  /// Reads the picture's size once the figure is on screen, to give the frame its shape.
  void _measure() {
    final asset = widget.asset;
    if (!widget.natural || asset == null || AssetPicture.isSvg(asset) || _stream != null) return;
    final stream = AssetImage(asset).resolve(createLocalImageConfiguration(context));
    final listener = ImageStreamListener((info, _) {
      final aspect = info.image.width / info.image.height;
      if (mounted && aspect != _naturalAspect) setState(() => _naturalAspect = aspect);
    }, onError: (_, _) {});
    stream.addListener(listener);
    _stream = stream;
    _listener = listener;
  }

  @override
  void dispose() {
    final listener = _listener;
    if (listener != null) _stream?.removeListener(listener);
    super.dispose();
  }

  double get _aspect => widget.natural ? _naturalAspect ?? widget.aspectRatio : widget.aspectRatio;

  @override
  Widget build(BuildContext context) {
    final palette = ProjectColors.of(context);
    final picture = MediaPicture(asset: widget.asset, label: widget.label, color: palette.soft);
    final figure = widget.figure;
    return VisibleOnce(
      builder: (context, visible) {
        if (visible && !_seen) {
          _seen = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _measure();
          });
        }
        return LayoutBuilder(
          builder: (context, constraints) {
            final aspect = _aspect;
            // A tall picture gets a frame narrower than the column.
            final width = math.min(constraints.maxWidth, widget.maxHeight * aspect);
            return Align(
              alignment: Alignment.topCenter,
              child: SizedBox(width: width, child: _figure(context, visible, palette, picture, figure, aspect)),
            );
          },
        );
      },
    );
  }

  Widget _figure(
    BuildContext context,
    bool visible,
    ProjectPalette palette,
    MediaPicture picture,
    int? figure,
    double aspect,
  ) {
    return Entrance.rise(
      play: visible,
      distance: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Pressable(
            onTap: () => showMediaLightbox(
              context,
              picture: picture,
              heroTag: _heroTag,
              caption: widget.caption,
              aspectRatio: aspect,
            ),
            semanticLabel: '${widget.caption}. Open picture full screen',
            focusRadius: BorderRadius.circular(22),
            builder: (context, hovered) => MouseRegion(
              cursor: SystemMouseCursors.zoomIn,
              child: AspectRatio(
                aspectRatio: aspect,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Hero(
                      tag: _heroTag,
                      flightShuttleBuilder: mediaHeroShuttle,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: AnimatedScale(
                          scale: hovered ? 1.04 : 1,
                          duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.reveal,
                          curve: AppMotion.expo,
                          child: picture.build(fit: widget.fit),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 12,
                      top: 12,
                      child: Container(
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(color: AppColors.white, shape: BoxShape.circle),
                        child: const MediaGlyphIcon(MediaGlyph.expand, color: AppColors.ink, size: 16),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (figure != null) ...[
                Text('Fig. $figure', style: AppText.mono(14, color: legibleOnWhite(palette.strong), height: 1.5)),
                const SizedBox(width: 10),
              ],
              Expanded(child: Text(widget.caption, style: AppText.body(14, height: 1.5))),
            ],
          ),
        ],
      ),
    );
  }
}
