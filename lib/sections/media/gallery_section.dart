import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import '../../widgets/pressable.dart';
import '../project_section.dart';
import 'lightbox.dart';
import 'media_nav_button.dart';
import 'media_picture.dart';
import 'media_scroll.dart';

/// Gallery (board 15): several screens of one flow. Each image takes 82% of
/// the width so the next one peeks in; arrows, swipe, the left/right keys and
/// a tap (opens the picture full screen) all work, and it wraps at the ends.
class GallerySection extends ProjectSection {
  const GallerySection({super.title, required this.images, this.aspectRatio = 16 / 10});

  final List<MediaPicture> images;

  /// Shape of the strip (all of it, not one image).
  final double aspectRatio;

  @override
  String get kind => 'gallery';

  @override
  List<SectionBlock> blocks(BuildContext context) => [
    SectionBlock(GalleryStrip(images: images, aspectRatio: aspectRatio), media: true),
  ];
}

class _StepIntent extends Intent {
  const _StepIntent(this.delta);

  final int delta;
}

/// The strip, dots and arrows of a [GallerySection].
class GalleryStrip extends StatefulWidget {
  const GalleryStrip({super.key, required this.images, this.aspectRatio = 16 / 10});

  final List<MediaPicture> images;
  final double aspectRatio;

  @override
  State<GalleryStrip> createState() => _GalleryStripState();
}

class _GalleryStripState extends State<GalleryStrip> {
  static const double _fraction = .82;
  static const double _gap = 12;
  static const Duration _glide = Duration(milliseconds: 600);

  PageController _pages = PageController(viewportFraction: _fraction);
  late List<Object> _tags = List.generate(widget.images.length, (_) => Object());
  int _index = 0;
  int _animations = 0;
  bool _focused = false;

  int get _count => widget.images.length;

  @override
  void didUpdateWidget(GalleryStrip old) {
    super.didUpdateWidget(old);
    if (_tags.length != _count) {
      _tags = List.generate(_count, (_) => Object());
      _index = _index.clamp(0, _count == 0 ? 0 : _count - 1);
    }
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _go(int to) async {
    if (_count == 0) return;
    final target = ((to % _count) + _count) % _count;
    if (target == _index) return;
    setState(() => _index = target);
    if (!_pages.hasClients) return;
    if (AppMotion.reduced(context)) {
      _pages.jumpToPage(target);
      return;
    }
    _animations++;
    try {
      await _pages.animateToPage(target, duration: _glide, curve: AppMotion.expo);
    } finally {
      _animations--;
    }
  }

  void _onPageChanged(int page) {
    if (_animations == 0 && page != _index) setState(() => _index = page);
  }

  /// An image is 82% of the strip and the gap comes on top of that (the
  /// board's `flex: 0 0 82%` with a 12px gap), so a page is a little wider
  /// than 82% of the strip, by a fraction that depends on its width.
  void _fitPager(double width) {
    if (width <= 0) return;
    final fraction = (width * _fraction + _gap) / width;
    if ((fraction - _pages.viewportFraction).abs() < .0005) return;
    final old = _pages;
    _pages = PageController(initialPage: _index, viewportFraction: fraction);
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.images;
    if (images.isEmpty) return const SizedBox.shrink();
    return FocusableActionDetector(
      onShowFocusHighlight: (value) => setState(() => _focused = value),
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.arrowLeft): _StepIntent(-1),
        SingleActivator(LogicalKeyboardKey.arrowRight): _StepIntent(1),
      },
      actions: {
        _StepIntent: CallbackAction<_StepIntent>(
          onInvoke: (intent) {
            _go(_index + intent.delta);
            return null;
          },
        ),
      },
      child: Semantics(
        container: true,
        label: 'Gallery, image ${_index + 1} of $_count',
        hint: 'Use the left and right arrow keys to change image',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MediaFocusRing(
              show: _focused,
              radius: BorderRadius.circular(22),
              child: AspectRatio(
                aspectRatio: widget.aspectRatio,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    _fitPager(constraints.maxWidth);
                    // Shape of one image's frame, for the full-screen grow.
                    final itemAspect = constraints.maxWidth * _fraction / constraints.maxHeight;
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: ScrollConfiguration(
                        behavior: ScrollConfiguration.of(context).copyWith(dragDevices: kMediaDragDevices),
                        child: PageView.builder(
                          controller: _pages,
                          padEnds: false,
                          clipBehavior: Clip.none,
                          itemCount: _count,
                          onPageChanged: _onPageChanged,
                          itemBuilder: (context, i) => Padding(
                            padding: const EdgeInsets.only(right: _gap),
                            child: Pressable(
                              onTap: () => showMediaLightbox(
                                context,
                                picture: images[i],
                                heroTag: _tags[i],
                                caption: images[i].label,
                                aspectRatio: itemAspect,
                              ),
                              semanticLabel: 'Image ${i + 1}: ${images[i].label}. Open full screen',
                              focusRadius: BorderRadius.circular(22),
                              builder: (context, hovered) => Hero(
                                tag: _tags[i],
                                flightShuttleBuilder: mediaHeroShuttle,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(18),
                                  child: images[i].build(alignment: Alignment.center),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: ExcludeSemantics(
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (var i = 0; i < _count; i++)
                          AnimatedContainer(
                            duration: AppMotion.reduced(context) ? Duration.zero : const Duration(milliseconds: 400),
                            curve: AppMotion.spring,
                            height: 8,
                            width: i == _index ? 28 : 8,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(999),
                              color: i == _index ? AppColors.ink : AppColors.dashed,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    MediaRoundButton(
                      label: 'Previous image',
                      glyph: MediaGlyph.chevronLeft,
                      onTap: () => _go(_index - 1),
                    ),
                    MediaRoundButton(
                      label: 'Next image',
                      glyph: MediaGlyph.chevronRight,
                      background: AppColors.ink,
                      foreground: AppColors.paper,
                      onTap: () => _go(_index + 1),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
