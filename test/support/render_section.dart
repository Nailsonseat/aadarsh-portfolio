import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:portfolio_website/sections/project_section.dart';
import 'package:portfolio_website/theme/app_colors.dart';
import 'package:portfolio_website/theme/app_text.dart';
import 'package:visibility_detector/visibility_detector.dart';

/// Loads the bundled fonts, so text in a test renders in Outfit, Instrument
/// Sans and DM Mono instead of the blocky test font. Call once per test file,
/// in `setUpAll`.
Future<void> loadAppFonts() async {
  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final file in files) {
      final bytes = await File(file).readAsBytes();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
    await loader.load();
  }

  await load('Outfit', ['lib/fonts/Outfit-Variable.ttf']);
  await load('InstrumentSans', ['lib/fonts/InstrumentSans-Variable.ttf']);
  await load('DMMono', ['lib/fonts/DMMono-Regular.ttf', 'lib/fonts/DMMono-Medium.ttf']);
}

/// Draws [section] the way the project page does, in [palette] at [width]
/// pixels wide (680 is the reading column, 1072 the full column), lets its
/// entrances finish and writes a PNG to [path].
///
/// This is how to look at a section without a web build: run it from a
/// scratch test, then open the PNG. Pictures from assets load when
/// [loadImages] is true.
Future<void> renderSectionPng(
  WidgetTester tester,
  ProjectSection section, {
  required String path,
  double width = 1072,
  ProjectPalette palette = ProjectPalette.fallback,
  bool loadImages = true,
  Duration settle = const Duration(seconds: 4),
  Color background = AppColors.paper,
}) async {
  VisibilityDetectorController.instance.updateInterval = Duration.zero;
  const height = 4000.0;
  tester.view.physicalSize = Size(width + 64, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final boundary = GlobalKey();
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: MediaQuery(
        data: MediaQueryData(size: Size(width + 64, height)),
        child: Scaffold(
          backgroundColor: background,
          body: DefaultTextStyle(
            style: AppText.body(16),
            child: ProjectColors(
              palette: palette,
              child: Align(
                alignment: Alignment.topCenter,
                child: RepaintBoundary(
                  key: boundary,
                  child: ColoredBox(
                    color: background,
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: SizedBox(
                        width: width,
                        child: Builder(
                          builder: (context) {
                            final blocks = section.blocks(context);
                            return Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (section.title.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 24),
                                    child: Text(section.title, style: AppText.display(44)),
                                  ),
                                for (final (i, block) in blocks.indexed)
                                  Padding(
                                    padding: EdgeInsets.only(top: i == 0 ? 0 : block.gapBefore ?? 24),
                                    child: Align(
                                      alignment: Alignment.topLeft,
                                      child: ConstrainedBox(
                                        constraints: BoxConstraints(
                                          maxWidth: block.media ? double.infinity : kTextColumnWidth,
                                        ),
                                        child: block.child,
                                      ),
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 50));
  // Pictures load once they are visible, decode on a real thread and fade in:
  // give them a few real-time rounds, each followed by frames.
  if (loadImages) {
    for (var round = 0; round < 6; round++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 250)));
      await tester.pump(const Duration(milliseconds: 150));
    }
  }
  await tester.pump(settle);
  if (loadImages) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump(const Duration(milliseconds: 400));
  }
  await tester.runAsync(() async {
    final render = boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await render.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File(path);
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes!.buffer.asUint8List());
  });
}
