import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_website/content/kastor.dart';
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
  final sections = kastorSections();

  test('has the same titled sections as before, in order', () {
    expect(sections.map((s) => s.title).where((t) => t.isNotEmpty), ['Description']);
  });

  test('has no placeholder or HTML left', () {
    final source = File('lib/content/kastor.dart').readAsStringSync();
    expect(source, isNot(contains('Under Construction')));
    expect(source, isNot(contains('HtmlSection')));
    expect(source, isNot(contains('&amp;')));
    expect(source, isNot(contains('<br')));
  });

  test('every local path in the source exists on disk', () {
    final source = File('lib/content/kastor.dart').readAsStringSync();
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
        'Kastor - The Trivago of Games',
        'Derived from the term "beaver,"',
        'Key Features:',
        'Kastor employs sophisticated Python scripts',
        'Receive notifications when the prices of your wishlist games drop',
        'Technologies Used:',
        'Python scripts are integrated into the backend to perform web scraping',
      ]) {
        expect(find.textContaining(text), findsWidgets, reason: text);
      }
      expect(find.text('Key Features:'), findsOneWidget);
      expect(find.text('Technologies Used:'), findsOneWidget);
    });
  }
}
