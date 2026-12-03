import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_text.dart';
import '../../widgets/entrance.dart';
import '../../widgets/pressable.dart';
import '../project_section.dart';
import 'lightbox.dart';
import 'media_colors.dart';
import 'media_nav_button.dart';
import 'media_picture.dart';

/// Image (board 14): a single screenshot or photo with a caption. It rises in,
/// zooms slowly on hover and opens full screen when tapped.
class ImageSection extends ProjectSection {
  const ImageSection({
    super.title,
    this.asset,
    required this.caption,
    this.figure,
    this.label = 'screenshot',
    this.aspectRatio = 16 / 10,
    this.fit = BoxFit.cover,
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

  @override
  String get kind => 'image';

  @override
  List<SectionBlock> blocks(BuildContext context) => [
    SectionBlock(
      ImageFigure(asset: asset, caption: caption, figure: figure, label: label, aspectRatio: aspectRatio, fit: fit),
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
  });

  final String? asset;
  final String caption;
  final int? figure;
  final String label;
  final double aspectRatio;
  final BoxFit fit;

  @override
  State<ImageFigure> createState() => _ImageFigureState();
}

class _ImageFigureState extends State<ImageFigure> {
  final Object _heroTag = Object();

  @override
  Widget build(BuildContext context) {
    final palette = ProjectColors.of(context);
    final picture = MediaPicture(asset: widget.asset, label: widget.label, color: palette.soft);
    final figure = widget.figure;
    return VisibleOnce(
      builder: (context, visible) => Entrance.rise(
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
                aspectRatio: widget.aspectRatio,
              ),
              semanticLabel: '${widget.caption}. Open picture full screen',
              focusRadius: BorderRadius.circular(22),
              builder: (context, hovered) => MouseRegion(
                cursor: SystemMouseCursors.zoomIn,
                child: AspectRatio(
                  aspectRatio: widget.aspectRatio,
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
      ),
    );
  }
}
