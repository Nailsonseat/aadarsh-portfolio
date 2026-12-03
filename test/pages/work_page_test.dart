import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:portfolio_website/all_projects.dart';
import 'package:portfolio_website/constants/project_kind.dart';
import 'package:portfolio_website/pages/work/work_filter.dart';
import 'package:portfolio_website/pages/work/work_page.dart';
import 'package:visibility_detector/visibility_detector.dart';

void main() {
  group('filterProjects', () {
    test('keeps every project for All and an empty search', () {
      expect(filterProjects(projects), projects);
    });

    test('keeps the projects of one kind, counting projects with several kinds', () {
      final hackathons = filterProjects(projects, kind: ProjectKind.hackathon);
      expect(hackathons, isNotEmpty);
      expect(hackathons.every((p) => p.kinds.contains(ProjectKind.hackathon)), isTrue);
      // Shell AI is both machine learning and a hackathon.
      expect(filterProjects(projects, kind: ProjectKind.machineLearning).any((p) => p.chipTitle == 'Shell AI'), isTrue);
      expect(hackathons.any((p) => p.chipTitle == 'Shell AI'), isTrue);
    });

    test('searches the title, the stack and the blurb, ignoring case', () {
      expect(filterProjects(projects, query: 'FLUTTER').map((p) => p.chipTitle), contains('Acharya Setu'));
      expect(filterProjects(projects, query: 'powerplay').single.chipTitle, 'Data Into IPL');
      expect(filterProjects(projects, query: '  zzzz-nothing  '), isEmpty);
    });

    test('combines the kind and the search', () {
      final result = filterProjects(projects, kind: ProjectKind.machineLearning, query: 'flutter');
      expect(result, isEmpty);
    });

    test('counts per kind add up for single-kind projects', () {
      expect(countProjects(projects, null), projects.length);
      final total = ProjectKind.values.fold<int>(0, (sum, k) => sum + countProjects(projects, k));
      expect(total, projects.length + projects.where((p) => p.kinds.length > 1).length);
    });
  });

  group('WorkPage', () {
    setUp(() => VisibilityDetectorController.instance.updateInterval = Duration.zero);

    Future<GoRouter> pumpWork(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final router = GoRouter(
        initialLocation: '/work',
        routes: [
          GoRoute(path: '/work', builder: (_, _) => const WorkPage()),
          GoRoute(path: '/home', builder: (_, state) => Text('home ${state.uri.queryParameters['section'] ?? ''}')),
          GoRoute(path: '/work/:project', builder: (_, state) => Text('project ${state.pathParameters['project']}')),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pump(const Duration(milliseconds: 100));
      return router;
    }

    /// Lets a filter or view swap (fade out, rebuild, entrances) finish.
    Future<void> settleSwap(WidgetTester tester) async {
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(seconds: 2));
    }

    testWidgets('shows the heading, the chips with their counts and the first cards', (tester) async {
      await pumpWork(tester);

      expect(find.text('Work | ${projects.length} projects'), findsOneWidget);
      expect(find.text('Everything'), findsOneWidget);
      expect(find.text("I've built."), findsOneWidget);
      expect(find.bySemanticsLabel('All, ${projects.length} projects'), findsOneWidget);
      for (final kind in ProjectKind.values) {
        expect(find.bySemanticsLabel('${kind.filterLabel}, ${countProjects(projects, kind)} projects'), findsOneWidget);
      }
      expect(find.text(projects.first.displayName), findsOneWidget);
    });

    testWidgets('the Hackathons chip keeps only hackathons', (tester) async {
      await pumpWork(tester);
      await tester.tap(find.text('Hackathons'));
      await settleSwap(tester);

      final hackathons = projects.where((p) => p.kinds.contains(ProjectKind.hackathon)).toList();
      expect(find.text(hackathons.first.displayName), findsOneWidget);
      final development = projects.firstWhere((p) => p.kinds.length == 1 && p.kinds.first == ProjectKind.development);
      expect(find.text(development.displayName), findsNothing);
    });

    testWidgets('searching narrows the cards and an unmatched search shows the empty state', (tester) async {
      await pumpWork(tester);
      await tester.enterText(find.byType(TextField), 'powerplay');
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Data Into IPL'), findsOneWidget);
      expect(find.text(projects.first.displayName), findsNothing);

      await tester.enterText(find.byType(TextField), 'zzzz-nothing');
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Nothing matches that yet'), findsOneWidget);
    });

    testWidgets('the list view shows a row per project', (tester) async {
      await pumpWork(tester);
      await tester.tap(find.bySemanticsLabel('List view'));
      await settleSwap(tester);

      expect(find.text(projects.first.displayName), findsOneWidget);
      // Rows show the number of each project.
      expect(find.text('01'), findsOneWidget);
    });

    testWidgets('a card opens the project page', (tester) async {
      final router = await pumpWork(tester);
      final card = find.text(projects.first.displayName);
      await tester.ensureVisible(card);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(card);
      // go_router resolves the location asynchronously, then the route slides in.
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(router.state.uri.path, projects.first.pagePath);
      expect(find.text('project ${projects.first.slug}'), findsOneWidget);
    });

    testWidgets('the nav links lead to the sections of the home page', (tester) async {
      final router = await pumpWork(tester);
      await tester.tap(find.text('About'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(router.state.uri.toString(), '/home?section=about');
    });

    testWidgets('the Work link is marked as the current page', (tester) async {
      await pumpWork(tester);
      expect(find.bySemanticsLabel('Work, current page'), findsOneWidget);
    });

    testWidgets('reduced motion swaps the results at once', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final router = GoRouter(
        routes: [GoRoute(path: '/', builder: (_, _) => const WorkPage())],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(1440, 900), disableAnimations: true),
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pump();
      await tester.tap(find.text('Hackathons'));
      await tester.pump();
      final development = projects.firstWhere((p) => p.kinds.length == 1 && p.kinds.first == ProjectKind.development);
      expect(find.text(development.displayName), findsNothing);
    });
  });
}
