import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_text.dart';
import '../../widgets/asset_picture.dart';
import '../../widgets/entrance.dart';
import '../media_placeholder.dart';
import '../project_section.dart';

/// Which device frame a [DeviceSection] draws.
enum DeviceKind { phone, browser }

/// One phone screen: a screenshot ([asset]) or, until it exists, a white
/// placeholder showing [label].
class DeviceScreen {
  const DeviceScreen({required this.label, this.asset, this.caption});

  /// What the screen shows, for screen readers (and the placeholder text
  /// while there is no [asset]). Not drawn under the phone, see [caption].
  final String label;

  /// Flutter asset path of the screenshot (PNG, JPEG or SVG), or null for a
  /// placeholder.
  final String? asset;

  /// A caption written under the phone ("Student entry", "Old", "New") in
  /// quiet DM Mono, as wide as the phone and wrapping on narrow columns.
  /// Without one nothing is drawn, unless [DeviceSection.showLabels] is on.
  final String? caption;
}

/// Screenshots in device frames (boards 18 and 19).
///
/// [DeviceSection.phone] fans one to five or more screens in phone frames, for
/// the Flutter apps. One phone stands alone in the middle, an odd number has
/// the middle phone drawn larger, an even number fans out evenly. The phones
/// grow with the column (up to 1.6 times their drawn size) and wrap to a
/// second row instead of shrinking below 0.8 times, so four phones sit in one
/// row from about 500px up and in two rows of two on a 320px phone.
/// Screenshots are decoded before the phones rise, so they never appear empty.
/// Use portrait phone screenshots of about 9:19.5 to 9:20; others are cropped
/// to fill the screen, aligned to the top.
///
/// [DeviceSection.browser] puts one tall screenshot in a browser window and
/// scrolls it on hover, for the web projects.
///
/// ```dart
/// DeviceSection.phone(
///   screens: [
///     DeviceScreen(
///       label: 'Student entry form',
///       caption: 'Student Entry',
///       asset: 'lib/assets/images/project_images/foss_overflow/student_entry.png',
///     ),
///     DeviceScreen(
///       label: 'Student list',
///       caption: 'View Students',
///       asset: 'lib/assets/images/project_images/foss_overflow/view_students.png',
///     ),
///   ],
/// )
/// DeviceSection.browser(
///   url: 'trance.example.com',
///   screenshot: 'lib/assets/images/project_images/trance/admin_page.png',
///   screenshotCaption: 'The admin page',
/// )
/// ```
class DeviceSection extends ProjectSection {
  const DeviceSection.phone({super.title, required this.screens, this.showLabels = false})
    : device = DeviceKind.phone,
      url = '',
      screenshot = null,
      screenshotAspect = _defaultAspect,
      screenshotLabel = 'full-page screenshot',
      screenshotCaption = null;

  const DeviceSection.browser({
    super.title,
    required this.url,
    this.screenshot,
    this.screenshotAspect = _defaultAspect,
    this.screenshotLabel = 'full-page screenshot',
    this.screenshotCaption,
  }) : device = DeviceKind.browser,
       screens = const [],
       showLabels = false;

  static const double _defaultAspect = .42;

  final DeviceKind device;

  /// The phone screens, left to right (wrapping into rows on narrow columns).
  /// With an odd number the middle one is drawn larger.
  final List<DeviceScreen> screens;

  /// Writes the label of every screen without a [DeviceScreen.caption] under
  /// its phone. Off by default, as on the board.
  final bool showLabels;

  /// Address shown in the browser bar.
  final String url;

  /// Asset path of the full-page screenshot, or null for a placeholder.
  final String? screenshot;

  /// Width divided by height of the placeholder page (assets use their own).
  final double screenshotAspect;

  /// Placeholder text and accessible description of the screenshot.
  final String screenshotLabel;

  /// Quiet caption under the browser window, centred; none when null.
  final String? screenshotCaption;

  @override
  String get kind => device == DeviceKind.phone ? 'phones' : 'browser';

  @override
  List<SectionBlock> blocks(BuildContext context) => [
    SectionBlock(
      device == DeviceKind.phone
          ? _PhoneStage(screens: screens, showLabels: showLabels)
          : _BrowserStage(
              url: url,
              screenshot: screenshot,
              aspect: screenshotAspect,
              label: screenshotLabel,
              caption: screenshotCaption,
            ),
      media: true,
    ),
  ];
}

/// The soft panel the frames sit on.
class _Stage extends StatelessWidget {
  const _Stage({required this.padding, required this.child, this.alignment});

  final EdgeInsets padding;
  final Widget child;
  final AlignmentGeometry? alignment;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: ColoredBox(
        color: ProjectColors.of(context).soft,
        child: Padding(
          padding: padding,
          child: alignment == null ? child : Align(alignment: alignment!, child: child),
        ),
      ),
    );
  }
}

// -- Phones ----------------------------------------------------------------

/// The picture drawn in a phone: decoded at most this wide (a hero phone at
/// 1.6 times is 230 logical pixels, 690 on a 3x screen), not at the 900 to
/// 1100 pixels of a full screenshot.
const int _screenDecodeWidth = 720;

ImageProvider _screenImage(String asset) => ResizeImage.resizeIfNeeded(_screenDecodeWidth, null, AssetImage(asset));

/// The caption written under [screen]: its own, else its label when [showLabels].
String? _captionOf(DeviceScreen screen, {required bool showLabels}) {
  final text = screen.caption ?? (showLabels ? screen.label : null);
  return text == null || text.isEmpty ? null : text;
}

/// How the phones are laid out in a column [available] pixels wide: the number
/// of phones in each row, and the one scale every row is drawn at.
class _PhonePlan {
  const _PhonePlan(this.rows, this.scale);

  /// Drawn size is at most this many times the natural size...
  static const double maxScale = 1.6;

  /// ...and a row wraps rather than shrink below this many times it.
  static const double minScale = .8;

  static const double gap = 16;

  final List<int> rows;
  final double scale;

  /// Size of a phone, and the radius of its frame.
  static ({double width, double height, double radius}) sizeOf({required bool hero}) =>
      hero ? (width: 144.0, height: 296.0, radius: 28.0) : (width: 130.0, height: 268.0, radius: 26.0);

  /// Whether phone [i] of a row of [n] is the larger middle one: an odd row of
  /// three or more, or a single phone that is the only one in the section.
  static bool isHero(int i, int n, {required bool single}) => n.isOdd && i == n ~/ 2 && (n > 1 || single);

  static double rowWidth(int n, {required bool single}) {
    var width = gap * (n - 1);
    for (var i = 0; i < n; i++) {
      width += sizeOf(hero: isHero(i, n, single: single)).width;
    }
    return width;
  }

  factory _PhonePlan.fit({required int count, required double available}) {
    var perRow = 1;
    for (var n = count; n > 1; n--) {
      if (rowWidth(n, single: n == count) * minScale <= available) {
        perRow = n;
        break;
      }
    }
    // Rows of nearly equal length: 4 phones in rows of 3 become 2 + 2.
    final base = (count / (count / perRow).ceil()).ceil();
    final rows = <int>[];
    for (var left = count; left > 0; left -= base) {
      rows.add(math.min(base, left));
    }
    var widest = 0.0;
    for (final n in rows) {
      widest = math.max(widest, rowWidth(n, single: rows.length == 1));
    }
    return _PhonePlan(rows, math.min(maxScale, math.max(available, 0) / widest));
  }
}

class _PhoneStage extends StatefulWidget {
  const _PhoneStage({required this.screens, required this.showLabels});

  final List<DeviceScreen> screens;
  final bool showLabels;

  @override
  State<_PhoneStage> createState() => _PhoneStageState();
}

class _PhoneStageState extends State<_PhoneStage> {
  /// How long the phones wait for their screenshots before rising anyway.
  static const Duration _patience = Duration(seconds: 2);

  Timer? _giveUp;
  bool _started = false;
  late bool _ready = _rasters.isEmpty;

  List<String> get _rasters => [
    for (final screen in widget.screens)
      if (screen.asset != null && !AssetPicture.isSvg(screen.asset!)) screen.asset!,
  ];

  @override
  void didUpdateWidget(_PhoneStage old) {
    super.didUpdateWidget(old);
    List<String> rastersOf(_PhoneStage stage) => [
      for (final screen in stage.screens)
        if (screen.asset != null && !AssetPicture.isSvg(screen.asset!)) screen.asset!,
    ];
    if (!listEquals(rastersOf(old), rastersOf(widget))) {
      _giveUp?.cancel();
      _started = false;
      _ready = _rasters.isEmpty;
    }
  }

  @override
  void dispose() {
    _giveUp?.cancel();
    super.dispose();
  }

  /// Decodes every screenshot, then lets the phones rise with their screens
  /// already in them (nothing is loaded before the section is on screen).
  void _preload() {
    if (!mounted) return;
    final assets = _rasters;
    void finish() {
      _giveUp?.cancel();
      if (mounted && !_ready && listEquals(assets, _rasters)) setState(() => _ready = true);
    }

    _giveUp = Timer(_patience, finish);
    Future.wait([
      for (final asset in assets) precacheImage(_screenImage(asset), context, onError: (_, _) {}),
    ]).whenComplete(finish);
  }

  @override
  Widget build(BuildContext context) {
    final screens = widget.screens;
    if (screens.isEmpty) return const SizedBox.shrink();
    return VisibleOnce(
      builder: (context, visible) {
        if (visible && !_ready && !_started) {
          _started = true;
          WidgetsBinding.instance.addPostFrameCallback((_) => _preload());
        }
        return _Stage(
          padding: const EdgeInsets.fromLTRB(22, 30, 22, 22),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final plan = _PhonePlan.fit(count: screens.length, available: constraints.maxWidth);
              final rows = <Widget>[];
              var start = 0;
              for (final (r, n) in plan.rows.indexed) {
                rows.add(
                  _PhoneRow(
                    screens: screens.sublist(start, start + n),
                    firstIndex: start,
                    single: plan.rows.length == 1,
                    scale: plan.scale,
                    last: r == plan.rows.length - 1,
                    showLabels: widget.showLabels,
                    play: visible && _ready,
                    showPictures: _ready,
                  ),
                );
                start += n;
              }
              return SizedBox(
                width: double.infinity,
                child: Column(mainAxisSize: MainAxisSize.min, children: rows),
              );
            },
          ),
        );
      },
    );
  }
}

/// One row of phones with their captions, drawn at [scale] times natural size.
/// The phones are scaled as pictures; the captions keep their type size and only
/// take the phones' widths, so they stay readable and wrap.
class _PhoneRow extends StatelessWidget {
  const _PhoneRow({
    required this.screens,
    required this.firstIndex,
    required this.single,
    required this.scale,
    required this.last,
    required this.showLabels,
    required this.play,
    required this.showPictures,
  });

  final List<DeviceScreen> screens;

  /// Position of the first phone among all the section's phones (the rise is staggered by it).
  final int firstIndex;
  final bool single;
  final double scale;
  final bool last;
  final bool showLabels;
  final bool play;
  final bool showPictures;

  @override
  Widget build(BuildContext context) {
    final n = screens.length;
    final heroes = [for (var i = 0; i < n; i++) _PhonePlan.isHero(i, n, single: single)];
    final widths = [for (final hero in heroes) _PhonePlan.sizeOf(hero: hero).width];
    final naturalWidth = widths.fold(0.0, (sum, w) => sum + w) + _PhonePlan.gap * (n - 1);
    final naturalHeight = _PhonePlan.sizeOf(hero: heroes.contains(true)).height;
    final captions = [for (final screen in screens) _captionOf(screen, showLabels: showLabels)];
    final hasCaptions = captions.any((c) => c != null);
    // Phones other than the middle one sit lower and tilt, so they hang below the row by a few pixels.
    final hang = 14 * scale;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: naturalWidth * scale,
          height: naturalHeight * scale,
          child: FittedBox(
            fit: BoxFit.contain,
            alignment: Alignment.bottomCenter,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: _PhonePlan.gap,
              children: [
                for (var i = 0; i < n; i++)
                  _Phone(
                    screen: screens[i],
                    hero: heroes[i],
                    offset: i - (n - 1) / 2,
                    index: firstIndex + i,
                    play: play,
                    showPicture: showPictures,
                  ),
              ],
            ),
          ),
        ),
        if (hasCaptions) ...[
          SizedBox(height: hang + 10),
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: _PhonePlan.gap * scale,
            children: [
              for (var i = 0; i < n; i++)
                SizedBox(
                  width: widths[i] * scale,
                  child: captions[i] == null
                      ? null
                      : Text(
                          captions[i]!,
                          textAlign: TextAlign.center,
                          style: AppText.mono(12, color: AppColors.ink2, height: 1.35),
                        ),
                ),
            ],
          ),
        ] else if (!last)
          SizedBox(height: hang),
        if (!last) const SizedBox(height: 16),
      ],
    );
  }
}

class _Phone extends StatelessWidget {
  const _Phone({
    required this.screen,
    required this.hero,
    required this.offset,
    required this.index,
    required this.play,
    required this.showPicture,
  });

  final DeviceScreen screen;
  final bool hero;

  /// Steps from the middle of the row: -1 is one to the left of the middle
  /// phone, -0.5 the left one of a pair.
  final double offset;
  final int index;
  final bool play;

  /// Draw the screenshot (false until it is decoded; the screen is white until then).
  final bool showPicture;

  Widget _screen() {
    final asset = screen.asset;
    final placeholder = MediaPlaceholder(label: screen.label, color: AppColors.white);
    if (asset == null) return placeholder;
    if (!showPicture) return const ColoredBox(color: AppColors.white);
    if (AssetPicture.isSvg(asset)) {
      return AssetPicture(asset, fit: BoxFit.cover, alignment: Alignment.topCenter);
    }
    return Image(
      image: _screenImage(asset),
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      alignment: Alignment.topCenter,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => placeholder,
      // A picture that arrives late (slow network, after the patience ran out) fades in instead of popping.
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) => AnimatedOpacity(
        opacity: frame == null && !wasSynchronouslyLoaded ? 0 : 1,
        duration: AppMotion.reduced(context) ? Duration.zero : const Duration(milliseconds: 300),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final (:width, :height, :radius) = _PhonePlan.sizeOf(hero: hero);
    final restAngle = offset * 4 * math.pi / 180;
    final startAngle = offset * 6 * math.pi / 180;
    final restY = hero ? 0.0 : math.min(10.0, offset.abs() * 10);
    return Semantics(
      image: true,
      label: 'Phone screen: ${screen.label}',
      excludeSemantics: true,
      child: Entrance(
        play: play,
        delay: Duration(milliseconds: 120 * index),
        duration: AppMotion.hero,
        curve: AppMotion.spring,
        builder: (context, t, child) => Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, lerpDouble(60, restY, t)!),
            child: Transform.rotate(angle: lerpDouble(startAngle, restAngle, t)!, child: child),
          ),
        ),
        child: Container(
          width: width,
          height: height,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(color: AppColors.ink, borderRadius: BorderRadius.circular(radius)),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(radius - 6),
            child: SizedBox.expand(child: _screen()),
          ),
        ),
      ),
    );
  }
}

// -- Browser ---------------------------------------------------------------

class _BrowserStage extends StatelessWidget {
  const _BrowserStage({
    required this.url,
    required this.screenshot,
    required this.aspect,
    required this.label,
    required this.caption,
  });

  final String url;
  final String? screenshot;
  final double aspect;
  final String label;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    return VisibleOnce(
      builder: (context, visible) => _Stage(
        padding: const EdgeInsets.all(22),
        alignment: Alignment.center,
        child: Entrance.rise(
          play: visible,
          distance: 16,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BrowserFrame(url: url, screenshot: visible ? screenshot : null, aspect: aspect, label: label),
              if (caption != null && caption!.isNotEmpty) ...[
                const SizedBox(height: 14),
                Text(
                  caption!,
                  textAlign: TextAlign.center,
                  style: AppText.mono(12, color: AppColors.ink2, height: 1.35),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A browser window showing a tall screenshot that glides up while the pointer
/// is over it (or after a tap on touch screens) and back down when it leaves.
/// Reduced motion keeps it at the top.
class BrowserFrame extends StatefulWidget {
  const BrowserFrame({
    super.key,
    required this.url,
    required this.screenshot,
    required this.aspect,
    required this.label,
    this.scrollDuration = const Duration(seconds: 4),
  });

  final String url;
  final String? screenshot;

  /// Width divided by height of the placeholder page.
  final double aspect;
  final String label;

  /// How long the screenshot takes to reach its bottom.
  final Duration scrollDuration;

  @override
  State<BrowserFrame> createState() => _BrowserFrameState();
}

class _BrowserFrameState extends State<BrowserFrame> with SingleTickerProviderStateMixin {
  late final AnimationController _scroll = AnimationController(vsync: this, duration: widget.scrollDuration);
  ImageStream? _stream;
  ImageStreamListener? _listener;
  double? _assetAspect;
  bool _tapped = false;
  PointerDeviceKind _lastPointer = PointerDeviceKind.mouse;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduced(context)) {
      _scroll.stop();
      _scroll.value = 0;
    }
    _resolveAsset();
  }

  @override
  void didUpdateWidget(BrowserFrame old) {
    super.didUpdateWidget(old);
    if (old.screenshot != widget.screenshot) _resolveAsset();
  }

  /// Reads the real picture's size so the scroll distance is exact.
  void _resolveAsset() {
    final asset = widget.screenshot;
    _stopListening();
    if (asset == null) return;
    final stream = _provider(asset).resolve(createLocalImageConfiguration(context));
    final listener = ImageStreamListener((info, _) {
      final aspect = info.image.width / info.image.height;
      if (mounted && aspect != _assetAspect) setState(() => _assetAspect = aspect);
    }, onError: (_, _) {});
    stream.addListener(listener);
    _stream = stream;
    _listener = listener;
  }

  ImageProvider _provider(String asset) => ResizeImage.resizeIfNeeded(1600, null, AssetImage(asset));

  void _stopListening() {
    final listener = _listener;
    if (listener != null) _stream?.removeListener(listener);
    _stream = null;
    _listener = null;
  }

  void _setActive(bool active) {
    if (AppMotion.reduced(context)) return;
    if (active) {
      _scroll.forward();
    } else {
      _scroll.reverse();
    }
  }

  @override
  void dispose() {
    _stopListening();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final asset = widget.screenshot;
    return MouseRegion(
      onEnter: (_) => _setActive(true),
      onExit: (_) => _setActive(false),
      child: Listener(
        onPointerDown: (event) => _lastPointer = event.kind,
        child: GestureDetector(
          // Touch screens have no hover: a tap scrolls down and up again. A
          // mouse click is left to the hover.
          onTap: () {
            if (_lastPointer == PointerDeviceKind.mouse) return;
            _tapped = !_tapped;
            _setActive(_tapped);
          },
          child: Semantics(
            image: true,
            label: 'Screenshot of ${widget.url}: ${widget.label}',
            excludeSemantics: true,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  boxShadow: [BoxShadow(color: AppColors.line, offset: Offset(0, 1))],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _TitleBar(url: widget.url),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final width = constraints.maxWidth;
                        // 220 in the narrow column, taller when the frame is wide.
                        final viewport = (width * .36).clamp(220.0, 420.0);
                        final page = width / (_assetAspect ?? widget.aspect);
                        final travel = math.max(0.0, page - viewport);
                        return ClipRect(
                          child: SizedBox(
                            height: viewport,
                            child: OverflowBox(
                              alignment: Alignment.topCenter,
                              minHeight: 0,
                              maxHeight: double.infinity,
                              child: AnimatedBuilder(
                                animation: _scroll,
                                builder: (context, child) => Transform.translate(
                                  offset: Offset(0, -travel * Curves.easeInOut.transform(_scroll.value)),
                                  child: child,
                                ),
                                child: SizedBox(
                                  key: const ValueKey('browser-screenshot'),
                                  width: width,
                                  height: page,
                                  child: asset == null
                                      ? MediaPlaceholder(
                                          label: widget.label,
                                          color: AppColors.aqua,
                                          alignment: Alignment.topCenter,
                                        )
                                      : Image(
                                          image: _provider(asset),
                                          fit: BoxFit.fill,
                                          // Fades in when it finishes decoding instead of popping onto a white page.
                                          frameBuilder: (context, child, frame, wasSynchronouslyLoaded) =>
                                              AnimatedOpacity(
                                                opacity: frame == null && !wasSynchronouslyLoaded ? 0 : 1,
                                                duration: AppMotion.reduced(context)
                                                    ? Duration.zero
                                                    : const Duration(milliseconds: 300),
                                                child: child,
                                              ),
                                          errorBuilder: (_, _, _) =>
                                              MediaPlaceholder(label: widget.label, alignment: Alignment.topCenter),
                                        ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TitleBar extends StatelessWidget {
  const _TitleBar({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      color: const Color(0xFFF3F1EC),
      child: Row(
        children: [
          for (final color in const [AppColors.coral, AppColors.amber, AppColors.mint]) ...[
            DecoratedBox(
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: const SizedBox.square(dimension: 10),
            ),
            const SizedBox(width: 8),
          ],
          const SizedBox(width: 2),
          Expanded(
            child: Container(
              height: 24,
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(8)),
              child: Text(
                url,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.mono(11, color: AppColors.muted, height: 1),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
