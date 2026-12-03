import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_text.dart';
import '../../utils/open_url.dart';
import '../../widgets/entrance.dart';
import '../../widgets/pressable.dart';
import '../media_placeholder.dart';
import '../project_section.dart';
import 'media_nav_button.dart';
import 'media_picture.dart';

/// A named point in a video: the label and the second it starts at.
typedef VideoChapter = (String label, int seconds);

/// "m:ss", or "h:mm:ss" from one hour.
String formatVideoTime(int seconds) {
  final h = seconds ~/ 3600;
  final m = (seconds % 3600) ~/ 60;
  final s = seconds % 60;
  final ss = s.toString().padLeft(2, '0');
  return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$ss' : '$m:$ss';
}

/// Video with chapters (board 17): a demo video (YouTube) with chapter chips
/// that jump to the part the reader cares about. This replaces the old
/// `YoutubeSection`; `VideoSection(title:, videoLink:)` is all it needs.
///
/// The page shows a poster and a play button. The YouTube player (and its
/// controller) is only created once the reader presses play or a chapter, and
/// is closed when the section leaves the page. A link that is not YouTube
/// opens in a new tab instead.
///
/// ```dart
/// VideoSection(
///   title: 'Demo',
///   videoLink: 'https://youtu.be/dQw4w9WgXcQ',
///   chapters: [('Intro', 0), ('Sign up', 42), ('Main flow', 90)],
///   length: Duration(minutes: 3, seconds: 20),
/// )
/// ```
class VideoSection extends ProjectSection {
  const VideoSection({
    super.title,
    required this.videoLink,
    this.chapters = const [],
    this.length,
    this.poster,
    @visibleForTesting this.playerFactory,
  });

  /// A YouTube link (`https://youtu.be/...`) or video id.
  final String videoLink;

  /// Chapters in order of time. Without any, the chips and progress line are left out.
  final List<VideoChapter> chapters;

  /// Length of the video, to place the chapters on the progress line. Without
  /// it the last chapter is drawn at 82% of the line.
  final Duration? length;

  /// Poster picture; by default the video's own thumbnail from YouTube. A
  /// placeholder (no asset) shows its label and the chapter name instead.
  final MediaPicture? poster;

  /// Replaces the YouTube player, for tests.
  final VideoPlayerFactory? playerFactory;

  @override
  String get kind => 'video';

  @override
  List<SectionBlock> blocks(BuildContext context) => [
    SectionBlock(
      VideoPlayerSection(
        videoLink: videoLink,
        chapters: chapters,
        length: length,
        poster: poster,
        playerFactory: playerFactory,
      ),
      media: true,
    ),
  ];
}

/// What the section needs from a video player.
abstract class VideoPlayerHandle {
  /// The player widget, filling a 16:9 box.
  Widget buildPlayer(BuildContext context);

  /// Starts playing from [seconds].
  Future<void> start(double seconds);

  /// Moves the playing video to [seconds].
  Future<void> seekTo(double seconds);

  /// Current position in seconds, or null when not known.
  Future<double?> currentTime();

  /// Releases the player.
  Future<void> close();
}

/// Makes the player for a YouTube video id.
typedef VideoPlayerFactory = VideoPlayerHandle Function(String videoId);

class _YoutubeHandle implements VideoPlayerHandle {
  _YoutubeHandle(this.videoId)
    : controller = YoutubePlayerController(
        params: const YoutubePlayerParams(mute: false, showControls: true, showFullscreenButton: true),
      );

  final String videoId;
  final YoutubePlayerController controller;

  @override
  Widget buildPlayer(BuildContext context) => YoutubePlayer(controller: controller, aspectRatio: 16 / 9);

  @override
  Future<void> start(double seconds) => controller.loadVideoById(videoId: videoId, startSeconds: seconds);

  @override
  Future<void> seekTo(double seconds) async {
    await controller.seekTo(seconds: seconds, allowSeekAhead: true);
    await controller.playVideo();
  }

  @override
  Future<double?> currentTime() async => await controller.currentTime;

  @override
  Future<void> close() => controller.close();
}

/// The poster, play button, progress line and chapter chips of a [VideoSection].
class VideoPlayerSection extends StatefulWidget {
  const VideoPlayerSection({
    super.key,
    required this.videoLink,
    this.chapters = const [],
    this.length,
    this.poster,
    this.playerFactory,
  });

  final String videoLink;
  final List<VideoChapter> chapters;
  final Duration? length;
  final MediaPicture? poster;
  final VideoPlayerFactory? playerFactory;

  @override
  State<VideoPlayerSection> createState() => _VideoPlayerSectionState();
}

class _VideoPlayerSectionState extends State<VideoPlayerSection> {
  static const Duration _poll = Duration(seconds: 1);

  VideoPlayerHandle? _player;
  Timer? _timer;
  int _chapter = 0;

  late final String? _videoId = YoutubePlayerController.convertUrlToId(widget.videoLink);

  List<VideoChapter> get _chapters => widget.chapters;

  @override
  void dispose() {
    _timer?.cancel();
    final player = _player;
    if (player != null) unawaited(player.close().catchError((Object _) {}));
    super.dispose();
  }

  void _begin(double seconds) {
    final id = _videoId;
    if (id == null) {
      // Not a YouTube link: there is no player for it here, so open it.
      unawaited(openUrl(widget.videoLink));
      return;
    }
    final player = (widget.playerFactory ?? _YoutubeHandle.new)(id);
    unawaited(player.start(seconds).catchError((Object _) {}));
    setState(() => _player = player);
    _timer = Timer.periodic(_poll, (_) => _follow());
  }

  /// Keeps the highlighted chapter in step with the playing video.
  Future<void> _follow() async {
    final player = _player;
    if (player == null || _chapters.isEmpty) return;
    double? time;
    try {
      time = await player.currentTime();
    } catch (_) {
      return;
    }
    if (time == null || !mounted) return;
    var index = 0;
    for (var i = 0; i < _chapters.length; i++) {
      if (time >= _chapters[i].$2) index = i;
    }
    if (index != _chapter) setState(() => _chapter = index);
  }

  void _pickChapter(int index) {
    setState(() => _chapter = index);
    final seconds = _chapters[index].$2.toDouble();
    final player = _player;
    if (player == null) {
      _begin(seconds);
    } else {
      unawaited(player.seekTo(seconds).catchError((Object _) {}));
    }
  }

  /// Where chapter [index] sits on the progress line, 0 to 1.
  double _fraction(int index) {
    if (_chapters.isEmpty) return 0;
    final seconds = _chapters[index].$2;
    if (seconds == 0) return .04;
    final total = widget.length?.inSeconds ?? (_chapters.last.$2 / .82);
    return total <= 0 ? .04 : (seconds / total).clamp(.04, 1.0);
  }

  Widget _poster(BuildContext context) {
    final poster = widget.poster;
    final chapterName = _chapters.isEmpty ? null : _chapters[_chapter].$1;
    final id = _videoId;
    if (poster != null && poster.asset != null) return poster.build(alignment: Alignment.center);
    final label = [poster?.label ?? 'Poster frame', ?chapterName].join(' | ');
    final placeholder = MediaPlaceholder(label: label, color: AppColors.ink, textColor: const Color(0xFFC9CED4));
    if (poster != null || id == null) return placeholder;
    // YouTube's thumbnail. No placeholder label behind it: the dark frame shows
    // while it loads, or if it fails.
    return Image.network(
      YoutubePlayerController.getThumbnail(videoId: id),
      fit: BoxFit.cover,
      // i.ytimg.com sends no CORS headers, so Flutter's own image fetch is
      // refused on the web; an <img> element needs none.
      webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
      errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
      frameBuilder: (context, child, frame, sync) =>
          AnimatedOpacity(opacity: frame == null && !sync ? 0 : 1, duration: AppMotion.hover, child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = ProjectColors.of(context);
    final player = _player;
    return VisibleOnce(
      builder: (context, visible) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: ColoredBox(
                color: AppColors.ink,
                child: player != null
                    ? player.buildPlayer(context)
                    : Stack(
                        fit: StackFit.expand,
                        children: [
                          _poster(context),
                          Center(
                            child: Entrance(
                              play: visible,
                              curve: AppMotion.spring,
                              builder: (context, t, child) => Opacity(
                                opacity: t.clamp(0.0, 1.0),
                                child: Transform.scale(scale: .6 + .4 * t, child: child),
                              ),
                              child: MediaRoundButton(
                                label: 'Play video',
                                glyph: MediaGlyph.play,
                                background: palette.soft,
                                foreground: AppColors.ink,
                                size: 72,
                                glyphSize: 26,
                                onTap: () => _begin(_chapters.isEmpty ? 0 : _chapters[_chapter].$2.toDouble()),
                              ),
                            ),
                          ),
                          if (_chapters.isNotEmpty)
                            Positioned(
                              left: 16,
                              right: 16,
                              bottom: 14,
                              height: 6,
                              child: ExcludeSemantics(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: const Color(0x40FFFFFF),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(999),
                                    child: TweenAnimationBuilder<double>(
                                      tween: Tween<double>(end: _fraction(_chapter)),
                                      duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.hover,
                                      builder: (context, fraction, _) => Align(
                                        alignment: Alignment.centerLeft,
                                        child: FractionallySizedBox(
                                          widthFactor: fraction,
                                          child: ColoredBox(color: palette.soft, child: const SizedBox(height: 6)),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
              ),
            ),
          ),
          if (_chapters.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (var i = 0; i < _chapters.length; i++)
                  _ChapterChip(
                    label: _chapters[i].$1,
                    time: formatVideoTime(_chapters[i].$2),
                    selected: i == _chapter,
                    onTap: () => _pickChapter(i),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ChapterChip extends StatelessWidget {
  const _ChapterChip({required this.label, required this.time, required this.selected, required this.onTap});

  final String label;
  final String time;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? AppColors.paper : AppColors.ink;
    return Semantics(
      selected: selected,
      child: Pressable(
        onTap: onTap,
        semanticLabel: '$label, $time',
        builder: (context, hovered) => AnimatedContainer(
          duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.hover,
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: selected ? AppColors.ink : AppColors.white,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: selected ? AppColors.ink : AppColors.line),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(time, style: AppText.mono(11, color: fg.withValues(alpha: .75), height: 1)),
              const SizedBox(width: 8),
              // A very long name ends in an ellipsis instead of running out of the column (the full text is its semantic label).
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body(13, color: fg, weight: 500, height: 1),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
