import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_website/sections/media/audio_section.dart';
import 'package:portfolio_website/sections/media/device_samples.dart';
import 'package:portfolio_website/sections/media/device_section.dart';
import 'package:portfolio_website/sections/media/embed_section.dart';
import 'package:portfolio_website/sections/media/loop_section.dart';
import 'package:portfolio_website/sections/media/media_round_button.dart';
import 'package:portfolio_website/sections/media/mosaic_section.dart';
import 'package:portfolio_website/sections/project_section.dart';

import 'section_harness.dart';

/// Puts [inner] below the fold so tests can scroll it into view.
class _BelowTheFold extends ProjectSection {
  const _BelowTheFold(this.inner);

  final ProjectSection inner;

  @override
  String get kind => 'test';

  @override
  List<SectionBlock> blocks(BuildContext context) => [
    const SectionBlock(SizedBox(height: 3000)),
    ...inner.blocks(context),
  ];
}

class _FakeVideo implements LoopVideo {
  bool initialized = false;
  bool playing = false;
  bool disposed = false;
  int plays = 0;

  @override
  Future<void> initialize() async => initialized = true;

  @override
  Future<void> play() async {
    playing = true;
    plays++;
  }

  @override
  Future<void> pause() async => playing = false;

  @override
  Future<void> dispose() async => disposed = true;

  @override
  Size get size => const Size(1600, 1000);

  @override
  Widget buildView(BuildContext context) => const SizedBox(key: ValueKey('fake-video'));
}

class _FakeAudio implements SectionAudioPlayer {
  final _playing = StreamController<bool>.broadcast();
  final _position = StreamController<Duration>.broadcast();
  final _duration = StreamController<Duration?>.broadcast();
  bool loadFails = false;
  bool disposed = false;
  Duration? lastSeek;

  @override
  Stream<bool> get playing => _playing.stream;

  @override
  Stream<Duration> get position => _position.stream;

  @override
  Stream<Duration?> get duration => _duration.stream;

  @override
  Future<void> load() async {
    if (loadFails) throw StateError('no such clip');
  }

  @override
  Future<void> play() async => _playing.add(true);

  @override
  Future<void> pause() async => _playing.add(false);

  @override
  Future<void> seek(Duration position) async => lastSeek = position;

  @override
  Future<void> dispose() async => disposed = true;

  void emitLength(Duration length) => _duration.add(length);

  void emitPosition(Duration position) => _position.add(position);
}

/// Pumps one frame, so tickers that just started take their first tick, and then
/// [duration] more. (A ticker measures time from its first frame, so a single
/// long pump right after starting one would not move it.)
Future<void> elapse(WidgetTester tester, Duration duration) async {
  await tester.pump();
  await tester.pump(duration);
}

/// Lets every entrance finish, including the ones that wait on a delay timer
/// and only then start their ticker (which takes a further frame).
Future<void> finish(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  await tester.pump(const Duration(seconds: 2));
  await tester.pump(const Duration(seconds: 2));
}

String _buttonLabel(WidgetTester tester) => tester.widget<MediaRoundButton>(find.byType(MediaRoundButton)).label;

void main() {
  expectSamplesLayOut(mediaExtraSamples);

  // The narrowest column the page ever gives a section.
  for (final sample in mediaExtraSamples()) {
    testWidgets('${sample.className} (${sample.name}) lays out at 320px', (tester) async {
      await pumpSection(tester, sample.section, width: 320, palette: sample.palette);
      await settle(tester);
      expect(tester.takeException(), isNull);
    });
  }

  group('DeviceSection.phone', () {
    const screens = [DeviceScreen(label: 'Login'), DeviceScreen(label: 'Home'), DeviceScreen(label: 'Detail')];

    testWidgets('draws the middle phone larger than its neighbours', (tester) async {
      await pumpSection(tester, const DeviceSection.phone(screens: screens));
      await settle(tester);
      expect(find.text('Login'), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Detail'), findsOneWidget);
      Finder frame(double w, double h) => find.byWidgetPredicate(
        (widget) => widget is Container && widget.constraints == BoxConstraints.tightFor(width: w, height: h),
      );
      expect(frame(144, 296), findsOneWidget);
      expect(frame(130, 268), findsNWidgets(2));
    });

    testWidgets('phones rise one after another', (tester) async {
      await pumpSection(tester, const DeviceSection.phone(screens: screens));
      await elapse(tester, const Duration(milliseconds: 150));
      double opacityOf(String label) =>
          tester.widget<Opacity>(find.ancestor(of: find.text(label), matching: find.byType(Opacity)).first).opacity;
      expect(opacityOf('Login'), greaterThan(0));
      expect(opacityOf('Detail'), 0);
      await finish(tester);
      expect(opacityOf('Detail'), 1);
    });

    testWidgets('fans out five screens and scales down on a narrow column', (tester) async {
      const five = [
        DeviceScreen(label: 'One'),
        DeviceScreen(label: 'Two'),
        DeviceScreen(label: 'Three'),
        DeviceScreen(label: 'Four'),
        DeviceScreen(label: 'Five'),
      ];
      await pumpSection(tester, const DeviceSection.phone(screens: five), width: 320);
      await settle(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('Five'), findsOneWidget);
    });

    testWidgets('shows the final state at once with reduced motion', (tester) async {
      await pumpSection(tester, const DeviceSection.phone(screens: screens), reducedMotion: true);
      expect(
        tester.widget<Opacity>(find.ancestor(of: find.text('Detail'), matching: find.byType(Opacity)).first).opacity,
        1,
      );
    });
  });

  group('DeviceSection.browser', () {
    final screenshot = find.byKey(const ValueKey('browser-screenshot'));

    Future<TestGesture> hoverOver(WidgetTester tester, Finder target) async {
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: const Offset(1, 1));
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(target));
      return mouse;
    }

    testWidgets('shows the address and scrolls the tall screenshot up while hovered', (tester) async {
      await pumpSection(tester, const DeviceSection.browser(url: 'grocery.example'));
      await settle(tester);
      expect(find.text('grocery.example'), findsOneWidget);
      final top = tester.getTopLeft(screenshot).dy;

      final mouse = await hoverOver(tester, find.byType(BrowserFrame));
      await elapse(tester, const Duration(milliseconds: 4500));
      final scrolled = tester.getTopLeft(screenshot).dy;
      expect(scrolled, lessThan(top - 500));

      await mouse.moveTo(const Offset(1, 1));
      await elapse(tester, const Duration(milliseconds: 4500));
      expect(tester.getTopLeft(screenshot).dy, closeTo(top, .5));
    });

    testWidgets('stops at the bottom of the page', (tester) async {
      await pumpSection(tester, const DeviceSection.browser(url: 'x', screenshotAspect: .5));
      await settle(tester);
      final frameBottom = tester.getBottomLeft(find.byType(BrowserFrame)).dy;
      await hoverOver(tester, find.byType(BrowserFrame));
      await elapse(tester, const Duration(seconds: 6));
      // The page's bottom edge has reached the bottom of the viewport.
      expect(tester.getBottomLeft(screenshot).dy, closeTo(frameBottom, .5));
    });

    testWidgets('a tap scrolls it on touch screens, a second tap brings it back', (tester) async {
      await pumpSection(tester, const DeviceSection.browser(url: 'x'));
      await settle(tester);
      final top = tester.getTopLeft(screenshot).dy;
      await tester.tap(find.byType(BrowserFrame));
      await elapse(tester, const Duration(milliseconds: 4500));
      expect(tester.getTopLeft(screenshot).dy, lessThan(top - 500));
      await tester.tap(find.byType(BrowserFrame));
      await elapse(tester, const Duration(milliseconds: 4500));
      expect(tester.getTopLeft(screenshot).dy, closeTo(top, .5));
    });

    testWidgets('does not scroll with reduced motion', (tester) async {
      await pumpSection(tester, const DeviceSection.browser(url: 'x'), reducedMotion: true);
      final top = tester.getTopLeft(screenshot).dy;
      await hoverOver(tester, find.byType(BrowserFrame));
      await elapse(tester, const Duration(seconds: 5));
      expect(tester.getTopLeft(screenshot).dy, top);
    });
  });

  group('LoopSection', () {
    Finder dot() => find.byWidgetPredicate((w) => w is SizedBox && w.width == 18 && w.height == 18);
    Offset dotAt(WidgetTester tester) => tester.getTopLeft(dot()) - tester.getTopLeft(find.byType(AspectRatio));

    testWidgets('moves its stand-in dot while on screen and the button pauses it', (tester) async {
      await pumpSection(tester, const LoopSection());
      final box = tester.getSize(find.byType(AspectRatio));
      expect(_buttonLabel(tester), 'Pause loop');
      final rest = dotAt(tester);
      expect(rest.dx, closeTo(box.width * .12, 1));

      await tester.pump(const Duration(milliseconds: 1400));
      expect(dotAt(tester).dx, closeTo(box.width * .62, 1));
      expect(dotAt(tester).dy, closeTo(box.height * .30, 1));

      await tester.tap(find.byType(MediaRoundButton));
      await tester.pump();
      expect(_buttonLabel(tester), 'Play loop');
      final frozen = dotAt(tester);
      await tester.pump(const Duration(seconds: 2));
      expect(dotAt(tester), frozen);

      await tester.tap(find.byType(MediaRoundButton));
      await tester.pump();
      expect(_buttonLabel(tester), 'Pause loop');
    });

    testWidgets('starts paused with reduced motion, and can be played on request', (tester) async {
      await pumpSection(tester, const LoopSection(), reducedMotion: true);
      expect(_buttonLabel(tester), 'Play loop');
      final rest = dotAt(tester);
      await tester.pump(const Duration(seconds: 2));
      expect(dotAt(tester), rest);

      await tester.tap(find.byType(MediaRoundButton));
      await elapse(tester, const Duration(milliseconds: 1400));
      expect(_buttonLabel(tester), 'Pause loop');
      expect(dotAt(tester), isNot(rest));
    });

    testWidgets('loads and plays its clip only while on screen', (tester) async {
      final video = _FakeVideo();
      final section = _BelowTheFold(LoopSection(asset: 'clip.mp4', videoFactory: ({asset, url}) => video));
      await pumpSection(tester, section);
      await tester.pump(const Duration(milliseconds: 200));
      expect(video.initialized, isFalse);

      await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -3000));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 200));
      expect(video.initialized, isTrue);
      expect(video.playing, isTrue);
      expect(find.byKey(const ValueKey('fake-video')), findsOneWidget);

      await tester.drag(find.byType(SingleChildScrollView), const Offset(0, 3000));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 200));
      expect(video.playing, isFalse);
    });

    testWidgets('the button pauses and resumes the clip', (tester) async {
      final video = _FakeVideo();
      await pumpSection(tester, LoopSection(asset: 'clip.mp4', videoFactory: ({asset, url}) => video));
      await tester.pump(const Duration(milliseconds: 200));
      expect(video.playing, isTrue);

      await tester.tap(find.byType(MediaRoundButton));
      await tester.pump();
      expect(video.playing, isFalse);
      expect(_buttonLabel(tester), 'Play loop');

      await tester.tap(find.byType(MediaRoundButton));
      await tester.pump();
      expect(video.playing, isTrue);
    });

    testWidgets('with reduced motion the clip loads but does not play until asked', (tester) async {
      final video = _FakeVideo();
      await pumpSection(
        tester,
        LoopSection(asset: 'clip.mp4', videoFactory: ({asset, url}) => video),
        reducedMotion: true,
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(video.initialized, isTrue);
      expect(video.playing, isFalse);

      await tester.tap(find.byType(MediaRoundButton));
      await tester.pump();
      expect(video.playing, isTrue);
    });

    testWidgets('falls back to the stand-in when the clip cannot load', (tester) async {
      await pumpSection(tester, LoopSection(asset: 'missing.mp4', videoFactory: ({asset, url}) => _BrokenVideo()));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 1400));
      expect(tester.takeException(), isNull);
      expect(dot(), findsOneWidget);
    });

    testWidgets('disposes its clip', (tester) async {
      final video = _FakeVideo();
      await pumpSection(tester, LoopSection(asset: 'clip.mp4', videoFactory: ({asset, url}) => video));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpWidget(const SizedBox());
      expect(video.disposed, isTrue);
    });
  });

  group('AudioSection', () {
    testWidgets('a preview toggles its waveform without any player', (tester) async {
      await pumpSection(tester, const AudioSection(name: 'Pitch'));
      expect(find.text('Pitch'), findsOneWidget);
      expect(find.text('[0:00]'), findsOneWidget);
      expect(_buttonLabel(tester), 'Play audio');
      await tester.pump(const Duration(seconds: 3));
      // Resting: no frames are being scheduled.
      expect(tester.binding.hasScheduledFrame, isFalse);

      await tester.tap(find.byType(MediaRoundButton));
      await tester.pump();
      expect(_buttonLabel(tester), 'Pause audio');
      await tester.pump(const Duration(seconds: 1));
      expect(tester.binding.hasScheduledFrame, isTrue, reason: 'the bars are breathing');

      await tester.tap(find.byType(MediaRoundButton));
      await tester.pump(const Duration(seconds: 1));
      expect(_buttonLabel(tester), 'Play audio');
      expect(tester.binding.hasScheduledFrame, isFalse, reason: 'the bars froze');
    });

    testWidgets('bars do not breathe with reduced motion', (tester) async {
      await pumpSection(tester, const AudioSection(name: 'Pitch'), reducedMotion: true);
      await tester.tap(find.byType(MediaRoundButton));
      await tester.pump(const Duration(seconds: 1));
      expect(_buttonLabel(tester), 'Pause audio');
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('creates its player on the first press, then plays, pauses and shows the time', (tester) async {
      final player = _FakeAudio();
      var created = 0;
      await pumpSection(
        tester,
        AudioSection(
          name: 'Track',
          asset: 'track.mp3',
          playerFactory: ({asset, url}) {
            created++;
            return player;
          },
        ),
      );
      expect(created, 0, reason: 'nothing loads before the first press');
      expect(find.text('0:00'), findsOneWidget);

      await tester.tap(find.byType(MediaRoundButton));
      await tester.pump();
      await tester.pump();
      expect(created, 1);
      player.emitLength(const Duration(minutes: 3, seconds: 42));
      player.emitPosition(const Duration(seconds: 12));
      await tester.pump();
      expect(_buttonLabel(tester), 'Pause audio');
      expect(find.text('0:12 / 3:42'), findsOneWidget);

      await tester.tap(find.byType(MediaRoundButton));
      await tester.pump();
      await tester.pump();
      expect(_buttonLabel(tester), 'Play audio');
      expect(created, 1);
    });

    testWidgets('tapping the waveform seeks', (tester) async {
      final player = _FakeAudio();
      await pumpSection(
        tester,
        AudioSection(name: 'Track', url: 'https://x.test/a.mp3', playerFactory: ({asset, url}) => player),
      );
      await tester.tap(find.byType(MediaRoundButton));
      await tester.pump();
      await tester.pump();
      player.emitLength(const Duration(seconds: 100));
      await tester.pump();

      final track = find.byWidgetPredicate((w) => w is SizedBox && w.height == 36 && w.width == double.infinity);
      final rect = tester.getRect(track);
      await tester.tapAt(Offset(rect.left + rect.width * .5, rect.center.dy));
      await tester.pump();
      expect(player.lastSeek!.inMilliseconds, closeTo(50000, 600));
    });

    testWidgets('says so when the clip cannot be loaded', (tester) async {
      final player = _FakeAudio()..loadFails = true;
      await pumpSection(
        tester,
        AudioSection(name: 'Track', asset: 'gone.mp3', playerFactory: ({asset, url}) => player),
      );
      await tester.tap(find.byType(MediaRoundButton));
      await tester.pump();
      await tester.pump();
      expect(find.text('unavailable'), findsOneWidget);
      expect(_buttonLabel(tester), 'Play audio');
      expect(player.disposed, isTrue);
    });
  });

  group('MosaicSection', () {
    const board = [
      MosaicTile(label: 'team at work', rows: 2),
      MosaicTile(label: 'stage'),
      MosaicTile(label: 'badge', shape: MosaicShape.circle),
      MosaicTile(label: 'results board', columns: 2),
    ];

    test('places tiles in the first free spot, in reading order', () {
      final placed = MosaicSection.place(board, 3);
      expect(placed.map((p) => (p.column, p.row)), [(0, 0), (1, 0), (2, 0), (1, 1)]);
    });

    test('wraps to a new row when a wide tile does not fit', () {
      final placed = MosaicSection.place(const [
        MosaicTile(label: 'a', columns: 2),
        MosaicTile(label: 'b', columns: 2),
      ], 3);
      expect(placed.map((p) => (p.column, p.row)), [(0, 0), (0, 1)]);
    });

    testWidgets('lays tiles out on the 2fr 1fr 1fr grid', (tester) async {
      await pumpSection(tester, const MosaicSection(tiles: board));
      await settle(tester);
      Size sizeOf(String label) =>
          tester.getSize(find.ancestor(of: find.text(label), matching: find.byType(ClipRRect)).first);
      // 680 wide: one fraction is (680 - 2 * 10) / 4 = 165; rows are 22.4% of the width.
      final row = 680 * .224;
      expect(sizeOf('team at work').width, closeTo(330, .5));
      expect(sizeOf('team at work').height, closeTo(row * 2 + 10, .5));
      expect(sizeOf('stage').width, closeTo(165, .5));
      expect(sizeOf('stage').height, closeTo(row, .5));
      expect(sizeOf('results board').width, closeTo(340, .5));
    });

    testWidgets('the circle tile is fully rounded', (tester) async {
      await pumpSection(tester, const MosaicSection(tiles: board));
      final clip = tester.widget<ClipRRect>(
        find.ancestor(of: find.text('badge'), matching: find.byType(ClipRRect)).first,
      );
      expect(clip.borderRadius, BorderRadius.circular(999));
    });

    testWidgets('tiles pop in 80ms apart', (tester) async {
      await pumpSection(tester, const MosaicSection(tiles: board));
      await elapse(tester, const Duration(milliseconds: 150));
      double opacityOf(String label) =>
          tester.widget<Opacity>(find.ancestor(of: find.text(label), matching: find.byType(Opacity)).first).opacity;
      expect(opacityOf('team at work'), greaterThan(0));
      expect(opacityOf('results board'), 0);
      await finish(tester);
      expect(opacityOf('results board'), 1);
    });

    testWidgets('shows every tile at once with reduced motion', (tester) async {
      await pumpSection(tester, const MosaicSection(tiles: board), reducedMotion: true);
      for (final tile in board) {
        expect(
          tester
              .widget<Opacity>(find.ancestor(of: find.text(tile.label), matching: find.byType(Opacity)).first)
              .opacity,
          1,
        );
      }
    });
  });

  group('EmbedSection', () {
    Widget frame(BuildContext context, String url, String title) => Text('frame:$url', key: const ValueKey('frame'));

    testWidgets('asks for nothing until "Load it here" is pressed', (tester) async {
      var built = 0;
      await pumpSection(
        tester,
        EmbedSection(
          provider: 'Kaggle notebook',
          heading: 'Shopper model',
          embedUrl: 'https://www.kaggle.com/embed/x',
          openLink: 'https://www.kaggle.com/x',
          openLabel: 'Open on Kaggle',
          frameBuilder: (context, url, title) {
            built++;
            return frame(context, url, title);
          },
        ),
      );
      await settle(tester);
      expect(find.text('Kaggle notebook'), findsOneWidget);
      expect(find.text('Shopper model'), findsOneWidget);
      expect(find.text('Open on Kaggle ↗'), findsOneWidget);
      expect(built, 0);
      expect(find.byKey(const ValueKey('frame')), findsNothing);

      final card = find.ancestor(of: find.text('Kaggle notebook'), matching: find.byType(ClipRRect)).first;
      final collapsed = tester.getSize(card).height;
      await tester.tap(find.text('Load it here'));
      await tester.pump();
      await settle(tester);
      expect(built, greaterThan(0));
      expect(find.byKey(const ValueKey('frame')), findsOneWidget);
      expect(find.text('frame:https://www.kaggle.com/embed/x'), findsOneWidget);
      expect(find.text('Load it here'), findsNothing);
      expect(tester.getSize(card).height, closeTo(collapsed + 14 + 520, 1));
    });

    testWidgets('never frames an address that is not https', (tester) async {
      await pumpSection(
        tester,
        EmbedSection(
          provider: 'Demo',
          heading: 'Local',
          embedUrl: 'javascript:alert(1)',
          openLink: 'https://example.com',
          openLabel: 'Open',
          frameBuilder: frame,
        ),
      );
      await settle(tester);
      expect(find.text('Load it here'), findsNothing);
      expect(find.text('Open ↗'), findsOneWidget);
    });

    testWidgets('the frame fades in after the card has grown', (tester) async {
      await pumpSection(
        tester,
        EmbedSection(provider: 'P', heading: 'H', embedUrl: 'https://example.com', frameBuilder: frame),
      );
      await tester.tap(find.text('Load it here'));
      await elapse(tester, const Duration(milliseconds: 100));
      double opacity() => tester
          .widget<Opacity>(find.ancestor(of: find.byKey(const ValueKey('frame')), matching: find.byType(Opacity)).first)
          .opacity;
      expect(opacity(), 0);
      await finish(tester);
      expect(opacity(), 1);
    });

    testWidgets('with reduced motion the frame is there straight away', (tester) async {
      await pumpSection(
        tester,
        EmbedSection(provider: 'P', heading: 'H', embedUrl: 'https://example.com', frameBuilder: frame),
        reducedMotion: true,
      );
      await tester.tap(find.text('Load it here'));
      await tester.pump();
      expect(find.byKey(const ValueKey('frame')), findsOneWidget);
    });
  });
}

class _BrokenVideo implements LoopVideo {
  @override
  Future<void> initialize() async => throw StateError('cannot decode');

  @override
  Future<void> play() async {}

  @override
  Future<void> pause() async {}

  @override
  Future<void> dispose() async {}

  @override
  Size get size => Size.zero;

  @override
  Widget buildView(BuildContext context) => const SizedBox();
}
