import 'dart:ui' show Tristate;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_website/sections/eng/changelog_section.dart';
import 'package:portfolio_website/sections/eng/code_section.dart';
import 'package:portfolio_website/sections/eng/diagram_section.dart';
import 'package:portfolio_website/sections/eng/endpoints_section.dart';
import 'package:portfolio_website/sections/eng/features_section.dart';
import 'package:portfolio_website/sections/eng/links_section.dart';
import 'package:portfolio_website/sections/eng/roles_section.dart';
import 'package:portfolio_website/sections/eng/schema_section.dart';
import 'package:portfolio_website/sections/eng/stack_section.dart';
import 'package:portfolio_website/sections/eng/tabs_section.dart';
import 'package:portfolio_website/sections/eng/terminal_section.dart';
import 'package:portfolio_website/sections/project_section.dart';
import 'package:portfolio_website/sections/text_section.dart';
import 'package:portfolio_website/theme/app_colors.dart';
import 'package:portfolio_website/widgets/pressable.dart';

import 'section_harness.dart';

/// Reuse checks for the engineering sections (boards 33-43): each one must
/// work with the least content it can be given, with text far longer than the
/// design assumed, and in any column width, without a layout error.

const String _longWord = 'Supercalifragilisticexpialidocious_and_then_some_more_text_with_no_break_at_all_1234567890';
const String _longText =
    'A sentence that keeps going and going so that it has to wrap onto several lines in even the widest column '
    'the page can give it, and then a little more for good measure.';
const String _longCode =
    "final result = await repository.fetchEverythingThatHasEverBeenStored(withLongArgument: 'x' * 200, andAnother: 1);";

/// The sections under test, each as one item and as far-too-long text.
Map<String, ProjectSection> _sections() => {
  'CodeSection one file': const CodeSection(
    files: [CodeFile(name: 'a.dart', code: 'x')],
  ),
  'CodeSection long': CodeSection(
    files: [
      CodeFile(name: '$_longWord.dart', code: '$_longCode\n$_longCode'),
      const CodeFile(name: 'b.py', code: 'print(1)'),
    ],
  ),
  'DiagramSection one node': const DiagramSection(
    nodes: [DiagramNode(kind: 'api', name: 'Node.js')],
  ),
  'DiagramSection two nodes': const DiagramSection(
    nodes: [
      DiagramNode(kind: 'client', name: 'App'),
      DiagramNode(kind: 'api', name: 'API'),
    ],
    links: [DiagramLink(label: 'REST')],
  ),
  'DiagramSection long': const DiagramSection(
    nodes: [
      DiagramNode(kind: _longWord, name: _longWord, detail: _longText),
      DiagramNode(kind: 'api', name: _longText, detail: _longWord, shape: DiagramShape.store),
      DiagramNode(kind: 'data', name: 'DB'),
    ],
    links: [
      DiagramLink(label: _longWord),
      DiagramLink(label: 'query'),
    ],
    note: _longText,
  ),
  'StackSection one item': const StackSection(
    items: [StackItem(name: 'Flutter', role: 'UI')],
  ),
  'StackSection long': const StackSection(
    items: [
      StackItem(name: _longWord, role: _longText, url: 'https://example.com'),
      StackItem(name: 'B', role: _longWord),
    ],
  ),
  'EndpointsSection one route': const EndpointsSection(
    routes: [Endpoint(method: 'GET', path: '/x', what: 'y')],
  ),
  'EndpointsSection long': const EndpointsSection(
    routes: [
      Endpoint(method: 'DELETE', path: '/$_longWord/$_longWord', what: _longText),
      Endpoint(method: 'GET', path: '/x', what: _longWord),
    ],
  ),
  'SchemaSection one table': const SchemaSection(
    tables: [
      SchemaTable(name: 'users', fields: [SchemaField('id', 'uuid', key: true)]),
    ],
  ),
  'SchemaSection long': const SchemaSection(
    tables: [
      SchemaTable(name: _longWord, fields: [SchemaField(_longWord, _longWord, key: true), SchemaField('b', _longText)]),
      SchemaTable(name: 'orders', fields: [SchemaField('id', 'uuid')]),
    ],
    links: [_longWord],
  ),
  'TerminalSection command only': const TerminalSection(command: 'ls'),
  'TerminalSection long': const TerminalSection(
    command: 'python train.py --epochs 10 --learning-rate 0.0001 --batch-size 64 --data /very/long/path/to/the/data',
    lines: [TerminalLine(_longText), TerminalLine(_longWord, highlight: true)],
    prompt: '~/projects/some/deeply/nested/folder %',
  ),
  'FeaturesSection one item': const FeaturesSection(
    items: [FeatureItem(title: 'Keys', text: 'One line')],
  ),
  'FeaturesSection long': const FeaturesSection(
    items: [
      FeatureItem(title: _longWord, text: _longText),
      FeatureItem(title: _longText, text: _longWord),
    ],
  ),
  'RolesSection one role': const RolesSection(
    roles: [RoleColumn(name: 'Admin')],
    actions: [
      RoleAction('Browse', [true]),
    ],
  ),
  'RolesSection long': const RolesSection(
    roles: [
      RoleColumn(name: _longWord),
      RoleColumn(name: 'Buyer'),
      RoleColumn(name: 'Seller'),
    ],
    actions: [
      RoleAction(_longText, [true, false, true]),
      RoleAction(_longWord, [false]),
    ],
  ),
  'LinksSection one link': const LinksSection(
    links: [ProjectLink.repo(title: 'repo', url: 'https://example.com')],
  ),
  'LinksSection long': const LinksSection(
    links: [
      ProjectLink.repo(title: _longWord, url: 'https://example.com', detail: _longText),
      ProjectLink.demo(url: '', detail: _longWord),
      ProjectLink(label: _longWord, title: _longText, url: 'https://example.com'),
    ],
  ),
  'ChangelogSection one entry': const ChangelogSection(
    from: 'v1',
    to: 'v2',
    entries: [ChangelogEntry(ChangeKind.added, 'x')],
  ),
  'ChangelogSection long': const ChangelogSection(
    from: _longWord,
    to: _longWord,
    entries: [ChangelogEntry(ChangeKind.changed, _longText), ChangelogEntry(ChangeKind.removed, _longWord)],
  ),
  'TabsSection one tab': const TabsSection(
    tabs: [
      TabEntry(
        label: 'Only',
        sections: [
          TextSection(content: [Para('Hello')]),
        ],
      ),
    ],
  ),
  'TabsSection long': const TabsSection(
    tabs: [
      TabEntry(
        label: _longWord,
        sections: [
          TextSection(title: _longText, content: [Para(_longWord), Para(_longText)]),
          CodeSection(
            files: [CodeFile(name: 'a.dart', code: _longCode)],
          ),
          StackSection(
            items: [StackItem(name: 'A', role: _longText)],
          ),
          DiagramSection(
            nodes: [DiagramNode(kind: 'a', name: 'B')],
          ),
        ],
      ),
      TabEntry(label: 'Second', sections: []),
    ],
  ),
};

/// Sections with nothing in them: a page that has not filled them in yet must
/// still draw, as nothing.
Map<String, ProjectSection> _empty() => {
  'CodeSection': const CodeSection(files: []),
  'DiagramSection no nodes': const DiagramSection(nodes: []),
  'DiagramSection note only': const DiagramSection(nodes: [], note: 'Alone'),
  'StackSection': const StackSection(items: []),
  'EndpointsSection': const EndpointsSection(routes: []),
  'SchemaSection': const SchemaSection(tables: []),
  'TerminalSection': const TerminalSection(command: ''),
  'FeaturesSection': const FeaturesSection(items: []),
  'RolesSection no roles': const RolesSection(roles: [], actions: []),
  'RolesSection no actions': const RolesSection(
    roles: [RoleColumn(name: 'Admin')],
    actions: [],
  ),
  'LinksSection': const LinksSection(links: []),
  'ChangelogSection': const ChangelogSection(from: 'v1', to: 'v2', entries: []),
  'TabsSection': const TabsSection(tabs: []),
  'TabsSection with an empty tab': const TabsSection(
    tabs: [TabEntry(label: 'Empty', sections: [])],
  ),
};

/// A section of boxes with chosen gaps, to see how a container spaces blocks.
class _Boxes extends ProjectSection {
  const _Boxes(this.gaps);

  final List<double?> gaps;

  @override
  String get kind => 'boxes';

  @override
  List<SectionBlock> blocks(BuildContext context) => [
    for (var i = 0; i < gaps.length; i++)
      SectionBlock(SizedBox(key: Key('box$i'), height: 20, width: 100), gapBefore: gaps[i]),
  ];
}

/// Nested entrances (a section inside a tab) start one after the other, so a
/// single long pump leaves the inner ones still invisible.
Future<void> _settleNested(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 500));
  }
}

Finder _text(String text) => find.textContaining(text);

void main() {
  group('every section lays out with one item and with long text', () {
    for (final entry in _sections().entries) {
      for (final width in const [320.0, 680.0, 1072.0]) {
        testWidgets('${entry.key} at ${width.toInt()}px', (tester) async {
          await pumpSection(tester, entry.value, width: width);
          await _settleNested(tester);
          expect(tester.takeException(), isNull);
        });
      }
    }
  });

  group('every section copes with nothing to show', () {
    for (final entry in _empty().entries) {
      testWidgets(entry.key, (tester) async {
        await pumpSection(tester, entry.value);
        await _settleNested(tester);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('a diagram with a note but no nodes still shows the note', (tester) async {
      await pumpSection(tester, const DiagramSection(nodes: [], note: 'Alone'));
      await _settleNested(tester);
      expect(find.text('Alone'), findsOneWidget);
    });
  });

  group('sections hold no state until built', () {
    test('they are const data that can be listed at start up', () {
      final sections = [..._sections().values, ..._empty().values];
      expect(sections, isNotEmpty);
      expect(sections.map((s) => s.kind).toSet(), hasLength(11));
    });
  });

  group('CodeSection', () {
    testWidgets('a long line scrolls sideways', (tester) async {
      await pumpSection(tester, _sections()['CodeSection long']!, width: 320);
      await _settleNested(tester);
      final scroll = find.ancestor(of: _text('fetchEverything').first, matching: find.byType(SingleChildScrollView));
      expect(scroll, findsWidgets);
      expect(tester.widget<SingleChildScrollView>(scroll.first).scrollDirection, Axis.horizontal);
      expect(tester.getSize(_text('fetchEverything').first).width, greaterThan(320));
    });

    testWidgets('stays on its file when shown with reduced motion', (tester) async {
      await pumpSection(
        tester,
        const CodeSection(
          files: [
            CodeFile(name: 'a.dart', code: 'first'),
            CodeFile(name: 'b.dart', code: 'second'),
          ],
        ),
        reducedMotion: true,
      );
      await tester.tap(find.text('b.dart'));
      await tester.pump();
      expect(_text('second'), findsOneWidget);
      expect(_text('first'), findsNothing);
    });

    testWidgets('the tabs can be reached with the keyboard', (tester) async {
      await pumpSection(
        tester,
        const CodeSection(
          files: [
            CodeFile(name: 'a.dart', code: 'first'),
            CodeFile(name: 'b.dart', code: 'second'),
          ],
        ),
        reducedMotion: true,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(_text('second'), findsOneWidget);
    });
  });

  group('StackSection', () {
    testWidgets('draws an SVG logo from an asset and a raster logo from an asset', (tester) async {
      await pumpSection(
        tester,
        const StackSection(
          items: [
            StackItem(name: 'Flutter', role: 'App UI', asset: 'lib/assets/icons/tech_stack/flutter.svg'),
            StackItem(name: 'Chat', role: 'Bot', asset: 'lib/assets/icons/chatbot.png'),
            StackItem(name: 'Plain', role: 'No logo'),
          ],
        ),
      );
      await _settleNested(tester);
      expect(tester.takeException(), isNull);
      expect(find.byType(SvgPicture), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
    });

    group('with a url', () {
      final opened = <String>[];

      setUp(() {
        opened.clear();
        // Hover shows only while the app is driven by a mouse or keyboard.
        FocusManager.instance.highlightStrategy = FocusHighlightStrategy.alwaysTraditional;
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/url_launcher'),
          (call) async {
            if (call.method == 'launch') opened.add((call.arguments as Map)['url'] as String);
            return call.method == 'launch' || call.method == 'canLaunch';
          },
        );
      });

      tearDown(() {
        FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic;
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/url_launcher'),
          null,
        );
      });

      const section = StackSection(
        items: [
          StackItem(name: 'Flutter', role: 'App UI', url: 'https://www.flutter.dev/docs'),
          StackItem(name: 'Dart', role: 'Logic'),
        ],
      );

      Color borderOf(WidgetTester tester, String name) {
        final box = tester.widget<AnimatedContainer>(
          find.ancestor(of: find.text(name), matching: find.byType(AnimatedContainer)).first,
        );
        return ((box.decoration as BoxDecoration).border as Border).top.color;
      }

      testWidgets('only a tile with an address is a link', (tester) async {
        await pumpSection(tester, section);
        await _settleNested(tester);
        expect(find.byType(Pressable), findsOneWidget);
        expect(find.descendant(of: find.byType(Pressable), matching: find.text('Flutter')), findsOneWidget);
      });

      testWidgets('an empty address is no link', (tester) async {
        await pumpSection(
          tester,
          const StackSection(
            items: [StackItem(name: 'Dart', role: 'Logic', url: '')],
          ),
        );
        await _settleNested(tester);
        expect(find.byType(Pressable), findsNothing);
      });

      testWidgets('a tap opens the address', (tester) async {
        await pumpSection(tester, section);
        await _settleNested(tester);
        await tester.tap(find.text('Flutter'));
        await tester.pump();
        expect(opened, ['https://www.flutter.dev/docs']);
        await tester.tap(find.text('Dart'));
        await tester.pump();
        expect(opened, hasLength(1));
      });

      testWidgets('it has a pointer cursor and a cobalt border on hover, and fills its cell', (tester) async {
        await pumpSection(tester, section);
        await _settleNested(tester);
        expect(borderOf(tester, 'Flutter'), AppColors.line);
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);
        await mouse.moveTo(tester.getCenter(find.text('Flutter')));
        await tester.pump();
        expect(borderOf(tester, 'Flutter'), AppColors.cobalt);
        expect(RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1), SystemMouseCursors.click);
        await mouse.moveTo(tester.getCenter(find.text('Dart')));
        await tester.pump();
        expect(borderOf(tester, 'Flutter'), AppColors.line);
        // Both tiles are as wide as their cell.
        final linked = tester.getSize(
          find.ancestor(of: find.text('Flutter'), matching: find.byType(AnimatedContainer)).first,
        );
        final plain = tester.getSize(
          find.ancestor(of: find.text('Dart'), matching: find.byType(AnimatedContainer)).first,
        );
        expect(linked.width, plain.width);
      });

      testWidgets('it can be focused and opened with Enter and with Space', (tester) async {
        await pumpSection(tester, section);
        await _settleNested(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(opened, hasLength(1));
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pump();
        expect(opened, hasLength(2));
      });

      testWidgets('it is announced as a link, a plain tile is not', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpSection(tester, section);
        await _settleNested(tester);
        final link = tester.getSemantics(find.bySemanticsLabel('Flutter: App UI, link to flutter.dev'));
        expect(link.flagsCollection.isLink, isTrue);
        final plain = tester.getSemantics(find.bySemanticsLabel('Dart: Logic'));
        expect(plain.flagsCollection.isLink, isFalse);
        handle.dispose();
      });

      testWidgets('with reduced motion the hover state is immediate', (tester) async {
        await pumpSection(tester, section, reducedMotion: true);
        await _settleNested(tester);
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);
        await mouse.moveTo(tester.getCenter(find.text('Flutter')));
        await tester.pump();
        final box = tester.widget<AnimatedContainer>(
          find.ancestor(of: find.text('Flutter'), matching: find.byType(AnimatedContainer)).first,
        );
        expect(box.duration, Duration.zero);
      });
    });
  });

  group('LinksSection', () {
    testWidgets('the cards share the row in equal columns', (tester) async {
      await pumpSection(
        tester,
        const LinksSection(
          links: [
            ProjectLink.repo(title: 'short', url: 'https://example.com'),
            ProjectLink.demo(url: 'https://example.com'),
            ProjectLink.store(url: 'https://example.com', detail: 'A much longer line of detail than the others'),
          ],
        ),
      );
      await _settleNested(tester);
      double width(String text) =>
          tester.getSize(find.ancestor(of: find.text(text), matching: find.byType(Container)).last).width;
      final widths = [width('short'), width('Try it ↗'), width('Get the app ↗')];
      expect(widths[0], closeTo((680 - 20) / 3, .5));
      expect(widths[1], widths[0]);
      expect(widths[2], widths[0]);
    });
  });

  group('TabsSection', () {
    testWidgets('a long tab label gets a wider tab', (tester) async {
      await pumpSection(
        tester,
        const TabsSection(
          tabs: [
            TabEntry(label: 'Seller', sections: []),
            TabEntry(label: 'The people who buy things from sellers', sections: []),
          ],
        ),
      );
      await _settleNested(tester);
      double width(String label) =>
          tester.getSize(find.ancestor(of: find.text(label), matching: find.byType(Positioned)).last).width;
      const long = 'The people who buy things from sellers';
      // A short label gets the 120px minimum (the test font is wider than the real one, so this
      // one may be wider); a long label gets its own width plus 44px of padding.
      expect(width('Seller'), greaterThanOrEqualTo(120));
      expect(width(long), closeTo(tester.getSize(find.text(long)).width + 44, 1));
      expect(width(long), greaterThan(width('Seller')));
    });

    testWidgets('holds any section: a text section keeps its title as a sub-heading and its bullets', (tester) async {
      await pumpSection(
        tester,
        const TabsSection(
          tabs: [
            TabEntry(
              label: 'Seller',
              sections: [
                TextSection(
                  title: 'What sellers do',
                  content: [
                    Para('Sellers list **products**.'),
                    Bullets([ListItem('Add'), ListItem('Remove')]),
                  ],
                ),
                TextSection(title: 'Stock', content: [Para('Counted weekly.')]),
              ],
            ),
          ],
        ),
      );
      await _settleNested(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('What sellers do'), findsOneWidget);
      expect(find.text('Stock'), findsOneWidget);
      expect(_text('Sellers list'), findsOneWidget);
      expect(find.text('Add'), findsOneWidget);
      expect(find.text('Remove'), findsOneWidget);
      // Reading order, one under the other.
      final ys = [
        for (final t in ['What sellers do', 'Sellers list', 'Add', 'Remove', 'Stock', 'Counted weekly'])
          tester.getTopLeft(_text(t).first).dy,
      ];
      expect([...ys]..sort(), ys);
    });

    testWidgets('spaces the blocks as the page does and honours gapBefore', (tester) async {
      await pumpSection(
        tester,
        const TabsSection(
          tabs: [
            TabEntry(
              label: 'Boxes',
              sections: [
                _Boxes([null, null, 60, 8]),
              ],
            ),
          ],
        ),
      );
      await _settleNested(tester);
      double gap(int a, int b) =>
          tester.getTopLeft(find.byKey(Key('box$b'))).dy - tester.getBottomLeft(find.byKey(Key('box$a'))).dy;
      expect(gap(0, 1), 24);
      expect(gap(1, 2), 60);
      expect(gap(2, 3), 8);
    });

    testWidgets('switches to a tab that holds other kinds of section', (tester) async {
      await pumpSection(
        tester,
        const TabsSection(
          tabs: [
            TabEntry(
              label: 'One',
              sections: [TerminalSection(command: 'ls')],
            ),
            TabEntry(
              label: 'Two',
              sections: [
                CodeSection(
                  files: [CodeFile(name: 'a.dart', code: 'second tab code')],
                ),
              ],
            ),
          ],
        ),
      );
      await _settleNested(tester);
      expect(_text('second tab code'), findsNothing);
      await tester.tap(find.text('Two'));
      await _settleNested(tester);
      expect(_text('second tab code'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('marks the open tab as selected and the panel as named by it', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSection(
        tester,
        const TabsSection(
          tabs: [
            TabEntry(label: 'Seller', sections: []),
            TabEntry(label: 'Buyer', sections: []),
          ],
        ),
      );
      await _settleNested(tester);
      expect(tester.getSemantics(find.text('Seller')).flagsCollection.isSelected, Tristate.isTrue);
      expect(tester.getSemantics(find.text('Buyer')).flagsCollection.isSelected, Tristate.isFalse);
      handle.dispose();
    });
  });

  group('RolesSection', () {
    testWidgets('names each row after its action, and each dot after the role', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSection(
        tester,
        const RolesSection(
          roles: [
            RoleColumn(name: 'Admin'),
            RoleColumn(name: 'Buyer'),
          ],
          actions: [
            RoleAction('Browse products', [true, true]),
            RoleAction('See statistics', [true, false]),
          ],
        ),
      );
      await _settleNested(tester);
      expect(find.bySemanticsLabel('Browse products'), findsOneWidget);
      expect(find.bySemanticsLabel('See statistics'), findsOneWidget);
      expect(find.bySemanticsLabel('Buyer cannot'), findsOneWidget);
      expect(find.bySemanticsLabel('Admin can'), findsNWidgets(2));
      handle.dispose();
    });
  });

  group('TerminalSection', () {
    testWidgets('long lines scroll sideways and keep their text', (tester) async {
      await pumpSection(tester, _sections()['TerminalSection long']!, width: 320, reducedMotion: true);
      await _settleNested(tester);
      for (final text in ['--learning-rate', _longWord]) {
        final scroll = find.ancestor(of: _text(text), matching: find.byType(SingleChildScrollView));
        expect(scroll, findsWidgets, reason: text);
        expect(tester.widget<SingleChildScrollView>(scroll.first).scrollDirection, Axis.horizontal, reason: text);
      }
      expect(tester.getSize(_text(_longWord)).width, greaterThan(320));
      expect(tester.takeException(), isNull);
    });

    testWidgets('a command with no output shows only the prompt line', (tester) async {
      await pumpSection(tester, const TerminalSection(command: 'ls'), reducedMotion: true);
      await _settleNested(tester);
      expect(_text('ls'), findsOneWidget);
    });
  });

  group('motion', () {
    testWidgets('a diagram with reduced motion rests with its boxes in place', (tester) async {
      await pumpSection(tester, _sections()['DiagramSection two nodes']!, reducedMotion: true);
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
      expect(find.text('App'), findsOneWidget);
      expect(find.text('API'), findsOneWidget);
      // No packet is running: nothing is left to animate.
      expect(tester.hasRunningAnimations, isFalse);
    });
  });
}
