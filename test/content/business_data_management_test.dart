import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_website/content/business_data_management.dart';
import 'package:portfolio_website/sections/media/document_section.dart';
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
  final sections = businessDataManagementSections();

  test('has the same titled sections as before, in order', () {
    expect(sections.map((s) => s.title).where((t) => t.isNotEmpty), [
      'Description',
      'Proposal',
      'Interim Report',
      'Final Report',
      'Presentation',
    ]);
  });

  test('has no placeholder or HTML left', () {
    final source = File('lib/content/business_data_management.dart').readAsStringSync();
    expect(source, isNot(contains('Under Construction')));
    expect(source, isNot(contains('HtmlSection')));
    expect(source, isNot(contains('&amp;')));
    expect(source, isNot(contains('<br')));
  });

  test('every local path in the source exists on disk', () {
    final source = File('lib/content/business_data_management.dart').readAsStringSync();
    for (final match in RegExp("'(lib/(?:assets|pages/projects)[^'\$]*)'").allMatches(source)) {
      final path = match.group(1)!;
      expect(File(path).existsSync() || Directory(path).existsSync(), isTrue, reason: path);
    }
  });

  test('keeps the four documents and their links', () {
    final documents = sections.whereType<DocumentSection>().toList();
    expect(documents.map((d) => d.title), ['Proposal', 'Interim Report', 'Final Report', 'Presentation']);
    expect(documents.map((d) => d.url.split('/').last), [
      'proposal.pdf',
      'mid_report.pdf',
      'final_submission.pdf',
      'presentation.pdf',
    ]);
    expect(documents.map((d) => d.pages), [6, 9, 18, 9]);
    for (final document in documents) {
      expect(document.url, startsWith('https://raw.githubusercontent.com/Nailsonseat/Portfolio_Website/master/'));
      // The PDFs are in the repository under the same folder name.
      expect(File('lib/pages/projects/business_data_management/${document.url.split('/').last}').existsSync(), isTrue);
    }
  });

  for (final width in const [1072.0, 680.0]) {
    testWidgets('lays out at ${width.toInt()}px and shows the write-up', (tester) async {
      await pumpSection(tester, _Page(sections), width: width, height: 5000);
      await settle(tester);
      expect(tester.takeException(), isNull);

      for (final text in const [
        'BDM Capstone Project is an independent research project',
        'Kirana stores, vegetable vendors etc.',
        'provide novel/ valuable insights to the decision maker(s).',
      ]) {
        expect(find.textContaining(text), findsWidgets, reason: text);
      }
    });
  }
}
