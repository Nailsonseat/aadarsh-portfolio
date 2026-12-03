import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_text.dart';
import 'media_nav_button.dart';
import 'media_picture.dart';

/// Opens [picture] full screen over the page. The picture grows out of the
/// widget that carries a [Hero] with the same [heroTag], can be zoomed and
/// panned (pinch, wheel, drag) and closes with the button, Esc or a tap on the
/// dark backdrop.
///
/// [aspectRatio] is the shape of the picture's frame; the thumbnail and the
/// full-screen frame share it so the grow is a plain scale.
Future<void> showMediaLightbox(
  BuildContext context, {
  required MediaPicture picture,
  required Object heroTag,
  String? caption,
  double aspectRatio = 16 / 10,
}) {
  final reduced = AppMotion.reduced(context);
  return Navigator.of(context).push<void>(
    PageRouteBuilder<void>(
      opaque: false,
      barrierDismissible: true,
      barrierLabel: 'Close picture',
      barrierColor: const Color(0xEB16161D),
      transitionDuration: reduced ? Duration.zero : const Duration(milliseconds: 450),
      reverseTransitionDuration: reduced ? Duration.zero : const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) =>
          MediaLightbox(picture: picture, heroTag: heroTag, caption: caption, aspectRatio: aspectRatio),
      transitionsBuilder: (context, animation, secondaryAnimation, child) => FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: AppMotion.expo),
        child: child,
      ),
    ),
  );
}

/// Hero flight that cross-fades the thumbnail's crop into the full-screen
/// picture, so a cropped thumbnail does not jump to the uncropped picture.
Widget mediaHeroShuttle(
  BuildContext flightContext,
  Animation<double> animation,
  HeroFlightDirection direction,
  BuildContext fromHeroContext,
  BuildContext toHeroContext,
) {
  final from = (fromHeroContext.widget as Hero).child;
  final to = (toHeroContext.widget as Hero).child;
  return AnimatedBuilder(
    animation: animation,
    builder: (context, _) => Stack(
      fit: StackFit.expand,
      children: [
        Opacity(opacity: (1 - animation.value).clamp(0.0, 1.0), child: from),
        Opacity(opacity: animation.value.clamp(0.0, 1.0), child: to),
      ],
    ),
  );
}

/// The full-screen page of [showMediaLightbox].
class MediaLightbox extends StatelessWidget {
  const MediaLightbox({
    super.key,
    required this.picture,
    required this.heroTag,
    this.caption,
    this.aspectRatio = 16 / 10,
  });

  final MediaPicture picture;
  final Object heroTag;
  final String? caption;
  final double aspectRatio;

  void _close(BuildContext context) => Navigator.of(context).maybePop();

  @override
  Widget build(BuildContext context) {
    final caption = this.caption;
    return Focus(
      autofocus: true,
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent && event.logicalKey == LogicalKeyboardKey.escape) {
          _close(context);
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: Semantics(
        scopesRoute: true,
        namesRoute: true,
        explicitChildNodes: true,
        label: 'Full screen picture: ${picture.label}',
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _close(context),
                child: const SizedBox.expand(),
              ),
            ),
            Positioned.fill(
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 72, 24, 24),
                  child: Column(
                    children: [
                      Expanded(
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1600),
                            child: AspectRatio(
                              aspectRatio: aspectRatio,
                              child: Hero(
                                tag: heroTag,
                                flightShuttleBuilder: mediaHeroShuttle,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(18),
                                  child: InteractiveViewer(
                                    minScale: 1,
                                    maxScale: 5,
                                    child: picture.build(
                                      fit: BoxFit.contain,
                                      alignment: Alignment.center,
                                      cacheWidth: 2400,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (caption != null) ...[
                        const SizedBox(height: 14),
                        Text(
                          caption,
                          textAlign: TextAlign.center,
                          style: AppText.mono(13, color: AppColors.paper),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 16,
              right: 16,
              child: SafeArea(
                child: MediaRoundButton(
                  label: 'Close picture',
                  glyph: MediaGlyph.close,
                  background: AppColors.white,
                  foreground: AppColors.ink,
                  onTap: () => _close(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
