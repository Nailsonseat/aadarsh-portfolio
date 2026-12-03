import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:portfolio_website/all_projects.dart';
import 'package:portfolio_website/blocs/home/visitor_count_cubit.dart';
import 'package:portfolio_website/data/visitor_repository.dart';
import 'package:portfolio_website/pages/home/home_content.dart';
import 'package:portfolio_website/pages/home/home_page.dart';
import '../support/render_section.dart' show loadAppFonts;
import 'package:visibility_detector/visibility_detector.dart';

class _MockVisitorRepository extends Mock implements VisitorRepository {}

void main() {
  late _MockVisitorRepository repository;

  // The real fonts, so the hero line is as wide as on screen and "that ship." stays beside the slot.
  setUpAll(loadAppFonts);

  setUp(() {
    repository = _MockVisitorRepository();
    // Report visibility straight away instead of on a half-second timer.
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
  });

  Future<GoRouter> pumpHome(WidgetTester tester, {int? visitorCount = 800}) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    if (visitorCount == null) {
      when(() => repository.fetchVisitorCount()).thenAnswer((_) async => throw Exception('counter down'));
    } else {
      when(() => repository.fetchVisitorCount()).thenAnswer((_) async => visitorCount);
    }
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/home',
          builder: (_, _) => BlocProvider(
            create: (_) => VisitorCountCubit(visitorRepository: repository)..load(),
            child: const HomePage(),
          ),
        ),
        GoRoute(path: '/work', builder: (_, _) => const Text('work page')),
        GoRoute(path: '/work/:project', builder: (_, state) => Text('project ${state.pathParameters['project']}')),
      ],
      initialLocation: '/home',
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pump(const Duration(milliseconds: 100));
    return router;
  }

  testWidgets('shows every section of the design', (tester) async {
    await pumpHome(tester);

    expect(find.text('aadarsh verma'), findsOneWidget);
    expect(find.text("Hi, I'm"), findsOneWidget);
    expect(find.text('Aadarsh.'), findsOneWidget);
    expect(find.text('${projects.length}'), findsWidgets); // sticker and number card
    expect(find.text("Things I've built"), findsOneWidget);
    expect(find.text('From one snake game to a startup'), findsOneWidget);
    expect(find.text("Namaste. I'm Aadarsh."), findsOneWidget);
    expect(find.text('04 | Contact'), findsOneWidget);
    expect(find.text(HomeContent.email), findsOneWidget);
    // The featured project and the three grid projects each have a card.
    expect(find.text(HomeContent.featured.title), findsOneWidget);
    for (final entry in HomeContent.work) {
      expect(find.text(entry.title), findsOneWidget);
    }
  });

  testWidgets('the word slot eases to each word\'s width and "that ship." moves with it', (tester) async {
    await pumpHome(tester);
    await tester.pump(const Duration(seconds: 1)); // entrances

    final slot = find.ancestor(of: find.text('backends'), matching: find.byType(ClipRRect)).first;
    final tail = find.text('that ship.');

    final firstWidth = tester.getSize(slot).width;
    final firstTail = tester.getTopLeft(tail).dx;

    // The slot shows "backends" first; after one turn it shows "AI systems".
    await tester.pump(const Duration(milliseconds: 2400));
    await tester.pump(const Duration(milliseconds: 600));
    final secondWidth = tester.getSize(slot).width;
    final secondTail = tester.getTopLeft(tail).dx;

    expect(secondWidth, isNot(closeTo(firstWidth, 1)));
    // The tail sits right after the slot: it moved by as much as the slot grew.
    expect(secondTail - firstTail, closeTo(secondWidth - firstWidth, 1));
  });

  testWidgets('hovering a number card lifts it, and it settles back when the pointer leaves', (tester) async {
    await pumpHome(tester);
    final card = find.text('projects documented');
    // A tall window shows the whole page, so there is nothing to scroll to.
    tester.view.physicalSize = const Size(1440, 4000);
    await tester.pump(const Duration(seconds: 1)); // the cards reveal

    double top() => tester.getTopLeft(find.ancestor(of: card, matching: find.byType(ClipRRect)).first).dy;
    final rest = top();

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(card));
    await tester.pump(); // the animation starts on this frame
    await tester.pump(const Duration(milliseconds: 400));
    expect(top(), closeTo(rest - 6, .5));

    await mouse.moveTo(Offset.zero);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(top(), closeTo(rest, .5));
  });

  testWidgets('"See the work" opens the Work page', (tester) async {
    await pumpHome(tester);

    await tester.ensureVisible(find.text('See the work'));
    await tester.tap(find.text('See the work'));
    // The page keeps animating (pulse, marquee), so step through the route change.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('work page'), findsOneWidget);
  });

  testWidgets('the Latest card opens that project', (tester) async {
    await pumpHome(tester);

    await tester.pump(const Duration(milliseconds: 1500)); // let the card pop in
    await tester.tap(find.text(projects.first.title.replaceAll(' - ', ' ')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('project ${projects.first.pagePath.split('/').last}'), findsOneWidget);
  });

  testWidgets('copying the email puts it on the clipboard and flips the chip for a moment', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String;
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    await pumpHome(tester);

    await tester.ensureVisible(find.text(HomeContent.email));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Copy'), findsOneWidget);

    await tester.tap(find.text(HomeContent.email));
    await tester.pump(const Duration(milliseconds: 50));
    expect(copied, HomeContent.email);
    expect(find.text('Copied'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1900));
    expect(find.text('Copy'), findsOneWidget);
    expect(find.text('Copied'), findsNothing);
  });

  testWidgets('the footer shows the visitor number, padded to five digits', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpHome(tester, visitorCount: 812);
    await tester.pump();

    expect(find.bySemanticsLabel('Visitor number 812'), findsOneWidget);
    for (final digit in ['0', '0', '8', '1', '2']) {
      expect(find.text(digit), findsWidgets);
    }
    semantics.dispose();
  });

  testWidgets('the footer hides the visitor number when the counter is down', (tester) async {
    await pumpHome(tester, visitorCount: null);
    await tester.pump();

    expect(find.text('Visitor no.'), findsNothing);
  });

  testWidgets('the nav links scroll to their section', (tester) async {
    await pumpHome(tester);
    final scrollable = tester.state<ScrollableState>(find.byType(Scrollable).first);
    expect(scrollable.position.pixels, 0);

    await tester.tap(find.text('About'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1)); // the scroll takes 700ms

    expect(scrollable.position.pixels, greaterThan(1000));
  });
}
