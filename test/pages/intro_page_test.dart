import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:portfolio_website/all_projects.dart';
import 'package:portfolio_website/data/visitor_repository.dart';
import 'package:portfolio_website/pages/intro/intro_page.dart';

class _MockVisitorRepository extends Mock implements VisitorRepository {}

void main() {
  const hold = Duration(milliseconds: 100);
  late _MockVisitorRepository repository;

  setUp(() => repository = _MockVisitorRepository());

  Future<void> pumpIntro(WidgetTester tester, {bool reducedMotion = false}) {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const IntroPage(hold: hold),
        ),
        GoRoute(path: '/home', builder: (_, _) => const Text('home page')),
      ],
    );
    addTearDown(router.dispose);
    return tester.pumpWidget(
      RepositoryProvider<VisitorRepository>.value(
        value: repository,
        child: MaterialApp.router(
          routerConfig: router,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: reducedMotion),
            child: child!,
          ),
        ),
      ),
    );
  }

  testWidgets('deals the chips, then shows the name, then counts the visit and moves to Home', (tester) async {
    when(() => repository.recordVisitIfNew()).thenAnswer((_) async => true);
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpIntro(tester);

    // Every project has a chip, and the counter starts from zero.
    expect(find.text('/ ${projects.length} projects'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    expect(find.text(projects.first.chipTitle), findsOneWidget);

    // Mid-way the counter is ticking.
    await tester.pump(const Duration(milliseconds: 420));
    expect(find.text('0'), findsNothing);
    expect(find.text('${projects.length}'), findsNothing);

    // Once everything has landed the page is still here, and the visit not yet counted.
    await tester.pump(IntroPage.sceneLength - const Duration(milliseconds: 420));
    expect(find.text('Aadarsh.'), findsOneWidget);
    expect(find.text('home page'), findsNothing);
    verifyNever(() => repository.recordVisitIfNew());

    await tester.pump(hold + const Duration(milliseconds: 10));
    await tester.pumpAndSettle();
    verify(() => repository.recordVisitIfNew()).called(1);
    expect(find.text('home page'), findsOneWidget);
  });

  testWidgets('still moves to Home when the visitor counter is down', (tester) async {
    when(() => repository.recordVisitIfNew()).thenAnswer((_) async => throw Exception('counter down'));
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpIntro(tester);
    await tester.pump(IntroPage.sceneLength + hold + const Duration(milliseconds: 10));
    await tester.pumpAndSettle();

    expect(find.text('home page'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('with reduced motion it skips the chips and shows the finished scene at once', (tester) async {
    when(() => repository.recordVisitIfNew()).thenAnswer((_) async => true);
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpIntro(tester, reducedMotion: true);

    expect(find.text('Aadarsh.'), findsOneWidget);
    expect(find.text('/ ${projects.length} projects'), findsNothing);
    expect(find.text(projects.first.chipTitle), findsNothing);

    await tester.pump(hold + const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('home page'), findsOneWidget);
  });
}
