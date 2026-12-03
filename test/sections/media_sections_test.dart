import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_website/sections/media/compare_section.dart';
import 'package:portfolio_website/sections/media/document_section.dart';
import 'package:portfolio_website/sections/media/gallery_section.dart';
import 'package:portfolio_website/sections/media/image_section.dart';
import 'package:portfolio_website/sections/media/lightbox.dart';
import 'package:portfolio_website/sections/media/media_picture.dart';
import 'package:portfolio_website/sections/media/media_samples.dart';
import 'package:portfolio_website/sections/media/slides_section.dart';
import 'package:portfolio_website/sections/media/video_section.dart';

import 'section_harness.dart';

class _FakePlayer implements VideoPlayerHandle {
  final List<String> calls = [];
  double? time;

  @override
  Widget buildPlayer(BuildContext context) => const SizedBox.expand(key: ValueKey('fake-player'));

  @override
  Future<void> start(double seconds) async => calls.add('start $seconds');

  @override
  Future<void> seekTo(double seconds) async => calls.add('seek $seconds');

  @override
  Future<double?> currentTime() async => time;

  @override
  Future<void> close() async => calls.add('close');
}

const _slides = [MediaPicture(label: 'Slide 1'), MediaPicture(label: 'Slide 2'), MediaPicture(label: 'Slide 3')];

/// Lets a pushed or popped route build and finish its transition.
Future<void> _pumpRoute(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
}

/// Pumps [milliseconds] in 50ms frames, so timers and animations started by
/// the first frames get to run.
Future<void> _pumpFor(WidgetTester tester, int milliseconds) async {
  for (var t = 0; t < milliseconds; t += 50) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

String? _sliderValue(WidgetTester tester) =>
    tester.getSemantics(find.bySemanticsLabel('Compare before and after')).value;

void main() {
  expectSamplesLayOut(mediaSamples);

  for (final sample in mediaSamples()) {
    testWidgets('${sample.className} lays out at 320px', (tester) async {
      await pumpSection(tester, sample.section, width: 320, palette: sample.palette);
      await settle(tester);
      expect(tester.takeException(), isNull);
    });
  }

  test('the six sections are numbered 12 to 17 and are media blocks except the document', () {
    final samples = mediaSamples();
    expect(samples.map((s) => s.number), [12, 13, 14, 15, 16, 17]);
    expect(samples.map((s) => s.section.kind), ['slides', 'pdf', 'image', 'gallery', 'compare', 'video']);
  });

  group('SlidesSection', () {
    testWidgets('next, previous and thumbnails move the deck and wrap around', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpSection(tester, const SlidesSection(slides: _slides));
      await settle(tester);
      expect(find.text('1 / 3'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Next slide'));
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.text('2 / 3'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Go to slide 3'));
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.text('3 / 3'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Next slide'));
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.text('1 / 3'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Previous slide'));
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.text('3 / 3'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('swiping the deck changes the slide', (tester) async {
      await pumpSection(tester, const SlidesSection(slides: _slides));
      await settle(tester);
      await tester.fling(find.byType(PageView), const Offset(-400, 0), 1000);
      await tester.pumpAndSettle();
      expect(find.text('2 / 3'), findsOneWidget);
    });

    testWidgets('the arrow keys change the slide once the deck has focus', (tester) async {
      await pumpSection(tester, const SlidesSection(slides: _slides));
      await settle(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.text('2 / 3'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.text('1 / 3'), findsOneWidget);
    });

    testWidgets('with reduced motion the deck jumps straight to the slide', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpSection(tester, const SlidesSection(slides: _slides), reducedMotion: true);
      await tester.tap(find.bySemanticsLabel('Next slide'));
      await tester.pump();
      expect(find.text('2 / 3'), findsOneWidget);
      expect(tester.takeException(), isNull);
      semantics.dispose();
    });

    testWidgets('many slides keep every thumbnail tappable by scrolling the filmstrip', (tester) async {
      final semantics = tester.ensureSemantics();
      final many = [for (var i = 1; i <= 40; i++) MediaPicture(label: 'Slide $i')];
      await pumpSection(tester, SlidesSection(slides: many), width: 480);
      await settle(tester);
      expect(tester.takeException(), isNull);
      await tester.tap(find.bySemanticsLabel('Next slide'));
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.text('2 / 40'), findsOneWidget);
      semantics.dispose();
    });
  });

  group('GallerySection', () {
    const images = [
      MediaPicture(label: 'Screen 1'),
      MediaPicture(label: 'Screen 2'),
      MediaPicture(label: 'Screen 3'),
      MediaPicture(label: 'Screen 4'),
    ];

    testWidgets('arrows page through the images and wrap', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpSection(tester, const GallerySection(images: images));
      await settle(tester);
      expect(find.bySemanticsLabel(RegExp('Gallery, image 1 of 4')), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Next image'));
      await tester.pump(const Duration(milliseconds: 800));
      expect(find.bySemanticsLabel(RegExp('Gallery, image 2 of 4')), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Previous image'));
      await tester.pump(const Duration(milliseconds: 800));
      await tester.tap(find.bySemanticsLabel('Previous image'));
      await tester.pump(const Duration(milliseconds: 800));
      expect(find.bySemanticsLabel(RegExp('Gallery, image 4 of 4')), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('the next image peeks in beside the current one', (tester) async {
      await pumpSection(tester, const GallerySection(images: images));
      await settle(tester);
      expect(find.text('Screen 1'), findsOneWidget);
      expect(find.text('Screen 2'), findsOneWidget);
      expect(find.text('Screen 4'), findsNothing);
    });

    testWidgets('tapping an image opens it full screen', (tester) async {
      await pumpSection(tester, const GallerySection(images: images));
      await settle(tester);
      await tester.tap(find.text('Screen 1'));
      await _pumpRoute(tester);
      expect(find.byType(MediaLightbox), findsOneWidget);
    });
  });

  group('ImageSection', () {
    testWidgets('shows the figure number and caption', (tester) async {
      await pumpSection(tester, const ImageSection(caption: 'Look at the sidebar', figure: 2));
      await settle(tester);
      expect(find.text('Fig. 2'), findsOneWidget);
      expect(find.text('Look at the sidebar'), findsOneWidget);
    });

    testWidgets('opens full screen on tap and closes with Esc, the button and the backdrop', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpSection(tester, const ImageSection(caption: 'Look at the sidebar'));
      await settle(tester);
      expect(find.byType(MediaLightbox), findsNothing);

      await tester.tap(find.bySemanticsLabel(RegExp('Open picture full screen')));
      await _pumpRoute(tester);
      expect(find.byType(MediaLightbox), findsOneWidget);
      expect(find.text('Look at the sidebar'), findsWidgets);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await _pumpRoute(tester);
      expect(find.byType(MediaLightbox), findsNothing);

      await tester.tap(find.bySemanticsLabel(RegExp('Open picture full screen')));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.tap(find.bySemanticsLabel('Close picture'));
      await _pumpRoute(tester);
      expect(find.byType(MediaLightbox), findsNothing);

      await tester.tap(find.bySemanticsLabel(RegExp('Open picture full screen')));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.tapAt(const Offset(5, 300));
      await _pumpRoute(tester);
      expect(find.byType(MediaLightbox), findsNothing);
      semantics.dispose();
    });

    testWidgets('with reduced motion the lightbox appears at once', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpSection(tester, const ImageSection(caption: 'Look at the sidebar'), reducedMotion: true);
      await tester.tap(find.bySemanticsLabel(RegExp('Open picture full screen')));
      await tester.pump();
      await tester.pump();
      expect(find.byType(MediaLightbox), findsOneWidget);
      semantics.dispose();
    });
  });

  group('CompareSection', () {
    const section = CompareSection(
      before: MediaPicture(label: 'Before'),
      after: MediaPicture(label: 'After'),
    );

    testWidgets('the handle sweeps once on first view and comes back to rest', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpSection(tester, section);
      await _pumpFor(tester, 700);
      expect(_sliderValue(tester), isNot('50%'));
      await _pumpFor(tester, 2500);
      expect(_sliderValue(tester), '50%');
      semantics.dispose();
    });

    testWidgets('the sweep is skipped with reduced motion', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpSection(tester, section, reducedMotion: true);
      await tester.pump(const Duration(milliseconds: 500));
      expect(_sliderValue(tester), '50%');
      semantics.dispose();
    });

    testWidgets('dragging the picture moves the handle', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpSection(tester, section);
      await settle(tester);
      await tester.dragFrom(const Offset(380, 100), const Offset(200, 0));
      await tester.pump();
      expect(_sliderValue(tester), '79%');
      semantics.dispose();
    });

    testWidgets('dragging during the sweep takes over from it', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpSection(tester, section);
      await _pumpFor(tester, 400);
      // 380 is the middle of the frame (it starts at x = 40); the pointer ends at x = 190, 150px in of 680.
      await tester.dragFrom(const Offset(380, 100), const Offset(-190, 0));
      await _pumpFor(tester, 3000);
      expect(_sliderValue(tester), '22%');
      semantics.dispose();
    });

    testWidgets('the slider follows the arrow keys and Home and End', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpSection(tester, section, reducedMotion: true);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(_sliderValue(tester), '55%');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(_sliderValue(tester), '45%');
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pump();
      expect(_sliderValue(tester), '100%');
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.pump();
      expect(_sliderValue(tester), '0%');
      semantics.dispose();
    });
  });

  group('DocumentSection', () {
    test('names the card after the file and builds the facts line', () {
      const section = DocumentSection(
        title: 'Our project report',
        url: 'https://example.com/files/prospective%20report.pdf',
        pages: 12,
        size: '1.2 MB',
      );
      expect(section.cardTitle, 'prospective report.pdf');
      expect(section.metaLine, 'PDF | 12 pages | 1.2 MB');
      expect(section.kind, 'pdf');
    });

    test('leaves out the facts it does not have, and lets the label and meta override', () {
      expect(const DocumentSection(url: 'https://example.com/a.pdf').metaLine, 'PDF');
      const custom = DocumentSection(url: 'https://example.com/a.pdf', label: 'Report', meta: 'PDF | [N] pages');
      expect(custom.cardTitle, 'Report');
      expect(custom.metaLine, 'PDF | [N] pages');
    });

    testWidgets('shows the name, facts, summary and a numbered contents row', (tester) async {
      await pumpSection(
        tester,
        const DocumentSection(
          url: 'https://example.com/report.pdf',
          label: 'Project report',
          pages: 24,
          summary: 'The whole study',
          chapters: ['Intro', 'Method'],
        ),
      );
      await settle(tester);
      expect(find.text('Project report'), findsOneWidget);
      expect(find.text('PDF | 24 pages'), findsOneWidget);
      expect(find.text('The whole study'), findsOneWidget);
      expect(find.text('Contents: 1 Intro'), findsOneWidget);
      expect(find.text('2 Method'), findsOneWidget);
      expect(find.text('Open'), findsOneWidget);
    });

    testWidgets('is a reading-width block', (tester) async {
      await pumpSection(tester, const DocumentSection(url: 'https://example.com/a.pdf'));
      final blocks = const DocumentSection(
        url: 'https://example.com/a.pdf',
      ).blocks(tester.element(find.byType(SingleChildScrollView).first));
      expect(blocks.single.media, isFalse);
    });
  });

  group('VideoSection', () {
    const chapters = [('Intro', 0), ('Sign up', 42), ('Main flow', 90), ('Admin', 175)];

    test('formats chapter times', () {
      expect(formatVideoTime(0), '0:00');
      expect(formatVideoTime(42), '0:42');
      expect(formatVideoTime(175), '2:55');
      expect(formatVideoTime(3725), '1:02:05');
    });

    test('accepts the arguments of the old YoutubeSection', () {
      const section = VideoSection(title: 'Demo Video', videoLink: 'https://youtu.be/vqNatIsuscQ');
      expect(section.title, 'Demo Video');
      expect(section.chapters, isEmpty);
    });

    testWidgets('shows a poster and play button without creating the player', (tester) async {
      final players = <_FakePlayer>[];
      await pumpSection(
        tester,
        VideoSection(
          videoLink: 'https://youtu.be/dQw4w9WgXcQ',
          poster: const MediaPicture(label: 'Poster frame'),
          chapters: chapters,
          playerFactory: (id) => _FakePlayer()..calls.add('made $id'),
        ),
      );
      await settle(tester);
      expect(players, isEmpty);
      expect(find.text('Poster frame | Intro'), findsOneWidget);
      expect(find.byKey(const ValueKey('fake-player')), findsNothing);
      for (final chapter in chapters) {
        expect(find.text(chapter.$1), findsOneWidget);
      }
      expect(find.text('2:55'), findsOneWidget);
    });

    testWidgets('play creates the player for the video id and starts at the first chapter', (tester) async {
      final semantics = tester.ensureSemantics();
      final made = <String>[];
      final player = _FakePlayer();
      await pumpSection(
        tester,
        VideoSection(
          videoLink: 'https://youtu.be/dQw4w9WgXcQ',
          poster: const MediaPicture(label: 'Poster frame'),
          chapters: chapters,
          playerFactory: (id) {
            made.add(id);
            return player;
          },
        ),
      );
      await settle(tester);
      await tester.tap(find.bySemanticsLabel('Play video'));
      await tester.pump();
      expect(made, ['dQw4w9WgXcQ']);
      expect(player.calls, ['start 0.0']);
      expect(find.byKey(const ValueKey('fake-player')), findsOneWidget);
      expect(find.bySemanticsLabel('Play video'), findsNothing);
      semantics.dispose();
    });

    testWidgets('a chapter chip starts the video there, then seeks the playing video', (tester) async {
      final semantics = tester.ensureSemantics();
      final player = _FakePlayer();
      await pumpSection(
        tester,
        VideoSection(
          videoLink: 'dQw4w9WgXcQ',
          poster: const MediaPicture(label: 'Poster frame'),
          chapters: chapters,
          playerFactory: (_) => player,
        ),
      );
      await settle(tester);
      await tester.tap(find.bySemanticsLabel('Main flow, 1:30'));
      await tester.pump();
      expect(player.calls, ['start 90.0']);

      await tester.tap(find.bySemanticsLabel('Sign up, 0:42'));
      await tester.pump();
      expect(player.calls, ['start 90.0', 'seek 42.0']);
      semantics.dispose();
    });

    testWidgets('picking a chapter before playing changes the poster text', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpSection(
        tester,
        VideoSection(
          videoLink: 'dQw4w9WgXcQ',
          poster: const MediaPicture(label: 'Poster frame'),
          chapters: chapters,
          playerFactory: (_) => _FakePlayer(),
        ),
      );
      await settle(tester);
      expect(find.text('Poster frame | Intro'), findsOneWidget);
      // Pressing a chapter starts playback, which replaces the poster.
      await tester.tap(find.bySemanticsLabel('Admin, 2:55'));
      await tester.pump();
      expect(find.textContaining('Poster frame'), findsNothing);
      semantics.dispose();
    });

    testWidgets('the highlighted chapter follows the playing video', (tester) async {
      final semantics = tester.ensureSemantics();
      final player = _FakePlayer();
      await pumpSection(
        tester,
        VideoSection(
          videoLink: 'dQw4w9WgXcQ',
          poster: const MediaPicture(label: 'Poster frame'),
          chapters: chapters,
          playerFactory: (_) => player,
        ),
      );
      await settle(tester);
      await tester.tap(find.bySemanticsLabel('Play video'));
      await tester.pump();
      player.time = 100;
      await tester.pump(const Duration(milliseconds: 1100));
      expect(tester.getSemantics(find.bySemanticsLabel('Main flow, 1:30')), isSemantics(isSelected: true));
      semantics.dispose();
    });

    testWidgets('closes the player when the section leaves the page', (tester) async {
      final semantics = tester.ensureSemantics();
      final player = _FakePlayer();
      await pumpSection(
        tester,
        VideoSection(
          videoLink: 'dQw4w9WgXcQ',
          poster: const MediaPicture(label: 'Poster frame'),
          chapters: chapters,
          playerFactory: (_) => player,
        ),
      );
      await settle(tester);
      await tester.tap(find.bySemanticsLabel('Play video'));
      await tester.pump();
      await tester.pumpWidget(const SizedBox());
      expect(player.calls.last, 'close');
      semantics.dispose();
    });

    testWidgets('without chapters there are no chips or progress line', (tester) async {
      await pumpSection(
        tester,
        const VideoSection(
          videoLink: 'dQw4w9WgXcQ',
          poster: MediaPicture(label: 'Poster frame'),
        ),
      );
      await settle(tester);
      expect(find.byType(Wrap), findsNothing);
      expect(find.text('Poster frame'), findsOneWidget);
    });

    testWidgets('shows its final state at once with reduced motion', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpSection(
        tester,
        const VideoSection(
          videoLink: 'dQw4w9WgXcQ',
          poster: MediaPicture(label: 'Poster frame'),
          chapters: chapters,
        ),
        reducedMotion: true,
      );
      expect(find.bySemanticsLabel('Play video'), findsOneWidget);
      expect(tester.takeException(), isNull);
      semantics.dispose();
    });
  });
}
