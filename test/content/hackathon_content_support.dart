import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_website/sections/project_section.dart';

import '../sections/section_harness.dart';

/// All the blocks of a project's sections as one section, so a project can be
/// laid out in a single pump.
class AllSections extends ProjectSection {
  const AllSections(this.sections);

  final List<ProjectSection> sections;

  @override
  String get kind => 'all';

  @override
  List<SectionBlock> blocks(BuildContext context) => [for (final section in sections) ...section.blocks(context)];
}

/// The titles that make a table of contents row, in order.
List<String> tocTitles(List<ProjectSection> sections) => [
  for (final section in sections)
    if (section.title.isNotEmpty) section.title,
];

/// Lays [sections] out at the full and at the reading column width and fails on
/// any layout exception.
void expectLaysOut(List<ProjectSection> Function() sections) {
  for (final width in const [1072.0, 680.0]) {
    testWidgets('lays out at ${width.toInt()}px', (tester) async {
      await pumpSection(tester, AllSections(sections()), width: width);
      await settle(tester);
      await settle(tester);
      expect(tester.takeException(), isNull);
    });
  }
}

/// Every asset path written in the content file [path] exists on disk and
/// sits in a folder (or is a file) listed under `assets:` in pubspec.yaml.
void expectAssetsExist(String path) {
  test('every asset the content names exists and is declared in pubspec.yaml', () {
    final source = File(path).readAsStringSync();
    final assets = RegExp(
      '[\'"](lib/(?:assets|pages/projects)/[^\'"]+)[\'"]',
    ).allMatches(source).map((m) => m.group(1)!).toSet();
    expect(assets, isNotEmpty);

    final declared = [
      for (final line in File('pubspec.yaml').readAsLinesSync())
        if (RegExp(r'^\s+- (lib/\S+)\s*$').firstMatch(line) case final match?) match.group(1)!,
    ];
    for (final asset in assets) {
      expect(File(asset).existsSync(), isTrue, reason: '$asset is missing');
      final covered = declared.any(
        (entry) =>
            entry == asset ||
            (entry.endsWith('/') && asset.startsWith(entry) && !asset.substring(entry.length).contains('/')),
      );
      expect(covered, isTrue, reason: '$asset is not declared in pubspec.yaml');
    }
  });
}

/// Fails when the content still carries HTML leftovers.
void expectNoHtmlLeftovers(String path) {
  test('has no HTML leftovers', () {
    final source = File(path).readAsStringSync();
    expect(source, isNot(contains('<br')));
    expect(source, isNot(contains('</')));
    expect(source, isNot(contains('&amp;')));
    expect(source, isNot(contains('&nbsp;')));
    expect(source, isNot(contains('bodyPath')));
  });
}

/// Each of [sentences] is on screen (in one piece of text).
void expectSentences(WidgetTester tester, Iterable<String> sentences) {
  for (final sentence in sentences) {
    expect(find.textContaining(sentence), findsAtLeastNWidgets(1), reason: sentence);
  }
}
