import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_website/sections/project_section.dart';

import '../sections/section_harness.dart';

/// Checks shared by the content files of a project (`lib/content/NAME.dart`).
///
/// - the sections lay out at the full column and at the reading column
/// - every asset the file names exists and sits in a folder pubspec lists
/// - no HTML is left in the strings
/// - the text of the old write-up is still there

/// The text of every `Text` the [sections] draw, whitespace collapsed.
Future<String> renderedText(WidgetTester tester, List<ProjectSection> sections, {double width = 1072}) async {
  final buffer = StringBuffer();
  for (final section in sections) {
    await pumpSection(tester, section, width: width);
    await settle(tester);
    for (final text in tester.widgetList<Text>(find.byType(Text))) {
      buffer.writeln(text.data ?? text.textSpan?.toPlainText() ?? '');
    }
  }
  return buffer.toString().replaceAll(RegExp(r'\s+'), ' ');
}

/// Pumps every section at 1072 and 680 wide and fails on any exception
/// (overflow, missing asset, unbounded constraints).
void expectSectionsLayOut(List<ProjectSection> Function() sections) {
  for (final width in const [1072.0, 680.0]) {
    testWidgets('lays out at ${width.toInt()}px', (tester) async {
      for (final section in sections()) {
        await pumpSection(tester, section, width: width);
        await settle(tester);
        expect(tester.takeException(), isNull, reason: '${section.runtimeType} "${section.title}"');
      }
    });
  }
}

/// The titles of the sections that have one: its rows in the table of
/// contents, in order.
List<String> titlesOf(List<ProjectSection> sections) => [
  for (final section in sections)
    if (section.title.isNotEmpty) section.title,
];

void expectContentFileIsClean(String file, {int minAssets = 0}) {
  final source = File(file).readAsStringSync();

  test('has no HTML left in its strings', () {
    expect(
      RegExp(
        r'</?(?:p|br|b|i|a|u|ul|ol|li|h[1-6]|div|img|strong|em|span|table|tr|td|th|body|html)\b[^>]*>',
      ).hasMatch(source),
      isFalse,
      reason: 'a tag',
    );
    expect(RegExp(r'&(?:[a-z]+|#\d+);').hasMatch(source), isFalse, reason: 'an entity');
  });

  test('names assets that exist and are declared in pubspec.yaml', () {
    final assets = {
      for (final match in RegExp(r"'(lib/(?:assets|pages/projects)/[^']+)'").allMatches(source)) match.group(1)!,
    };
    expect(assets.length, greaterThanOrEqualTo(minAssets));
    final declared = [
      for (final line in File('pubspec.yaml').readAsLinesSync())
        if (line.startsWith('    - lib/')) line.substring(6).trim(),
    ];
    for (final asset in assets) {
      expect(File(asset).existsSync(), isTrue, reason: 'missing $asset');
      final folder = asset.substring(0, asset.lastIndexOf('/') + 1);
      expect(declared.contains(folder) || declared.contains(asset), isTrue, reason: '$folder is not in pubspec assets');
    }
  });
}

/// Every sentence in [sentences] shows up in the drawn text.
void expectTextKept(List<ProjectSection> Function() sections, List<String> sentences) {
  testWidgets('keeps the text of the old write-up', (tester) async {
    final text = await renderedText(tester, sections());
    for (final sentence in sentences) {
      expect(text, contains(sentence.replaceAll(RegExp(r'\s+'), ' ')), reason: sentence);
    }
  });
}
