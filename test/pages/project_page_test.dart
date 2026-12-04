import 'package:flutter/services.dart' show MethodCall, SystemChannels;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:portfolio_website/all_projects.dart';
import 'package:portfolio_website/pages/project/project_page.dart';
import 'package:portfolio_website/pages/project/toc_panel.dart';
import 'package:portfolio_website/sections/project_section.dart' show sectionAnchor;
import 'package:visibility_detector/visibility_detector.dart';

void main() {
  setUp(() => VisibilityDetectorController.instance.updateInterval = Duration.zero);

  Future<GoRouter> pumpProject(
    WidgetTester tester,
    Project project, {
    Size size = const Size(1440, 900),
    String? section,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: project.pagePath,
      routes: [
        GoRoute(path: '/work', builder: (_, _) => const Text('work page')),
        for (final p in projects)
          GoRoute(
            path: p.pagePath,
            builder: (_, _) => p == project
                ? ProjectPage(key: ValueKey(p.slug), project: p, section: section)
                : Text('project ${p.slug}'),
          ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    // Sections load from the asset bundle, then the entrances play.
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 2));
    return router;
  }

  Future<void> openRoute(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
  }

  Project bySlug(String slug) => projects.firstWhere((p) => p.slug == slug);

  group('ProjectPage', () {
    testWidgets('shows the hero: kind, name, tagline and facts', (tester) async {
      final project = bySlug('Smart_India_Hackathon_2023');
      await pumpProject(tester, project);

      expect(find.text('Hackathon | 2023'), findsOneWidget);
      expect(find.text('Smart India'), findsOneWidget);
      expect(find.text('Hackathon 2023'), findsOneWidget);
      expect(find.text(project.tagLine), findsOneWidget);
      for (final fact in project.heroFacts) {
        expect(find.text(fact.label), findsOneWidget);
        expect(find.text(fact.value), findsOneWidget);
      }
      expect(find.text('04 / 21'), findsOneWidget);
    });

    testWidgets('the table of contents lists every titled section', (tester) async {
      final project = bySlug('Smart_India_Hackathon_2023');
      await pumpProject(tester, project);

      for (final section in project.sections.where((s) => s.title.isNotEmpty)) {
        expect(find.text(section.title), findsWidgets, reason: section.title);
      }
      expect(find.text('On this page | 1/4'), findsOneWidget);
    });

    testWidgets(
      'a project with several sections shows each title once as a heading, next to its table of contents row',
      (tester) async {
        final project = bySlug('Foss_Overflow');
        await pumpProject(tester, project);

        // The section title is the heading; the HTML's own heading of the same name is dropped.
        expect(find.text('Mentors'), findsNWidgets(2)); // table of contents row + heading
        expect(find.text('Tech Stack'), findsNWidgets(2));
      },
    );

    testWidgets('a project without sections shows its description', (tester) async {
      final project = projects.firstWhere((p) => p.sections.isEmpty);
      await pumpProject(tester, project);

      expect(find.text('Description'), findsWidgets);
      expect(find.textContaining(project.briefDescription.split('.').first), findsWidgets);
    });

    testWidgets('"All work" goes back to the Work page', (tester) async {
      final router = await pumpProject(tester, bySlug('Foss_Overflow'));

      await tester.tap(find.text('All work'));
      await openRoute(tester);

      expect(router.state.uri.path, '/work');
      expect(find.text('work page'), findsOneWidget);
    });

    testWidgets('the next card opens the next project', (tester) async {
      final first = projects.first;
      final router = await pumpProject(tester, first);

      final next = projects[1];
      await tester.ensureVisible(find.text(next.displayName));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Next project | 02 / 21'), findsOneWidget);
      await tester.tap(find.text(next.displayName));
      await openRoute(tester);

      expect(router.state.uri.path, next.pagePath);
      expect(find.text('project ${next.slug}'), findsOneWidget);
    });

    testWidgets('the last project leads on to the first', (tester) async {
      await pumpProject(tester, projects.last);

      await tester.ensureVisible(find.text(projects.first.displayName));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Next project | 01 / 21'), findsOneWidget);
    });

    testWidgets('picking a section in the table of contents scrolls to it', (tester) async {
      final project = bySlug('Smart_India_Hackathon_2023');
      await pumpProject(tester, project);
      final scrollable = tester.state<ScrollableState>(find.byType(Scrollable).first);
      expect(scrollable.position.pixels, 0);

      // The table of contents is pinned once the page has scrolled past the hero.
      scrollable.position.jumpTo(700);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.descendant(of: find.byType(TocPanel), matching: find.text('Hackathon Results')));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2)); // the jump takes up to 900ms

      expect(scrollable.position.pixels, greaterThan(1500));
    });

    testWidgets('opening the page with a section anchor scrolls to that section', (tester) async {
      await pumpProject(tester, bySlug('Smart_India_Hackathon_2023'), section: 'hackathon-results');
      final scrollable = tester.state<ScrollableState>(find.byType(Scrollable).first);
      expect(scrollable.position.pixels, greaterThan(1500));
      final heading = find
          .text('Hackathon Results')
          .evaluate()
          .where((e) => e.findAncestorWidgetOfExactType<TocPanel>() == null);
      expect(tester.getTopLeft(find.byElementPredicate((e) => e == heading.single)).dy, closeTo(110, 40));
    });

    testWidgets('an unknown section anchor leaves the page at the top', (tester) async {
      await pumpProject(tester, bySlug('Smart_India_Hackathon_2023'), section: 'no-such-section');
      expect(tester.state<ScrollableState>(find.byType(Scrollable).first).position.pixels, 0);
    });

    testWidgets('the address bar follows the section being read, and clears at the top', (tester) async {
      final reported = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.navigation, (
        MethodCall call,
      ) async {
        if (call.method == 'routeInformationUpdated') {
          reported.add((call.arguments as Map)['uri'] as String);
        }
        return null;
      });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.navigation, null),
      );

      final project = bySlug('Smart_India_Hackathon_2023');
      await pumpProject(tester, project);
      final scrollable = tester.state<ScrollableState>(find.byType(Scrollable).first);
      scrollable.position.jumpTo(700);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.descendant(of: find.byType(TocPanel), matching: find.text('Hackathon Results')));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      expect(reported.last, '${project.pagePath}#hackathon-results');

      scrollable.position.jumpTo(0);
      await tester.pump(const Duration(milliseconds: 100));
      expect(reported.last, project.pagePath);
    });

    testWidgets('the progress bar follows the scroll', (tester) async {
      await pumpProject(tester, bySlug('Foss_Overflow'));
      final scrollable = tester.state<ScrollableState>(find.byType(Scrollable).first);
      scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
      await tester.pump();

      final bar = tester.widget<FractionallySizedBox>(find.byType(FractionallySizedBox).last);
      expect(bar.widthFactor, 1);
    });

    testWidgets('lays out on a phone-width screen without errors', (tester) async {
      final project = bySlug('Smart_India_Hackathon_2023');
      await pumpProject(tester, project, size: const Size(390, 844));

      expect(find.text('Smart India'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  test('section anchors are lower case words joined by dashes', () {
    expect(sectionAnchor('Tech stack'), 'tech-stack');
    expect(sectionAnchor('Three names, one idea'), 'three-names-one-idea');
    expect(sectionAnchor('  From Acharya Setu to Tarklo!  '), 'from-acharya-setu-to-tarklo');
  });
}
