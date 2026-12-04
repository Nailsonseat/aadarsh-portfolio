import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_website/all_projects.dart';
import 'package:portfolio_website/content/tarklo.dart';
import 'package:portfolio_website/sections/eng/tabs_section.dart';
import 'package:portfolio_website/sections/media/device_section.dart';
import 'package:portfolio_website/sections/media/gallery_section.dart';
import 'package:portfolio_website/sections/media/image_section.dart';
import 'package:portfolio_website/sections/project_section.dart';

import '../sections/section_harness.dart';

/// All the sections of a page as one, so the harness can lay them out together.
class _Page extends ProjectSection {
  const _Page(this.sections);

  final List<ProjectSection> sections;

  @override
  String get kind => 'page';

  @override
  List<SectionBlock> blocks(BuildContext context) => [for (final s in sections) ...s.blocks(context)];
}

/// Every picture of [sections], tabs included.
Set<String> _pictures(List<ProjectSection> sections) => {
  for (final section in sections) ...[
    if (section is ImageSection && section.asset != null) section.asset!,
    if (section is GallerySection) ...[
      for (final image in section.images)
        if (image.asset != null) image.asset!,
    ],
    if (section is DeviceSection) ...[
      if (section.screenshot != null) section.screenshot!,
      for (final screen in section.screens)
        if (screen.asset != null) screen.asset!,
    ],
    if (section is TabsSection) ...[for (final tab in section.tabs) ..._pictures(tab.sections)],
  ],
};

void main() {
  final sections = tarkloSections();

  test('tells the story from Acharya Setu to Tarklo, in order', () {
    expect(sections.map((s) => s.title).where((t) => t.isNotEmpty), [
      'Description',
      'The front door',
      'The problem',
      'Meet Zuro and Pilo',
      'Two sides of the classroom',
      'What it does',
      'How it is built',
      'Tech stack',
      'Three names, one idea',
      'From Acharya Setu to Tarklo',
      'Where it started',
      'Links',
    ]);
  });

  test('every picture exists on disk, and the old write-up is kept', () {
    final pictures = _pictures(sections);
    expect(pictures.where((p) => p.contains('/tarklo/')), hasLength(20));
    expect(pictures.where((p) => p.contains('/acharya_setu/')), isNotEmpty);
    for (final path in pictures) {
      expect(File(path).existsSync(), isTrue, reason: path);
    }
  });

  test('the project is Tarklo, at /work/Tarklo', () {
    final project = projectBySlug('Tarklo')!;
    expect(project.displayName, 'Tarklo');
    expect(project.sections, isNotEmpty);
    expect(projectBySlug('Acharya_Setu'), isNull);
  });

  for (final width in const [1072.0, 680.0]) {
    testWidgets('lays out at ${width.toInt()}px', (tester) async {
      await pumpSection(tester, _Page(sections), width: width, height: 12000);
      await settle(tester);
      expect(tester.takeException(), isNull);

      for (final text in const [
        'Tarklo is one classroom for teachers and students.',
        'Agents propose, the teacher decides.',
        'Renamed Tarklo and rebuilt around Zuro and Pilo, in four languages',
      ]) {
        expect(find.textContaining(text), findsWidgets, reason: text);
      }
    });
  }
}
