import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_website/content/hospital_management_utility.dart';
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
  final sections = hospitalManagementUtilitySections();

  test('has the same titled sections as before, in order', () {
    expect(sections.map((s) => s.title).where((t) => t.isNotEmpty), ['Description']);
  });

  test('has no placeholder or HTML left', () {
    final source = File('lib/content/hospital_management_utility.dart').readAsStringSync();
    expect(source, isNot(contains('Under Construction')));
    expect(source, isNot(contains('HtmlSection')));
    expect(source, isNot(contains('&amp;')));
    expect(source, isNot(contains('<br')));
  });

  test('every local path in the source exists on disk', () {
    final source = File('lib/content/hospital_management_utility.dart').readAsStringSync();
    for (final match in RegExp("'(lib/(?:assets|pages/projects)[^'\$]*)'").allMatches(source)) {
      final path = match.group(1)!;
      expect(File(path).existsSync() || Directory(path).existsSync(), isTrue, reason: path);
    }
  });

  for (final width in const [1072.0, 680.0]) {
    testWidgets('lays out at ${width.toInt()}px and shows the write-up', (tester) async {
      await pumpSection(tester, _Page(sections), width: width, height: 5000);
      await settle(tester);
      expect(tester.takeException(), isNull);

      for (final text in const [
        'The "Hospital Management Utility" is a C++ application',
        'Features:',
        'Patient Details:',
        'ensuring a 30-minute margin between appointments',
        'The application employs file handling to save patients',
        'The built-in filters streamline the process of locating patient records',
      ]) {
        expect(find.textContaining(text), findsWidgets, reason: text);
      }
      expect(find.text('Features:'), findsOneWidget);
    });
  }
}
