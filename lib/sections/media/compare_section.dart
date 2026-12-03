import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_text.dart';
import '../../widgets/entrance.dart';
import '../project_section.dart';
import 'media_nav_button.dart';
import 'media_picture.dart';

/// Before and after (board 16): drag to compare an old and a new UI, raw and
/// cleaned data, v1 and v2. Drag the picture, drag or use the arrow keys on
/// the slider underneath.
///
/// The first time it scrolls into view the handle sweeps from the middle to
/// 30%, to 70% and back once, so the reader sees that it moves.
class CompareSection extends ProjectSection {
  const CompareSection({
    super.title,
    required this.before,
    required this.after,
    this.initial = .5,
    this.aspectRatio = 16 / 10,
  });

  /// Shown left of the handle.
  final MediaPicture before;

  /// Shown right of the handle.
  final MediaPicture after;

  /// Where the handle rests, 0 to 1 from the left.
  final double initial;
  final double aspectRatio;

  @override
  String get kind => 'compare';

  @override
  List<SectionBlock> blocks(BuildContext context) => [
    SectionBlock(CompareSlider(before: before, after: after, initial: initial, aspectRatio: aspectRatio), media: true),
  ];
}

class _NudgeIntent extends Intent {
  const _NudgeIntent(this.delta);

  final double delta;
}

/// The comparison frame and slider of a [CompareSection].
class CompareSlider extends StatefulWidget {
  const CompareSlider({
    super.key,
    required this.before,
    required this.after,
    this.initial = .5,
    this.aspectRatio = 16 / 10,
  });

  final MediaPicture before;
  final MediaPicture after;
  final double initial;
  final double aspectRatio;

  @override
  State<CompareSlider> createState() => _CompareSliderState();
}

class _CompareSliderState extends State<CompareSlider> with SingleTickerProviderStateMixin {
  static const double _step = .05;

  late final AnimationController _sweep = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );
  late final Animation<double> _sweepValue;
  late double _value = widget.initial.clamp(0.0, 1.0);
  bool _swept = false;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    final rest = _value;
    _sweepValue = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: rest, end: .3).chain(CurveTween(curve: AppMotion.inOut)),
        weight: 25,
      ),
      TweenSequenceItem(tween: Tween(begin: .3, end: .7).chain(CurveTween(curve: AppMotion.inOut)), weight: 50),
      TweenSequenceItem(
        tween: Tween(begin: .7, end: rest).chain(CurveTween(curve: AppMotion.inOut)),
        weight: 25,
      ),
    ]).animate(_sweep);
    _sweep.addListener(() => setState(() => _value = _sweepValue.value));
  }

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  void _startSweep() {
    if (_swept) return;
    _swept = true;
    if (AppMotion.reduced(context)) return;
    _sweep.forward();
  }

  /// The reader took over: stop any sweep and move to [value].
  void _set(double value) {
    _swept = true;
    if (_sweep.isAnimating) _sweep.stop();
    final next = value.clamp(0.0, 1.0);
    if (next != _value) setState(() => _value = next);
  }

  @override
  Widget build(BuildContext context) {
    final palette = ProjectColors.of(context);
    return VisibleOnce(
      builder: (context, visible) {
        if (visible && !_swept) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _startSweep();
          });
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: widget.aspectRatio,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    return MouseRegion(
                      cursor: SystemMouseCursors.resizeColumn,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTapDown: (details) => _set(details.localPosition.dx / width),
                        onHorizontalDragStart: (details) => _set(details.localPosition.dx / width),
                        onHorizontalDragUpdate: (details) => _set(details.localPosition.dx / width),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            _Layer(picture: widget.after, fallback: palette.soft, alignment: Alignment.centerRight),
                            ClipRect(
                              clipper: _LeftFractionClipper(_value),
                              child: _Layer(
                                picture: widget.before,
                                fallback: const Color(0xFFE0E0E0),
                                alignment: Alignment.centerLeft,
                              ),
                            ),
                            Positioned(
                              left: _value * width - 1.5,
                              top: 0,
                              bottom: 0,
                              width: 3,
                              child: const ColoredBox(color: AppColors.ink),
                            ),
                            Positioned(
                              left: _value * width - 20,
                              top: 0,
                              bottom: 0,
                              child: const Center(child: _Knob()),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 10),
            _SliderRow(
              value: _value,
              accent: palette.strong,
              focused: _focused,
              onChanged: _set,
              onNudge: (delta) => _set(_value + delta),
              onFocus: (focused) {
                if (_focused != focused) setState(() => _focused = focused);
              },
            ),
          ],
        );
      },
    );
  }
}

class _Knob extends StatelessWidget {
  const _Knob();

  @override
  Widget build(BuildContext context) => Container(
    width: 40,
    height: 40,
    alignment: Alignment.center,
    decoration: const BoxDecoration(color: AppColors.ink, shape: BoxShape.circle),
    child: const MediaGlyphIcon(MediaGlyph.arrowBoth, color: AppColors.paper, size: 16),
  );
}

/// One side of the comparison. A placeholder carries its label on its own
/// side (After right, Before left); a real picture gets a small label chip.
class _Layer extends StatelessWidget {
  const _Layer({required this.picture, required this.fallback, required this.alignment});

  final MediaPicture picture;
  final Color fallback;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final asset = picture.asset;
    if (asset == null) {
      final color = picture.color == AppColors.chip ? fallback : picture.color;
      return ColoredBox(
        color: color,
        child: Align(
          alignment: alignment,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(picture.label, style: AppText.mono(12, color: AppColors.ink2)),
          ),
        ),
      );
    }
    return Semantics(
      label: picture.label,
      image: true,
      excludeSemantics: true,
      child: Stack(
        fit: StackFit.expand,
        children: [
          picture.build(alignment: Alignment.center),
          Positioned(
            top: 12,
            left: alignment == Alignment.centerLeft ? 12 : null,
            right: alignment == Alignment.centerRight ? 12 : null,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(999)),
              child: Text(picture.label, style: AppText.mono(11, color: AppColors.ink)),
            ),
          ),
        ],
      ),
    );
  }
}

class _LeftFractionClipper extends CustomClipper<Rect> {
  const _LeftFractionClipper(this.fraction);

  final double fraction;

  @override
  Rect getClip(Size size) => Rect.fromLTWH(0, 0, size.width * fraction, size.height);

  @override
  bool shouldReclip(_LeftFractionClipper old) => old.fraction != fraction;
}

/// "Drag" and a thin range slider (the board's `input[type=range]`), also
/// operable with the arrow, Home and End keys.
class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.value,
    required this.accent,
    required this.focused,
    required this.onChanged,
    required this.onNudge,
    required this.onFocus,
  });

  final double value;
  final Color accent;
  final bool focused;
  final ValueChanged<double> onChanged;

  /// Moves the handle by a fraction of the width; uses the current position, so quick key repeats add up.
  final ValueChanged<double> onNudge;
  final ValueChanged<bool> onFocus;

  static const double _thumb = 20;

  @override
  Widget build(BuildContext context) {
    final percent = (value * 100).round();
    return Row(
      children: [
        ExcludeSemantics(
          child: Text('Drag', style: AppText.mono(13, color: AppColors.ink2)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FocusableActionDetector(
            onShowFocusHighlight: onFocus,
            shortcuts: const {
              SingleActivator(LogicalKeyboardKey.arrowLeft): _NudgeIntent(-_CompareSliderState._step),
              SingleActivator(LogicalKeyboardKey.arrowRight): _NudgeIntent(_CompareSliderState._step),
              SingleActivator(LogicalKeyboardKey.arrowDown): _NudgeIntent(-_CompareSliderState._step),
              SingleActivator(LogicalKeyboardKey.arrowUp): _NudgeIntent(_CompareSliderState._step),
              SingleActivator(LogicalKeyboardKey.home): _NudgeIntent(-1),
              SingleActivator(LogicalKeyboardKey.end): _NudgeIntent(1),
            },
            actions: {
              _NudgeIntent: CallbackAction<_NudgeIntent>(
                onInvoke: (intent) {
                  onNudge(intent.delta);
                  return null;
                },
              ),
            },
            child: Semantics(
              slider: true,
              label: 'Compare before and after',
              value: '$percent%',
              increasedValue: '${(percent + 5).clamp(0, 100)}%',
              decreasedValue: '${(percent - 5).clamp(0, 100)}%',
              onIncrease: () => onNudge(_CompareSliderState._step),
              onDecrease: () => onNudge(-_CompareSliderState._step),
              child: MediaFocusRing(
                show: focused,
                radius: BorderRadius.circular(14),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final travel = constraints.maxWidth - _thumb;
                    double toValue(double dx) => (dx - _thumb / 2) / travel;
                    return MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTapDown: (details) => onChanged(toValue(details.localPosition.dx)),
                        onHorizontalDragUpdate: (details) => onChanged(toValue(details.localPosition.dx)),
                        child: SizedBox(
                          height: 44,
                          child: Stack(
                            alignment: Alignment.centerLeft,
                            children: [
                              Positioned(
                                left: _thumb / 2,
                                right: _thumb / 2,
                                child: Container(
                                  height: 4,
                                  decoration: BoxDecoration(
                                    color: AppColors.dashed,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                ),
                              ),
                              Positioned(
                                left: _thumb / 2,
                                width: travel * value,
                                child: Container(
                                  height: 4,
                                  decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(999)),
                                ),
                              ),
                              Positioned(
                                left: travel * value,
                                child: Container(
                                  width: _thumb,
                                  height: _thumb,
                                  decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
