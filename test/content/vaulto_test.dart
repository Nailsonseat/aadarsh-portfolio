import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_website/content/vaulto.dart';
import 'package:portfolio_website/sections/eng/stack_section.dart';
import 'package:portfolio_website/sections/media/device_section.dart';
import 'package:portfolio_website/sections/media/image_section.dart';
import 'package:portfolio_website/sections/project_section.dart';
import 'package:portfolio_website/sections/text_markup.dart';
import 'package:portfolio_website/sections/text_section.dart';

import '../sections/section_harness.dart';

/// The titles the old page had, in order (the "Under Construction" placeholders are gone).
const _titles = ['Description', 'Tech Stack', 'Security', 'Workflow'];

/// A few sentences of each old HTML file that must still be on the page.
const _sentences = <String, List<String>>{
  'description.html': ['The inspiration for this mobile application was a really personal one'],
  'techstack.html': ['Bloc is a state management library for Flutter', 'Firebase is a platform developed by Google'],
  'security.html': [
    'Below are the some of the prominent algorithms used in the app.',
    'The Blowfish algorithm - it is a symmetric key block cipher',
    'Flutter Secure Storage - It is a Flutter plugin',
  ],
  'workflow.html': [
    'Registration workflow',
    'Here is a handy flowchart, that explain what happens when you login to Vaulto.',
  ],
};

/// The markup strings of a text section.
Iterable<String> _markup(ProjectSection section) sync* {
  if (section is! TextSection) return;
  Iterable<String> items(List<ListItem> list) sync* {
    for (final item in list) {
      yield item.markup;
      yield* items(item.children);
    }
  }

  for (final block in section.content) {
    switch (block) {
      case Para(:final markup):
        yield markup;
      case SubHeading(:final text):
        yield text;
      case Bullets(items: final list):
        yield* items(list);
      case Numbered(items: final list):
        yield* items(list);
    }
  }
}

/// The asset paths a section points at.
Iterable<String> _assets(ProjectSection section) sync* {
  if (section is ImageSection && section.asset != null) yield section.asset!;
  if (section is StackSection) {
    for (final item in section.items) {
      if (item.asset != null) yield item.asset!;
    }
  }
  if (section is DeviceSection) {
    for (final screen in section.screens) {
      if (screen.asset != null) yield screen.asset!;
    }
    if (section.screenshot != null) yield section.screenshot!;
  }
}

/// Every Text on screen, as one string.
String _allText(WidgetTester tester) => [
  for (final text in tester.widgetList<Text>(find.byType(Text))) text.data ?? text.textSpan?.toPlainText() ?? '',
].join('\n');

void main() {
  final sections = vaultoSections();

  test('has the sections of the old page, in order, without placeholders', () {
    expect([
      for (final section in sections)
        if (section.title.isNotEmpty) section.title,
    ], _titles);
    expect(sections.any((section) => section.title.contains('Under Construction')), isFalse);
  });

  test('no HTML or markup is left in the text', () {
    for (final section in sections) {
      for (final markup in _markup(section)) {
        final text = plainText(markup);
        expect(text, isNot(matches(RegExp(r'<\/?[a-z]|&[a-z]+;|\*\*|\]\('))), reason: markup);
      }
    }
  });

  test('every picture and logo exists and sits in an asset folder of pubspec.yaml', () {
    final declared = [
      for (final line in File('pubspec.yaml').readAsLinesSync())
        if (line.trim().startsWith('- lib/')) line.trim().substring(2),
    ];
    final paths = {for (final section in sections) ..._assets(section)};
    expect(paths, isNotEmpty);
    for (final path in paths) {
      expect(File(path).existsSync(), isTrue, reason: path);
      expect(
        declared.any((entry) => path == entry || (entry.endsWith('/') && path.startsWith(entry))),
        isTrue,
        reason: '$path is not in an asset folder of pubspec.yaml',
      );
    }
  });

  test('every asset path written in the content file exists', () {
    final source = File('lib/content/vaulto.dart').readAsStringSync();
    final literals = RegExp(r"'(lib/(?:assets|pages/projects)[^']*)'").allMatches(source);
    expect(literals, isNotEmpty);
    for (final match in literals) {
      final path = match.group(1)!;
      expect(FileSystemEntity.typeSync(path), isNot(FileSystemEntityType.notFound), reason: path);
    }
  });

  for (final width in const [1072.0, 680.0]) {
    testWidgets('every section lays out at ${width.toInt()}px', (tester) async {
      for (final section in sections) {
        await pumpSection(tester, section, width: width, height: 2400);
        await settle(tester);
        expect(tester.takeException(), isNull, reason: '${section.runtimeType} "${section.title}"');
        expect(section.blocks(tester.element(find.byType(Column).first)), isNotEmpty);
      }
    });
  }

  testWidgets('keeps the distinctive sentences of the old pages', (tester) async {
    final shown = StringBuffer();
    for (final section in sections) {
      await pumpSection(tester, section, width: 1072, height: 2400);
      await settle(tester);
      shown.writeln(_allText(tester));
    }
    final text = shown.toString();
    for (final MapEntry(key: file, value: sentences) in _sentences.entries) {
      for (final sentence in sentences) {
        expect(text, contains(sentence), reason: '$file: $sentence');
      }
    }
  });
}
