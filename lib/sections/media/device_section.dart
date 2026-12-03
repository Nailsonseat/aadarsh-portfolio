import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_text.dart';
import '../../widgets/entrance.dart';
import '../media_placeholder.dart';
import '../project_section.dart';

/// Which device frame a [DeviceSection] draws.
enum DeviceKind { phone, browser }

/// One phone screen: a screenshot ([asset]) or, until it exists, a white
/// placeholder showing [label].
class DeviceScreen {
  const DeviceScreen({required this.label, this.asset});

  final String label;
  final String? asset;
}

/// Screenshots in device frames (boards 18 and 19).
///
/// [DeviceSection.phone] fans up to five screens in phone frames, for the
/// Flutter apps. [DeviceSection.browser] puts one tall screenshot in a browser
/// window and scrolls it on hover, for the web projects.
class DeviceSection extends ProjectSection {
  const DeviceSection.phone({super.title, required this.screens})
    : device = DeviceKind.phone,
      url = '',
      screenshot = null,
      screenshotAspect = _defaultAspect,
      screenshotLabel = 'full-page screenshot';

  const DeviceSection.browser({
    super.title,
    required this.url,
    this.screenshot,
    this.screenshotAspect = _defaultAspect,
    this.screenshotLabel = 'full-page screenshot',
  }) : device = DeviceKind.browser,
       screens = const [];

  static const double _defaultAspect = .42;

  final DeviceKind device;

  /// The phone screens, left to right. The middle one is drawn larger.
  final List<DeviceScreen> screens;

  /// Address shown in the browser bar.
  final String url;

  /// Asset path of the full-page screenshot, or null for a placeholder.
  final String? screenshot;

  /// Width divided by height of the placeholder page (assets use their own).
  final double screenshotAspect;

  /// Placeholder text and accessible description of the screenshot.
  final String screenshotLabel;

  @override
  String get kind => device == DeviceKind.phone ? 'phones' : 'browser';

  @override
  List<SectionBlock> blocks(BuildContext context) => [
    SectionBlock(
      device == DeviceKind.phone
          ? _PhoneStage(screens: screens)
          : _BrowserStage(url: url, screenshot: screenshot, aspect: screenshotAspect, label: screenshotLabel),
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

class _PhoneStage extends StatelessWidget {
  const _PhoneStage({required this.screens});

  final List<DeviceScreen> screens;

  @override
  Widget build(BuildContext context) {
    final hero = screens.length ~/ 2;
    return VisibleOnce(
      builder: (context, visible) => _Stage(
        padding: const EdgeInsets.fromLTRB(22, 30, 22, 22),
        child: SizedBox(
          width: double.infinity,
          // The row has a fixed natural size; on narrow screens it scales down
          // instead of overflowing.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.bottomCenter,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: 16,
              children: [
                for (var i = 0; i < screens.length; i++)
                  _Phone(screen: screens[i], hero: i == hero, offset: i - hero, index: i, visible: visible),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Phone extends StatelessWidget {
  const _Phone({
    required this.screen,
    required this.hero,
    required this.offset,
    required this.index,
    required this.visible,
  });

  final DeviceScreen screen;
  final bool hero;

  /// Steps from the middle phone: -1 is one to its left.
  final int offset;
  final int index;
  final bool visible;

  @override
  Widget build(BuildContext context) {
    final width = hero ? 144.0 : 130.0;
    final height = hero ? 296.0 : 268.0;
    final radius = hero ? 28.0 : 26.0;
    final restAngle = offset * 4 * math.pi / 180;
    final startAngle = offset * 6 * math.pi / 180;
    final restY = hero ? 0.0 : 10.0;
    return Semantics(
      image: true,
      label: 'Phone screen: ${screen.label}',
      excludeSemantics: true,
      child: Entrance(
        play: visible,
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
            child: SizedBox.expand(
              child: SectionImage(asset: screen.asset, label: screen.label, placeholderColor: AppColors.white),
            ),
          ),
        ),
      ),
    );
  }
}

// -- Browser ---------------------------------------------------------------

class _BrowserStage extends StatelessWidget {
  const _BrowserStage({required this.url, required this.screenshot, required this.aspect, required this.label});

  final String url;
  final String? screenshot;
  final double aspect;
  final String label;

  @override
  Widget build(BuildContext context) {
    return VisibleOnce(
      builder: (context, visible) => _Stage(
        padding: const EdgeInsets.all(22),
        alignment: Alignment.center,
        child: Entrance.rise(
          play: visible,
          distance: 16,
          child: BrowserFrame(url: url, screenshot: visible ? screenshot : null, aspect: aspect, label: label),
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
