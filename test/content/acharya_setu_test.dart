import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_website/content/acharya_setu.dart';
import 'package:portfolio_website/sections/eng/stack_section.dart';
import 'package:portfolio_website/sections/media/device_section.dart';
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

void main() {
  final sections = acharyaSetuSections();

  test('has the same titled sections as before, in order', () {
    expect(sections.map((s) => s.title).where((t) => t.isNotEmpty), [
      'Description',
      'Techstack',
      'Features',
      'Progress',
    ]);
  });

  test('has no placeholder or HTML left', () {
    final source = File('lib/content/acharya_setu.dart').readAsStringSync();
    expect(source, isNot(contains('Under Construction')));
    expect(source, isNot(contains('HtmlSection')));
    expect(source, isNot(contains('&amp;')));
  });

  test('every picture exists on disk', () {
    final paths = <String>{
      for (final section in sections) ...[
        if (section is ImageSection && section.asset != null) section.asset!,
        if (section is DeviceSection) ...[
          for (final s in section.screens)
            if (s.asset != null) s.asset!,
        ],
        if (section is StackSection) ...[
          for (final i in section.items)
            if (i.asset != null) i.asset!,
        ],
      ],
    };
    expect(paths, hasLength(greaterThan(20)));
    for (final path in paths) {
      expect(File(path).existsSync(), isTrue, reason: path);
    }
    // The literals in the source exist too.
    final source = File('lib/content/acharya_setu.dart').readAsStringSync();
    for (final match in RegExp("'(lib/(?:assets|pages/projects)[^'\$]*)'").allMatches(source)) {
      expect(
        Directory(match.group(1)!).existsSync() || File(match.group(1)!).existsSync(),
        isTrue,
        reason: match.group(1),
      );
    }
  });

  for (final width in const [1072.0, 680.0]) {
    testWidgets('lays out at ${width.toInt()}px and shows the write-up', (tester) async {
      await pumpSection(tester, _Page(sections), width: width, height: 9000);
      await settle(tester);
      expect(tester.takeException(), isNull);

      for (final text in const [
        'My most ambitious project ever.',
        'Randomized question sets for a group of students',
        'is a web hosting service that allows you to deploy web apps quickly and securely',
        'Therefore Context Generation aims to introduce context to the question',
        'Hence the questions can also be segmented into easy to digest smaller parts.',
        "I have wrapped the otp boxes in a 'Wrap' widget.",
        'EmailJs api is used to send email to send OTP',
        'So it is just for show for now.',
      ]) {
        expect(find.textContaining(text), findsWidgets, reason: text);
      }
      expect(find.text('The App is currently hosted : here'), findsOneWidget);
    });
  }
}
