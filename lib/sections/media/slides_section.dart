import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_text.dart';
import '../../widgets/pressable.dart';
import '../project_section.dart';
import 'media_nav_button.dart';
import 'media_picture.dart';
import 'media_scroll.dart';

/// Slide deck (board 12): a pitch or presentation, one slide at a time with a
/// filmstrip underneath. The source can be a PDF export, but readers see
/// slides, so each slide is a picture.
///
/// Arrows, thumbnails, swipe and the left/right keys all move the deck, and
/// it wraps around at both ends.
class SlidesSection extends ProjectSection {
  const SlidesSection({super.title, required this.slides});

  final List<MediaPicture> slides;

  @override
  String get kind => 'slides';

  @override
  List<SectionBlock> blocks(BuildContext context) => [SectionBlock(SlidesDeck(slides: slides), media: true)];
}

class _StepIntent extends Intent {
  const _StepIntent(this.delta);

  final int delta;
}

/// The deck, filmstrip and buttons of a [SlidesSection].
class SlidesDeck extends StatefulWidget {
  const SlidesDeck({super.key, required this.slides});

  final List<MediaPicture> slides;

  @override
  State<SlidesDeck> createState() => _SlidesDeckState();
}

class _SlidesDeckState extends State<SlidesDeck> {
  static const Duration _glide = Duration(milliseconds: 520);

  final PageController _pages = PageController();
  int _index = 0;
  int _animations = 0;
  bool _focused = false;

  int get _count => widget.slides.length;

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
    // While a button or thumbnail is gliding the deck, the pages it passes are not "selected".
    if (_animations == 0 && page != _index) setState(() => _index = page);
  }

  @override
  Widget build(BuildContext context) {
    final slides = widget.slides;
    if (slides.isEmpty) return const SizedBox.shrink();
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
        label: 'Slide deck, slide ${_index + 1} of $_count',
        hint: 'Use the left and right arrow keys to change slide',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MediaFocusRing(
              show: _focused,
              radius: BorderRadius.circular(18),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ScrollConfiguration(
                          behavior: ScrollConfiguration.of(context).copyWith(dragDevices: kMediaDragDevices),
                          child: PageView.builder(
                            controller: _pages,
                            itemCount: _count,
                            onPageChanged: _onPageChanged,
                            itemBuilder: (context, i) => Semantics(
                              label: 'Slide ${i + 1}: ${slides[i].label}',
                              image: true,
                              excludeSemantics: true,
                              child: slides[i].build(fit: BoxFit.contain, alignment: Alignment.center),
                            ),
                          ),
                        ),
                        Positioned(
                          left: 12,
                          bottom: 10,
                          child: ExcludeSemantics(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(8)),
                              child: Text('${_index + 1} / $_count', style: AppText.mono(12, color: AppColors.ink)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                MediaRoundButton(label: 'Previous slide', glyph: MediaGlyph.chevronLeft, onTap: () => _go(_index - 1)),
                const SizedBox(width: 8),
                Expanded(
                  child: _Filmstrip(slides: slides, current: _index, onPick: _go),
                ),
                const SizedBox(width: 8),
                MediaRoundButton(
                  label: 'Next slide',
                  glyph: MediaGlyph.chevronRight,
                  background: AppColors.ink,
                  foreground: AppColors.paper,
                  onTap: () => _go(_index + 1),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// One thumbnail per slide, equal widths; scrolls sideways when there are too
/// many to give each one at least [_minThumb] pixels.
class _Filmstrip extends StatefulWidget {
  const _Filmstrip({required this.slides, required this.current, required this.onPick});

  final List<MediaPicture> slides;
  final int current;
  final ValueChanged<int> onPick;

  @override
  State<_Filmstrip> createState() => _FilmstripState();
}

class _FilmstripState extends State<_Filmstrip> {
  static const double _minThumb = 28;
  static const double _gap = 6;

  late List<GlobalKey> _keys = List.generate(widget.slides.length, (_) => GlobalKey());

  /// Whether the thumbnails are in their own sideways list (and so may need scrolling to the selected one).
  bool _scrolls = false;

  @override
  void didUpdateWidget(_Filmstrip old) {
    super.didUpdateWidget(old);
    if (_keys.length != widget.slides.length) _keys = List.generate(widget.slides.length, (_) => GlobalKey());
    if (old.current != widget.current) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final context = _keys[widget.current].currentContext;
        if (_scrolls && context != null && context.mounted) {
          Scrollable.ensureVisible(context, duration: AppMotion.hover, alignment: .5);
        }
      });
    }
  }

  Widget _thumb(int i) {
    final slide = widget.slides[i];
    final on = widget.current == i;
    return MediaThumb(
      key: _keys[i],
      label: 'Go to slide ${i + 1}',
      selected: on,
      onTap: () => widget.onPick(i),
      child: slide.build(cacheWidth: 240, alignment: Alignment.center),
    );
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.slides.length;
    return LayoutBuilder(
      builder: (context, constraints) {
        final each = (constraints.maxWidth - _gap * (count - 1)) / count;
        _scrolls = each < _minThumb;
        if (!_scrolls) {
          return Row(
            children: [
              for (var i = 0; i < count; i++) ...[if (i > 0) const SizedBox(width: _gap), Expanded(child: _thumb(i))],
            ],
          );
        }
        return SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: count,
            separatorBuilder: (_, _) => const SizedBox(width: _gap),
            itemBuilder: (context, i) => SizedBox(width: _minThumb, child: _thumb(i)),
          ),
        );
      },
    );
  }
}

/// A 44px filmstrip thumbnail with a 2px ring that is ink while selected.
class MediaThumb extends StatelessWidget {
  const MediaThumb({super.key, required this.label, required this.selected, required this.onTap, required this.child});

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      child: Pressable(
        semanticLabel: label,
        onTap: onTap,
        focusRadius: BorderRadius.circular(10),
        builder: (context, hovered) => AnimatedContainer(
          height: 44,
          duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.hover,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: selected ? AppColors.ink : const Color(0x0016161D), width: 2),
          ),
          child: ClipRRect(borderRadius: BorderRadius.circular(6), child: child),
        ),
      ),
    );
  }
}
