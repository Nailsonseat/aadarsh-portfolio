import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:logger/logger.dart';
import 'package:video_player/video_player.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import '../media_placeholder.dart';
import '../project_section.dart';
import 'media_round_button.dart';

/// A silent, looping video as the loop section sees it. The default is backed
/// by `video_player`; tests and previews pass their own through
/// [LoopSection.videoFactory].
abstract interface class LoopVideo {
  /// Loads the clip, mutes it and sets it to loop.
  Future<void> initialize();

  Future<void> play();

  Future<void> pause();

  Future<void> dispose();

  /// Pixel size of the clip, valid after [initialize].
  Size get size;

  /// The picture itself.
  Widget buildView(BuildContext context);
}

/// Creates the [LoopVideo] for an asset or a network [url].
typedef LoopVideoFactory = LoopVideo Function({String? asset, String? url});

/// [LoopVideo] on `video_player`: muted, looping, mixes with other audio.
class VideoPlayerLoopVideo implements LoopVideo {
  VideoPlayerLoopVideo({String? asset, String? url})
    : _controller = asset != null
          ? VideoPlayerController.asset(asset, videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true))
          : VideoPlayerController.networkUrl(
              Uri.parse(url!),
              videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
            );

  final VideoPlayerController _controller;

  @override
  Future<void> initialize() async {
    await _controller.initialize();
    await _controller.setLooping(true);
    await _controller.setVolume(0);
  }

  @override
  Future<void> play() => _controller.play();

  @override
  Future<void> pause() => _controller.pause();

  @override
  Future<void> dispose() => _controller.dispose();

  @override
  Size get size => _controller.value.size;

  @override
  Widget buildView(BuildContext context) => VideoPlayer(_controller);
}

/// A short silent clip of one interaction, like a GIF (board 20).
///
/// It plays only while it is on screen and always has a pause button; with
/// reduced motion it starts paused. Without an [asset] or [url] it draws the
/// board's stand-in: a dot travelling between two cards.
class LoopSection extends ProjectSection {
  const LoopSection({super.title, this.asset, this.url, this.poster, this.label = 'Looping demo', this.videoFactory});

  /// Flutter asset path of the clip.
  final String? asset;

  /// Network address of the clip, used when there is no [asset].
  final String? url;

  /// Picture shown until the clip has loaded.
  final String? poster;

  /// Accessible description of what the clip shows.
  final String label;

  /// Replaces the `video_player` backend (tests).
  final LoopVideoFactory? videoFactory;

  bool get _hasSource => asset != null || url != null;

  @override
  String get kind => 'loop';

  @override
  List<SectionBlock> blocks(BuildContext context) => [
    SectionBlock(
      _LoopPlayer(
        factory: _hasSource ? (videoFactory ?? VideoPlayerLoopVideo.new) : null,
        asset: asset,
        url: url,
        poster: poster,
        label: label,
      ),
      media: true,
    ),
  ];
}

class _LoopPlayer extends StatefulWidget {
  const _LoopPlayer({
    required this.factory,
    required this.asset,
    required this.url,
    required this.poster,
    required this.label,
  });

  /// Null when there is no clip: the stand-in animation is drawn instead.
  final LoopVideoFactory? factory;
  final String? asset;
  final String? url;
  final String? poster;
  final String label;

  @override
  State<_LoopPlayer> createState() => _LoopPlayerState();
}

class _LoopPlayerState extends State<_LoopPlayer> with SingleTickerProviderStateMixin {
  /// The stand-in dot's trip, 3 seconds: rest, glide, rest, glide back, rest.
  static final Animatable<Offset> _trip = TweenSequence<Offset>([
    TweenSequenceItem(tween: ConstantTween(const Offset(.12, .60)), weight: 15),
    TweenSequenceItem(
      tween: Tween(
        begin: const Offset(.12, .60),
        end: const Offset(.62, .30),
      ).chain(CurveTween(curve: AppMotion.inOut)),
      weight: 25,
    ),
    TweenSequenceItem(tween: ConstantTween(const Offset(.62, .30)), weight: 15),
    TweenSequenceItem(
      tween: Tween(
        begin: const Offset(.62, .30),
        end: const Offset(.12, .60),
      ).chain(CurveTween(curve: AppMotion.inOut)),
      weight: 25,
    ),
    TweenSequenceItem(tween: ConstantTween(const Offset(.12, .60)), weight: 20),
  ]);

  late final AnimationController _dotController = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  );
  final Key _detectorKey = UniqueKey();
  LoopVideo? _video;
  bool _videoReady = false;
  bool _failed = false;
  bool _initializing = false;
  bool _onScreen = false;
  bool _wantsPlay = true;
  bool? _wasReduced;

  bool get _hasClip => widget.factory != null && !_failed;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = AppMotion.reduced(context);
    // Reduced motion starts paused; the button still plays on request.
    if (_wasReduced == null) {
      _wantsPlay = !reduced;
    } else if (reduced && !_wasReduced!) {
      _wantsPlay = false;
    }
    _wasReduced = reduced;
    _applyPlayback();
  }

  /// Plays while the user wants it and the section is on screen.
  void _applyPlayback() {
    if (_hasClip) {
      unawaited(_syncVideo());
      return;
    }
    if (_wantsPlay && _onScreen) {
      if (!_dotController.isAnimating) _dotController.repeat();
    } else {
      _dotController.stop();
    }
  }

  /// Loads the clip the first time the section is on screen (so its first
  /// frame shows even while paused), then plays or pauses it.
  Future<void> _syncVideo() async {
    if (!_onScreen) {
      await _video?.pause();
      return;
    }
    if (_video == null) {
      if (_initializing) return;
      _initializing = true;
      final video = widget.factory!(asset: widget.asset, url: widget.url);
      _video = video;
      try {
        await video.initialize();
        if (!mounted) return;
        setState(() => _videoReady = true);
      } catch (error) {
        Logger().w('Loop clip could not load: $error');
        _video = null;
        unawaited(video.dispose());
        if (mounted) {
          setState(() => _failed = true);
          _applyPlayback();
        }
        return;
      } finally {
        _initializing = false;
      }
    }
    if (!_videoReady || !mounted) return;
    if (_wantsPlay && _onScreen) {
      await _video?.play();
    } else {
      await _video?.pause();
    }
  }

  void _toggle() {
    setState(() => _wantsPlay = !_wantsPlay);
    _applyPlayback();
  }

  void _onVisibility(VisibilityInfo info) {
    if (!mounted) return;
    final onScreen = info.visibleFraction >= .25;
    if (onScreen == _onScreen) return;
    _onScreen = onScreen;
    _applyPlayback();
  }

  @override
  void dispose() {
    _dotController.dispose();
    unawaited(_video?.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = ProjectColors.of(context);
    return VisibilityDetector(
      key: _detectorKey,
      onVisibilityChanged: _onVisibility,
      child: AspectRatio(
        aspectRatio: 16 / 10,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: ColoredBox(
            color: palette.soft,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Semantics(
                  image: true,
                  label: widget.label,
                  excludeSemantics: true,
                  child: _videoReady && _video != null ? _clip(_video!) : _stage(),
                ),
                Positioned(
                  right: 12,
                  bottom: 12,
                  child: MediaRoundButton(
                    label: _wantsPlay ? 'Pause loop' : 'Play loop',
                    icon: _wantsPlay ? MediaIcon.pauseLines : MediaIcon.playOutline,
                    background: AppColors.white,
                    foreground: AppColors.ink,
                    iconSize: 16,
                    onTap: _toggle,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The clip, cropped to fill the 16:10 box.
  Widget _clip(LoopVideo video) {
    final size = video.size;
    return FittedBox(
      fit: BoxFit.cover,
      clipBehavior: Clip.hardEdge,
      child: SizedBox(
        width: size.width == 0 ? 1600 : size.width,
        height: size.height == 0 ? 1000 : size.height,
        child: video.buildView(context),
      ),
    );
  }

  /// The poster while a clip loads, or the board's dot-and-cards stand-in.
  Widget _stage() {
    final poster = widget.poster;
    if (widget.factory != null && !_failed && poster != null) {
      return SectionImage(asset: poster, label: widget.label);
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;
        const card = ColoredBox(color: AppColors.white);
        Widget rounded(double l, double t, double cw, double ch) => Positioned(
          left: w * l,
          top: h * t,
          width: w * cw,
          height: h * ch,
          child: ClipRRect(borderRadius: BorderRadius.circular(12), child: card),
        );
        return Stack(
          children: [
            rounded(.10, .22, .44, .26),
            rounded(.58, .22, .32, .56),
            AnimatedBuilder(
              animation: _dotController,
              builder: (context, child) {
                final at = _trip.transform(_dotController.value);
                return Positioned(left: w * at.dx, top: h * at.dy, child: child!);
              },
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.ink,
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: Color(0x2616161D), spreadRadius: 6)],
                ),
                child: SizedBox.square(dimension: 18),
              ),
            ),
          ],
        );
      },
    );
  }
}
