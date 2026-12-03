import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:portfolio_website/all_projects.dart';
import 'package:portfolio_website/pages/project/project_hero.dart' show splitTitle;
import 'package:portfolio_website/pages/project/project_page.dart';
import 'package:visibility_detector/visibility_detector.dart';

/// The asset paths named in the Dart sources of the projects.
final RegExp _assetPath = RegExp(r"""['"](lib/(?:assets|pages/projects)/[^'"$]+)['"]""");

/// Asset entries of pubspec.yaml: directories (ending in /) or single files.
Set<String> _declaredAssets() {
  final lines = File('pubspec.yaml').readAsLinesSync();
  final start = lines.indexWhere((line) => line.trim() == 'assets:');
  final entries = <String>{};
  for (final line in lines.skip(start + 1)) {
    final trimmed = line.trim();
    if (!trimmed.startsWith('- ')) {
      if (trimmed.isEmpty || trimmed.startsWith('#')) continue;
      break;
    }
    entries.add(trimmed.substring(2).trim());
  }
  return entries;
}

List<File> _projectSources() => [
  File('lib/all_projects.dart'),
  if (Directory('lib/content').existsSync())
    ...Directory('lib/content').listSync().whereType<File>().where((f) => f.path.endsWith('.dart')),
];

void main() {
  setUp(() => VisibilityDetectorController.instance.updateInterval = Duration.zero);

  group('project sources', () {
    test('every asset a project names exists and is declared in pubspec.yaml', () {
      final declared = _declaredAssets();
      final problems = <String>[];
      for (final file in _projectSources()) {
        for (final match in _assetPath.allMatches(file.readAsStringSync())) {
          final path = match.group(1)!;
          // A directory prefix that content files join with a file name.
          final isDirectory = path.endsWith('/') || !path.split('/').last.contains('.');
          final directory = isDirectory
              ? '${path.replaceFirst(RegExp(r'/$'), '')}/'
              : '${path.substring(0, path.lastIndexOf('/'))}/';
          if (isDirectory ? !Directory(directory).existsSync() : !File(path).existsSync()) {
            problems.add('${file.path}: $path does not exist');
          }
          if (!declared.contains(path) && !declared.contains(directory)) {
            problems.add('${file.path}: $path is not in a directory declared in pubspec.yaml');
          }
        }
      }
      expect(problems, isEmpty);
    });

    test('every project has sections or a description, and its first section has a heading', () {
      for (final project in projects) {
        final sections = project.sections;
        if (sections.isEmpty) {
          expect(project.briefDescription, isNotEmpty, reason: '${project.title}: nothing to show on its page');
          continue;
        }
        expect(sections.first.title, isNotEmpty, reason: '${project.title}: the first section needs a heading');
      }
    });

    test('no project text keeps HTML leftovers', () {
      final leftovers = RegExp(r'<(?:br|p|b|i|li|ul|ol|div|img|h[1-6])\b|&(?:amp|nbsp|lt|gt|quot);');
      final problems = <String>[];
      for (final file in _projectSources()) {
        final text = file.readAsStringSync();
        if (leftovers.hasMatch(text)) problems.add(file.path);
      }
      expect(problems, isEmpty);
    });

    test('the banner of every project exists', () {
      for (final project in projects) {
        expect(File(project.image).existsSync(), isTrue, reason: project.title);
      }
    });
  });

  group('project pages', () {
    for (final project in projects) {
      testWidgets('${project.displayName} scrolls from top to bottom without errors', (tester) async {
        tester.view.physicalSize = const Size(1440, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(MaterialApp(home: ProjectPage(project: project)));
        await tester.pump(const Duration(milliseconds: 200));

        final scrollable = tester.state<ScrollableState>(find.byType(Scrollable).first);
        final max = scrollable.position.maxScrollExtent;
        for (var step = 1; step <= 12; step++) {
          scrollable.position.jumpTo(max * step / 12);
          await tester.pump(const Duration(milliseconds: 150));
        }
        await tester.pump(const Duration(seconds: 2));

        expect(tester.takeException(), isNull);
        expect(find.text(splitTitle(project.displayName).first), findsWidgets);
      });
    }
  });
}
