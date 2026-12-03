import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_website/sections/media/audio_section.dart';
import 'package:portfolio_website/sections/media/compare_section.dart';
import 'package:portfolio_website/sections/media/device_section.dart';
import 'package:portfolio_website/sections/media/document_section.dart';
import 'package:portfolio_website/sections/media/embed_section.dart';
import 'package:portfolio_website/sections/media/gallery_section.dart';
import 'package:portfolio_website/sections/media/image_section.dart';
import 'package:portfolio_website/sections/media/loop_section.dart';
import 'package:portfolio_website/sections/media/media_picture.dart';
import 'package:portfolio_website/sections/media/media_nav_button.dart';
import 'package:portfolio_website/sections/media/mosaic_section.dart';
import 'package:portfolio_website/sections/media/slides_section.dart';
import 'package:portfolio_website/sections/media/video_section.dart';
import 'package:portfolio_website/sections/project_section.dart';

import 'section_harness.dart';

const _foss = 'lib/assets/images/project_images/foss_overflow';

/// A pump that lets entrances finish, including delayed ones.
Future<void> finish(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  await tester.pump(const Duration(seconds: 2));
  await tester.pump(const Duration(seconds: 2));
}

/// Real asset decoding only moves while the test lets real time pass: gives it
/// 50ms at a time (and the widgets 16ms of frame time) until [done].
Future<void> until(WidgetTester tester, bool Function() done, {int tries = 60}) async {
  for (var i = 0; i < tries && !done(); i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump(const Duration(milliseconds: 16));
  }
}

Finder _phone({required bool hero}) => find.byWidgetPredicate(
  (widget) =>
      widget is Container &&
      widget.constraints ==
          (hero ? BoxConstraints.tightFor(width: 144, height: 296) : BoxConstraints.tightFor(width: 130, height: 268)),
);

/// Every phone frame, left to right (they are all 130 or 144 wide).
List<Rect> _phoneRects(WidgetTester tester) {
  final frames = find.byWidgetPredicate(
    (widget) =>
        widget is Container &&
        widget.constraints != null &&
        widget.constraints!.hasTightWidth &&
        widget.constraints!.minWidth >= 130 &&
        widget.constraints!.minWidth <= 144 &&
        widget.constraints!.minHeight >= 268,
  );
  final rects = [for (final element in frames.evaluate()) tester.getRect(find.byWidget(element.widget))];
  // Reading order: rows top to bottom (the tilted phones sit a few pixels apart), then left to right.
  rects.sort((a, b) {
    final rowA = (a.center.dy / 100).round(), rowB = (b.center.dy / 100).round();
    return rowA != rowB ? rowA.compareTo(rowB) : a.center.dx.compareTo(b.center.dx);
  });
  return rects;
}

double _opacityOf(WidgetTester tester, Finder inside) =>
    tester.widget<Opacity>(find.ancestor(of: inside, matching: find.byType(Opacity)).first).opacity;

const _longWord =
    'Supercalifragilisticexpialidocious_Supercalifragilisticexpialidocious_Supercalifragilisticexpialidocious';
const _longText =
    'A deliberately long sentence that keeps going so it has to wrap over many lines in the narrowest column the '
    'project page ever gives a section, and then some more, to be sure it does.';

void main() {
  group('SlidesSection', () {
    testWidgets('the filmstrip shows colours and pictures, not the slide labels', (tester) async {
      await pumpSection(
        tester,
        const SlidesSection(
          slides: [
            MediaPicture(label: 'Alpha slide'),
            MediaPicture(label: 'Beta slide'),
            MediaPicture(label: 'Gamma slide'),
          ],
        ),
      );
      await settle(tester);
      // The label is the first slide's placeholder; the thumbnails (one per slide) carry none.
      expect(find.text('Alpha slide'), findsOneWidget);
      expect(find.text('Beta slide'), findsNothing);
      expect(find.text('Gamma slide'), findsNothing);
      expect(find.byType(MediaThumb), findsNWidgets(3));
    });
  });

  group('DocumentSection', () {
    testWidgets('chapter chips are as wide as their text, not the whole row', (tester) async {
      await pumpSection(
        tester,
        const DocumentSection(url: 'https://example.com/report.pdf', chapters: ['Intro', 'Method', 'Results']),
      );
      await settle(tester);
      for (final text in ['Contents: 1 Intro', '2 Method', '3 Results']) {
        final chip = find.ancestor(of: find.text(text), matching: find.byType(Container)).first;
        expect(tester.getSize(chip).width, lessThan(400), reason: text);
      }
      // Three chips side by side in one line.
      final tops = [
        for (final text in ['Contents: 1 Intro', '2 Method', '3 Results']) tester.getTopLeft(find.text(text)).dy,
      ];
      expect(tops.toSet(), hasLength(1));
    });
  });

  group('GallerySection', () {
    const images = [MediaPicture(label: 'one'), MediaPicture(label: 'two'), MediaPicture(label: 'three')];

    for (final width in [320.0, 680.0, 1072.0]) {
      testWidgets('an image is 82% of the strip at ${width.toInt()}px', (tester) async {
        await pumpSection(tester, const GallerySection(images: images), width: width);
        await settle(tester);
        expect(tester.getSize(find.byType(Hero).first).width, closeTo(width * .82, 1));
        // The next one peeks in from the right.
        expect(
          tester.getTopLeft(find.byType(Hero).at(1)).dx,
          lessThan(tester.getTopLeft(find.byType(Hero).first).dx + width),
        );
      });
    }

    testWidgets('one image fills the same 82% and lays out', (tester) async {
      await pumpSection(tester, const GallerySection(images: [MediaPicture(label: 'only')]), width: 320);
      await settle(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('only'), findsOneWidget);
    });
  });

  group('DeviceSection.phone', () {
    const four = [
      DeviceScreen(label: 'Student entry form', caption: 'Student Entry'),
      DeviceScreen(label: 'Role picker', caption: 'Multi Choice Roles'),
      DeviceScreen(label: 'Year picker', caption: 'Graduation Year'),
      DeviceScreen(label: 'Student list', caption: 'View Students'),
    ];

    for (final width in [320.0, 680.0, 1072.0]) {
      for (final count in [1, 2, 3, 4]) {
        testWidgets('$count phone(s) lay out at ${width.toInt()}px, centred', (tester) async {
          await pumpSection(tester, DeviceSection.phone(screens: four.sublist(0, count)), width: width);
          await finish(tester);
          expect(tester.takeException(), isNull);
          final rects = _phoneRects(tester);
          expect(rects, hasLength(count));
          // Every phone is inside the column, and a row of them is centred in it (the phones tilt, so
          // compare their centres, which a rotation leaves where they are).
          final center = (width + 80) / 2;
          for (final rect in rects) {
            expect(rect.center.dx, inInclusiveRange(center - width / 2, center + width / 2));
          }
          final topRow = rects.where((r) => (r.center.dy - rects.first.center.dy).abs() < 60).toList();
          final mean = topRow.map((r) => r.center.dx).reduce((a, b) => a + b) / topRow.length;
          expect(mean, closeTo(center, 3));
        });
      }
    }

    testWidgets('a single phone is centred and drawn 1.6 times larger in a wide column', (tester) async {
      await pumpSection(
        tester,
        const DeviceSection.phone(
          screens: [DeviceScreen(label: 'Home', caption: 'Home')],
        ),
        width: 1072,
      );
      await finish(tester);
      final rect = tester.getRect(_phone(hero: true));
      expect(rect.width, closeTo(144 * 1.6, 1));
      expect(rect.height, closeTo(296 * 1.6, 1));
      expect(rect.center.dx, closeTo((1072 + 80) / 2, 1));
    });

    testWidgets('phones never grow past 1.6 times, however wide the column', (tester) async {
      await pumpSection(
        tester,
        const DeviceSection.phone(
          screens: [
            DeviceScreen(label: 'a'),
            DeviceScreen(label: 'b'),
            DeviceScreen(label: 'c'),
          ],
        ),
        width: 1072,
      );
      await finish(tester);
      expect(tester.getRect(_phone(hero: true)).width, closeTo(144 * 1.6, 1));
    });

    testWidgets('four phones make one row at 1072 and 680, two rows of two at 320', (tester) async {
      int rows(List<Rect> rects) => rects.map((r) => (r.center.dy / 100).round()).toSet().length;

      await pumpSection(tester, const DeviceSection.phone(screens: four), width: 1072);
      await finish(tester);
      expect(rows(_phoneRects(tester)), 1);

      await pumpSection(tester, const DeviceSection.phone(screens: four), width: 680);
      await finish(tester);
      expect(rows(_phoneRects(tester)), 1);

      await pumpSection(tester, const DeviceSection.phone(screens: four), width: 320);
      await finish(tester);
      final rects = _phoneRects(tester);
      expect(rows(rects), 2);
      // Two and two, and the phones are not shrunk below 0.8 of their size to fit.
      expect(rects.take(2).map((r) => (r.center.dy / 100).round()).toSet(), hasLength(1));
      expect(rects.last.width, greaterThanOrEqualTo(130 * .8));
    });

    testWidgets('three phones wrap into two and one in a narrow column, the lone phone centred', (tester) async {
      await pumpSection(tester, DeviceSection.phone(screens: four.sublist(0, 3)), width: 320);
      await finish(tester);
      final rects = _phoneRects(tester);
      expect(rects, hasLength(3));
      expect(rects.last.center.dy, greaterThan(rects.first.center.dy + 200));
      expect(rects.last.center.dx, closeTo((320 + 80) / 2, 1));
    });

    testWidgets('a caption sits under its phone, centred on it, in quiet mono', (tester) async {
      await pumpSection(tester, const DeviceSection.phone(screens: four), width: 1072);
      await finish(tester);
      final rects = _phoneRects(tester);
      final captions = ['Student Entry', 'Multi Choice Roles', 'Graduation Year', 'View Students'];
      for (final (i, text) in captions.indexed) {
        final caption = tester.getRect(find.text(text));
        expect(caption.top, greaterThan(rects[i].bottom - 6), reason: '$text is under its phone');
        expect(caption.center.dx, closeTo(rects[i].center.dx, 14), reason: '$text is under its phone');
        final style = tester.widget<Text>(find.text(text)).style!;
        expect(style.fontSize, 12);
        expect(style.fontFamily, contains('DMMono'));
      }
    });

    testWidgets('without a caption nothing is written (the label is not drawn either)', (tester) async {
      await pumpSection(
        tester,
        const DeviceSection.phone(screens: [DeviceScreen(label: 'Login', asset: null)]),
        width: 680,
      );
      await finish(tester);
      // The label only shows as the placeholder inside the phone.
      expect(find.text('Login'), findsOneWidget);
      final rect = tester.getRect(_phone(hero: true));
      expect(tester.getRect(find.text('Login')).top, lessThan(rect.bottom));
    });

    testWidgets('showLabels writes the label of screens that have no caption of their own', (tester) async {
      await pumpSection(
        tester,
        const DeviceSection.phone(
          screens: [
            DeviceScreen(label: 'Login'),
            DeviceScreen(label: 'Home', caption: 'Start page'),
          ],
          showLabels: true,
        ),
      );
      await finish(tester);
      // 'Login' is the placeholder and the caption; 'Home' is only the placeholder.
      expect(find.text('Login'), findsNWidgets(2));
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Start page'), findsOneWidget);
    });

    testWidgets('a long caption wraps inside the width of its phone', (tester) async {
      await pumpSection(
        tester,
        const DeviceSection.phone(
          screens: [
            DeviceScreen(label: 'a', caption: 'Graduation Year Picker with a dialog in front of the form'),
            DeviceScreen(label: 'b', caption: _longWord),
          ],
        ),
        width: 320,
      );
      await finish(tester);
      expect(tester.takeException(), isNull);
      final caption = tester.getRect(find.text('Graduation Year Picker with a dialog in front of the form'));
      expect(caption.width, lessThanOrEqualTo(130 + .5));
      expect(caption.height, greaterThan(20), reason: 'wrapped onto several lines');
    });

    testWidgets('captions keep their type size while the phones scale', (tester) async {
      for (final width in [320.0, 1072.0]) {
        await pumpSection(
          tester,
          const DeviceSection.phone(
            screens: [
              DeviceScreen(label: 'a', caption: 'Old'),
              DeviceScreen(label: 'b', caption: 'New'),
            ],
          ),
          width: width,
        );
        await finish(tester);
        expect(tester.getRect(find.text('Old')).height, lessThan(24), reason: 'one line at $width');
        expect(tester.widget<Text>(find.text('Old')).style!.fontSize, 12);
      }
    });

    testWidgets('captions and phones are in the semantics tree, and with reduced motion at once', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSection(tester, DeviceSection.phone(screens: four.sublist(0, 2)), reducedMotion: true);
      expect(find.bySemanticsLabel('Phone screen: Student entry form'), findsOneWidget);
      expect(find.bySemanticsLabel('Student Entry'), findsOneWidget);
      expect(_opacityOf(tester, _phone(hero: false).first), 1);
      handle.dispose();
    });

    testWidgets('an even number fans out evenly: both phones the same size, tilted apart', (tester) async {
      await pumpSection(tester, DeviceSection.phone(screens: four.sublist(0, 2)), width: 680);
      await finish(tester);
      expect(_phone(hero: false), findsNWidgets(2));
      expect(_phone(hero: true), findsNothing);
      final rects = _phoneRects(tester);
      expect(rects.first.center.dy, closeTo(rects.last.center.dy, 1));
    });

    group('screenshots', () {
      const screen = DeviceScreen(label: 'Student entry', asset: '$_foss/student_entry.png');

      testWidgets('the phones wait for their screenshots, then rise with them in place', (tester) async {
        await pumpSection(tester, const DeviceSection.phone(screens: [screen]));
        await tester.pump(const Duration(milliseconds: 500));
        expect(_opacityOf(tester, _phone(hero: true)), 0, reason: 'still decoding');
        await until(tester, () => _opacityOf(tester, _phone(hero: true)) > 0);
        expect(_opacityOf(tester, _phone(hero: true)), greaterThan(0), reason: 'decoded, so it rises');
        await finish(tester);
        expect(find.byType(Image), findsOneWidget);
        final image = tester.widget<Image>(find.byType(Image));
        // Decoded at 720px wide at most, not at the screenshot's 900 to 1100.
        expect(image.image, isA<ResizeImage>());
        expect((image.image as ResizeImage).width, 720);
        expect(image.fit, BoxFit.cover);
        expect(image.alignment, Alignment.topCenter);
      });

      testWidgets('a screenshot that never arrives does not keep the phone hidden', (tester) async {
        await pumpSection(
          tester,
          const DeviceSection.phone(
            screens: [DeviceScreen(label: 'Missing', asset: 'lib/assets/images/missing.png')],
          ),
        );
        await tester.pump(const Duration(milliseconds: 1500));
        expect(_opacityOf(tester, _phone(hero: true)), 0);
        await finish(tester);
        expect(_opacityOf(tester, _phone(hero: true)), 1);
        expect(tester.takeException(), isNull);
      });

      testWidgets('nothing is loaded until the section is on screen', (tester) async {
        await pumpSection(tester, const _Below(DeviceSection.phone(screens: [screen])));
        await tester.pump(const Duration(seconds: 3));
        expect(find.byType(Image), findsNothing);
      });
    });
  });

  group('DeviceSection.browser', () {
    testWidgets('writes its caption under the window, centred', (tester) async {
      await pumpSection(
        tester,
        const DeviceSection.browser(url: 'trance.example.com', screenshotCaption: 'The admin page'),
      );
      await finish(tester);
      final window = tester.getRect(find.byType(BrowserFrame));
      final caption = tester.getRect(find.text('The admin page'));
      expect(caption.top, greaterThan(window.bottom));
      expect(caption.center.dx, closeTo(window.center.dx, 1));
    });

    testWidgets('without a caption there is no extra line', (tester) async {
      await pumpSection(tester, const DeviceSection.browser(url: 'trance.example.com'));
      await finish(tester);
      expect(find.byType(Text).evaluate().map((e) => (e.widget as Text).data), isNot(contains('The admin page')));
    });
  });

  group('ImageSection', () {
    const portrait =
        'lib/assets/images/project_images/acharya_setu/Acharya_Setu_Question_Distribution.png'; // 866 x 1333
    double frameWidth(WidgetTester tester) => tester.getSize(find.byType(AspectRatio)).width;

    testWidgets('keeps the board shape (16:10, the whole column) unless natural', (tester) async {
      await pumpSection(tester, const ImageSection(asset: portrait, caption: 'A tall diagram'), width: 680);
      await finish(tester);
      expect(frameWidth(tester), 680);
    });

    testWidgets('natural: a portrait picture gets a narrower frame, centred, caption included', (tester) async {
      await pumpSection(
        tester,
        const ImageSection(asset: portrait, caption: 'A tall diagram', figure: 3, natural: true),
        width: 1072,
      );
      await until(tester, () => frameWidth(tester) < 1000);
      await finish(tester);
      expect(frameWidth(tester), closeTo(720 * 866 / 1333, 1));
      expect(tester.getCenter(find.byType(AspectRatio)).dx, closeTo((1072 + 80) / 2, 1));
      expect(find.text('A tall diagram'), findsOneWidget);
    });

    testWidgets('natural: maxHeight caps how tall the frame gets', (tester) async {
      await pumpSection(
        tester,
        const ImageSection(asset: portrait, caption: 'A tall diagram', natural: true, maxHeight: 400),
        width: 1072,
      );
      await until(tester, () => frameWidth(tester) < 1000);
      await finish(tester);
      expect(frameWidth(tester), closeTo(400 * 866 / 1333, 1));
      expect(tester.getSize(find.byType(AspectRatio)).height, closeTo(400, 1));
    });

    testWidgets('natural without an asset keeps the given shape', (tester) async {
      await pumpSection(tester, const ImageSection(caption: 'Soon', natural: true), width: 680);
      await finish(tester);
      expect(frameWidth(tester), 680);
    });
  });

  group('MosaicSection', () {
    const tiles = [
      MosaicTile(label: 'wide circle', columns: 2, shape: MosaicShape.circle),
      MosaicTile(label: 'wide pill', columns: 2, shape: MosaicShape.pill),
    ];

    testWidgets('a circle is a round circle in a wide cell, a pill stays as wide as the cell', (tester) async {
      await pumpSection(tester, const MosaicSection(tiles: tiles), width: 1072);
      await finish(tester);
      Size clip(String label) =>
          tester.getSize(find.ancestor(of: find.text(label), matching: find.byType(ClipRRect)).first);
      final circle = clip('wide circle');
      final pill = clip('wide pill');
      expect(circle.width, closeTo(circle.height, .5));
      expect(pill.width, greaterThan(pill.height * 1.5));
      expect(
        tester
            .widget<ClipRRect>(find.ancestor(of: find.text('wide pill'), matching: find.byType(ClipRRect)).first)
            .borderRadius,
        BorderRadius.circular(999),
      );
    });
  });

  group('VideoSection', () {
    final opened = <String>[];

    setUp(() {
      opened.clear();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/url_launcher'),
        (call) async {
          if (call.method == 'launch') opened.add((call.arguments as Map)['url'] as String);
          return call.method == 'launch' || call.method == 'canLaunch';
        },
      );
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/url_launcher'),
        null,
      );
    });

    testWidgets('a link that is not YouTube opens in a new tab instead of starting a player', (tester) async {
      await pumpSection(
        tester,
        VideoSection(
          videoLink: 'https://vimeo.com/123456789',
          playerFactory: (_) => throw StateError('a YouTube player was created for a Vimeo link'),
        ),
      );
      await finish(tester);
      await tester.tap(find.byWidgetPredicate((widget) => widget is MediaRoundButton && widget.label == 'Play video'));
      await tester.pump();
      expect(opened, ['https://vimeo.com/123456789']);
      expect(tester.takeException(), isNull);
    });
  });

  // The narrowest column is 320px, the reading column 680 and the full one 1072.
  group('every media section holds up with one item and with long text', () {
    const long = MediaPicture(label: _longText);
    final sections = <String, ProjectSection>{
      'SlidesSection (one slide)': const SlidesSection(slides: [long]),
      'SlidesSection (twelve slides)': SlidesSection(
        slides: [for (var i = 0; i < 12; i++) MediaPicture(label: 'Slide $i')],
      ),
      'DocumentSection (long words)': const DocumentSection(
        url: 'https://example.com/$_longWord.pdf',
        label: _longWord,
        summary: _longText,
        meta: _longWord,
        chapters: [_longWord, _longText, 'Short'],
      ),
      'DocumentSection (only a url)': const DocumentSection(url: 'https://example.com/report.pdf'),
      'ImageSection (long caption)': const ImageSection(caption: _longText, figure: 12, natural: true),
      'ImageSection (long word)': const ImageSection(caption: _longWord),
      'GallerySection (one image)': const GallerySection(images: [long]),
      'CompareSection (long labels)': const CompareSection(before: long, after: long),
      'VideoSection (one long chapter)': VideoSection(
        videoLink: 'dQw4w9WgXcQ',
        poster: long,
        chapters: const [(_longText, 0)],
      ),
      'VideoSection (no chapters)': const VideoSection(videoLink: 'dQw4w9WgXcQ', poster: long),
      'DeviceSection.phone (one phone, long text)': const DeviceSection.phone(
        screens: [DeviceScreen(label: _longText, caption: _longText)],
      ),
      'DeviceSection.phone (long words)': const DeviceSection.phone(
        screens: [
          DeviceScreen(label: _longWord, caption: _longWord),
          DeviceScreen(label: 'two', caption: _longWord),
          DeviceScreen(label: 'three'),
        ],
        showLabels: true,
      ),
      'DeviceSection.browser (long url and caption)': const DeviceSection.browser(
        url: 'https://$_longWord.example.com/$_longWord',
        screenshotCaption: _longText,
      ),
      'LoopSection (long label)': const LoopSection(label: _longText),
      'AudioSection (long name)': const AudioSection(name: _longText),
      'AudioSection (long word)': const AudioSection(name: _longWord),
      'MosaicSection (one tile)': const MosaicSection(tiles: [MosaicTile(label: _longText, rows: 2, columns: 2)]),
      'EmbedSection (long text)': const EmbedSection(
        provider: _longText,
        heading: _longText,
        embedUrl: 'https://example.com/embed',
        openLabel: _longWord,
      ),
    };

    for (final entry in sections.entries) {
      for (final width in [320.0, 680.0, 1072.0]) {
        testWidgets('${entry.key} at ${width.toInt()}px', (tester) async {
          await pumpSection(tester, entry.value, width: width);
          await finish(tester);
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}

/// Puts [inner] below the fold, where nothing is visible yet.
class _Below extends ProjectSection {
  const _Below(this.inner);

  final ProjectSection inner;

  @override
  String get kind => 'test';

  @override
  List<SectionBlock> blocks(BuildContext context) => [
    const SectionBlock(SizedBox(height: 3000)),
    ...inner.blocks(context),
  ];
}
