import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:just_audio/just_audio.dart';
import 'package:logger/logger.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_text.dart';
import '../project_section.dart';
import 'media_round_button.dart';

/// An audio player as the audio section sees it. The default is backed by
/// `just_audio`; tests pass their own through [AudioSection.playerFactory].
abstract interface class SectionAudioPlayer {
  /// True while sound is playing (false when paused or finished).
  Stream<bool> get playing;

  Stream<Duration> get position;

  /// The clip's length, once known.
  Stream<Duration?> get duration;

  /// Loads the clip. Fails if it cannot be found or decoded.
  Future<void> load();

  Future<void> play();

  Future<void> pause();

  Future<void> seek(Duration position);

  Future<void> dispose();
}

/// Creates the [SectionAudioPlayer] for an asset or a network [url].
typedef AudioPlayerFactory = SectionAudioPlayer Function({String? asset, String? url});

/// [SectionAudioPlayer] on `just_audio`. At the end of the clip it rewinds and
/// stops, so the next press plays it again.
class JustAudioSectionPlayer implements SectionAudioPlayer {
  JustAudioSectionPlayer({this.asset, this.url}) {
    _ended = _player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        unawaited(_player.pause());
        unawaited(_player.seek(Duration.zero));
      }
    });
  }

  final String? asset;
  final String? url;
  final AudioPlayer _player = AudioPlayer();
  late final StreamSubscription<PlayerState> _ended;

  @override
  Stream<bool> get playing =>
      _player.playerStateStream.map((s) => s.playing && s.processingState != ProcessingState.completed);

  @override
  Stream<Duration> get position => _player.positionStream;

  @override
  Stream<Duration?> get duration => _player.durationStream;

  @override
  Future<void> load() async {
    if (asset != null) {
      await _player.setAsset(asset!);
    } else {
      await _player.setUrl(url!);
    }
  }

  // `AudioPlayer.play` completes when playback stops; callers must not wait.
  @override
  Future<void> play() async => unawaited(_player.play());

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> dispose() async {
    await _ended.cancel();
    await _player.dispose();
  }
}

/// A track or recording with a play button and a waveform (board 21), for
/// Trance or a recorded pitch.
///
/// The bars breathe only while it plays and freeze when it is paused; the part
/// already played is solid. Nothing is downloaded until the first press of
/// play. Without an [asset] or [url] it is a design preview: play just starts
/// the waveform.
class AudioSection extends ProjectSection {
  const AudioSection({super.title, required this.name, this.asset, this.url, this.playerFactory});

  /// Track or recording name.
  final String name;

  /// Flutter asset path of the clip.
  final String? asset;

  /// Network address of the clip, used when there is no [asset].
  final String? url;

  /// Replaces the `just_audio` backend (tests).
  final AudioPlayerFactory? playerFactory;

  @override
  String get kind => 'audio';

  @override
  List<SectionBlock> blocks(BuildContext context) => [
    SectionBlock(
      _AudioPlayer(
        name: name,
        factory: (asset != null || url != null) ? (playerFactory ?? JustAudioSectionPlayer.new) : null,
        asset: asset,
        url: url,
      ),
    ),
  ];
}

class _AudioPlayer extends StatefulWidget {
  const _AudioPlayer({required this.name, required this.factory, required this.asset, required this.url});

  final String name;

  /// Null when there is no clip (design preview).
  final AudioPlayerFactory? factory;
  final String? asset;
  final String? url;

  @override
  State<_AudioPlayer> createState() => _AudioPlayerState();
}

class _AudioPlayerState extends State<_AudioPlayer> with SingleTickerProviderStateMixin {
  /// The bar heights of the board, repeated to fill the track.
  static const List<double> _heights = [
    12, 20, 30, 22, 34, 26, 16, 28, 36, 24, 18, 30, 22, 14, 26, 34, 20, 28, 16, 24, //
    32, 18, 26, 22, 12, 28, 34, 20, 16, 30, 24, 18, 28, 14, 22, 30, 20, 26, 16, 12,
  ];

  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );
  final List<StreamSubscription<Object?>> _subscriptions = [];
  SectionAudioPlayer? _player;
  bool _playing = false;
  bool _failed = false;
  bool _loading = false;
  bool _everPlayed = false;
  Duration _position = Duration.zero;
  Duration? _length;

  bool get _preview => widget.factory == null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncBreathing();
  }

  /// The waveform breathes while playing, unless the visitor asked for less
  /// motion. Pausing leaves the bars where they are.
  void _syncBreathing() {
    if (_playing && !AppMotion.reduced(context)) {
      if (!_breath.isAnimating) _breath.repeat();
    } else {
      _breath.stop();
    }
  }

  Future<SectionAudioPlayer?> _ensurePlayer() async {
    final existing = _player;
    if (existing != null) return existing;
    if (_loading) return null;
    _loading = true;
    final player = widget.factory!(asset: widget.asset, url: widget.url);
    try {
      await player.load();
    } catch (error) {
      Logger().w('Audio could not load: $error');
      unawaited(player.dispose());
      if (mounted) setState(() => _failed = true);
      return null;
    } finally {
      _loading = false;
    }
    if (!mounted) {
      unawaited(player.dispose());
      return null;
    }
    _player = player;
    _subscriptions
      ..add(
        player.playing.listen((playing) {
          if (!mounted) return;
          setState(() {
            _playing = playing;
            _everPlayed = _everPlayed || playing;
          });
          _syncBreathing();
        }),
      )
      ..add(player.position.listen((p) => mounted ? setState(() => _position = p) : null))
      ..add(player.duration.listen((d) => mounted ? setState(() => _length = d) : null));
    return player;
  }

  Future<void> _toggle() async {
    if (_preview) {
      setState(() {
        _playing = !_playing;
        _everPlayed = true;
      });
      _syncBreathing();
      return;
    }
    final player = await _ensurePlayer();
    if (player == null) return;
    if (_playing) {
      await player.pause();
    } else {
      await player.play();
    }
  }

  void _seekTo(double fraction) {
    final length = _length;
    final player = _player;
    if (player == null || length == null) return;
    unawaited(player.seek(length * fraction.clamp(0.0, 1.0)));
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    _breath.dispose();
    unawaited(_player?.dispose());
    super.dispose();
  }

  static String _clock(Duration d) => '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  String get _time {
    if (_failed) return 'unavailable';
    if (_preview) return '[0:00]';
    final length = _length;
    return length == null ? _clock(_position) : '${_clock(_position)} / ${_clock(length)}';
  }

  /// Fraction of the clip played, or the board's resting 14 of 40 bars for a
  /// preview.
  double get _played {
    if (_preview) return 14 / 40;
    final length = _length;
    if (length == null || length == Duration.zero) return 0;
    return (_position.inMilliseconds / length.inMilliseconds).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final palette = ProjectColors.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          MediaRoundButton(
            label: _playing ? 'Pause audio' : 'Play audio',
            icon: _playing ? MediaIcon.pauseSolid : MediaIcon.playSolid,
            background: palette.strong,
            foreground: palette.onStrong,
            size: 56,
            iconSize: 22,
            onTap: _toggle,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.name, style: AppText.body(15, weight: 600, color: AppColors.ink, height: 1.3)),
                const SizedBox(height: 8),
                LayoutBuilder(
                  builder: (context, constraints) => GestureDetector(
                    onTapDown: (details) => _seekTo(details.localPosition.dx / constraints.maxWidth),
                    child: SizedBox(
                      height: 36,
                      width: double.infinity,
                      child: ExcludeSemantics(
                        child: CustomPaint(
                          painter: _WavePainter(
                            breath: _breath,
                            heights: _heights,
                            played: _played,
                            color: palette.strong,
                            breathing: _everPlayed && !AppMotion.reduced(context),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Text(_time, style: AppText.mono(12, color: AppColors.muted)),
        ],
      ),
    );
  }
}

/// Bars 4px wide with 3px between, as many as fit. Each one breathes between
/// 35% and 100% of its height, a little out of step with its neighbours
/// (`wave` in the board); bars past the played point are dimmed to 35%.
class _WavePainter extends CustomPainter {
  _WavePainter({
    required this.breath,
    required this.heights,
    required this.played,
    required this.color,
    required this.breathing,
  }) : super(repaint: breath);

  final AnimationController breath;
  final List<double> heights;
  final double played;
  final Color color;

  /// Whether the bars have started breathing: before the first play they are
  /// drawn at full height.
  final bool breathing;

  static const double _bar = 4;
  static const double _gap = 3;

  @override
  void paint(Canvas canvas, Size size) {
    final count = math.max(1, ((size.width + _gap) / (_bar + _gap)).floor());
    final elapsed = breath.value * 1800;
    for (var i = 0; i < count; i++) {
      var scale = 1.0;
      if (breathing) {
        final local = elapsed - (i % 7) * 90;
        if (local >= 0) {
          final phase = (local % 1800) / 900;
          scale = .35 + .65 * Curves.easeInOut.transform(phase <= 1 ? phase : 2 - phase);
        }
      }
      final h = heights[i % heights.length] * scale;
      final solid = i < (played * count).round();
      final paint = Paint()..color = color.withValues(alpha: solid ? 1 : .35);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(i * (_bar + _gap) + _bar / 2, size.height / 2), width: _bar, height: h),
          const Radius.circular(4),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_WavePainter old) =>
      old.played != played || old.color != color || old.breathing != breathing || old.heights != heights;
}
