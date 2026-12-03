import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:portfolio_website/sections/project_section.dart';
import 'package:portfolio_website/sections/section_sample.dart';
import 'package:portfolio_website/theme/app_text.dart';
import 'package:visibility_detector/visibility_detector.dart';

/// Shows [section] the way the project page does: its blocks in a column of
/// [width] (680 is the reading column, 1072 the full column), in [palette].
///
/// Entrances start when a block is visible, so tests pump a little after this
/// (`await tester.pump(const Duration(seconds: 3))`) to let them finish.
Future<void> pumpSection(
  WidgetTester tester,
  ProjectSection section, {
  double width = 680,
  ProjectPalette palette = ProjectPalette.fallback,
  bool reducedMotion = false,
  double height = 1400,
}) async {
  VisibilityDetectorController.instance.updateInterval = Duration.zero;
  tester.view.physicalSize = Size(width + 80, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(size: Size(width + 80, height), disableAnimations: reducedMotion),
        child: Scaffold(
          backgroundColor: const Color(0xFFFAF9F6),
          body: DefaultTextStyle(
            style: AppText.body(16),
            child: ProjectColors(
              palette: palette,
              child: SingleChildScrollView(
                child: Center(
                  child: SizedBox(
                    width: width,
                    child: Builder(
                      builder: (context) => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [for (final block in section.blocks(context)) block.child],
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
}

/// Lets entrances, springs and count-ups finish.
Future<void> settle(WidgetTester tester) => tester.pump(const Duration(seconds: 4));

/// Builds every sample at the reading column and at the full column width and
/// fails on any layout exception (overflow, unbounded constraints).
void expectSamplesLayOut(List<SectionSample> Function() samples) {
  for (final sample in samples()) {
    for (final width in const [680.0, 1072.0]) {
      testWidgets('${sample.className} (${sample.name}) lays out at ${width.toInt()}px', (tester) async {
        await pumpSection(tester, sample.section, width: width, palette: sample.palette);
        await settle(tester);
        expect(tester.takeException(), isNull);
        expect(sample.section.blocks(tester.element(find.byType(Scaffold))), isNotEmpty);
      });
    }
  }
}
