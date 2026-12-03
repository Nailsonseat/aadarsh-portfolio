import 'dart:ui' show Tristate;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_website/sections/eng/code_highlighter.dart';
import 'package:portfolio_website/sections/eng/code_section.dart';
import 'package:portfolio_website/sections/eng/diagram_section.dart';
import 'package:portfolio_website/sections/eng/endpoints_section.dart';
import 'package:portfolio_website/sections/eng/eng_samples.dart';
import 'package:portfolio_website/sections/eng/features_section.dart';
import 'package:portfolio_website/sections/eng/links_section.dart';
import 'package:portfolio_website/sections/eng/schema_section.dart';
import 'package:portfolio_website/sections/eng/stack_section.dart';
import 'package:portfolio_website/sections/eng/terminal_section.dart';
import 'package:portfolio_website/theme/app_colors.dart';

import 'section_harness.dart';

CodeSection _codeSection() => const CodeSection(
  files: [
    CodeFile(name: 'vault.dart', code: 'final key = 1;'),
    CodeFile(name: 'encrypt.dart', code: 'final box = await aes.encrypt();'),
  ],
);

Finder _text(String text) => find.textContaining(text);

void main() {
  expectSamplesLayOut(engSamples);

  // Phones: the diagram, schema and tabs switch to stacked or scrolling layouts.
  for (final sample in engSamples()) {
    testWidgets('${sample.className} lays out at 320px', (tester) async {
      await pumpSection(tester, sample.section, width: 320, palette: sample.palette);
      await settle(tester);
      expect(tester.takeException(), isNull);
    });
  }

  group('highlighter', () {
    List<String> texts(List<CodeToken> tokens, CodeTokenKind kind) => [
      for (final t in tokens)
        if (t.kind == kind) t.text,
    ];

    test('colours Dart keywords, types, strings, numbers and comments', () {
      final tokens = tokenizeCode("final String s = 'hi'; // note\nvar n = 0x1F + 2.5;", CodeLanguage.dart);
      expect(texts(tokens, CodeTokenKind.keyword), ['final', 'var']);
      expect(texts(tokens, CodeTokenKind.type), ['String']);
      expect(texts(tokens, CodeTokenKind.string), ["'hi'"]);
      expect(texts(tokens, CodeTokenKind.comment), ['// note']);
      expect(texts(tokens, CodeTokenKind.number), ['0x1F', '2.5']);
    });

    test('knows # comments and triple-quoted strings in Python', () {
      final tokens = tokenizeCode('def f(x):  # why\n    return """doc\nstring"""', CodeLanguage.python);
      expect(texts(tokens, CodeTokenKind.keyword), ['def', 'return']);
      expect(texts(tokens, CodeTokenKind.comment), ['# why']);
      expect(texts(tokens, CodeTokenKind.string), ['"""doc\nstring"""']);
    });

    test('marks JSON keys apart from string values', () {
      final tokens = tokenizeCode('{"name": "vault", "ok": true, "n": -3}', CodeLanguage.json);
      expect(texts(tokens, CodeTokenKind.key), ['"name"', '"ok"', '"n"']);
      expect(texts(tokens, CodeTokenKind.string), ['"vault"']);
      expect(texts(tokens, CodeTokenKind.keyword), ['true']);
      expect(texts(tokens, CodeTokenKind.number), ['-3']);
    });

    test('marks YAML keys, also in lists', () {
      final tokens = tokenizeCode('name: app # note\nitems:\n  - id: 4\n  - run', CodeLanguage.yaml);
      expect(texts(tokens, CodeTokenKind.key), ['name', 'items', 'id']);
      expect(texts(tokens, CodeTokenKind.comment), ['# note']);
      expect(texts(tokens, CodeTokenKind.number), ['4']);
    });

    test('reads SQL keywords in any case', () {
      final tokens = tokenizeCode("select * FROM users where id = 7 -- one\n", CodeLanguage.sql);
      expect(texts(tokens, CodeTokenKind.keyword), ['select', 'FROM', 'where']);
      expect(texts(tokens, CodeTokenKind.comment), ['-- one']);
    });

    test('marks shell variables and keeps a # inside a variable out of comments', () {
      final tokens = tokenizeCode(r'echo "$HOME" $#  # done', CodeLanguage.bash);
      expect(texts(tokens, CodeTokenKind.keyword), ['echo']);
      expect(texts(tokens, CodeTokenKind.comment), ['# done']);
    });

    test('marks C++ includes and types', () {
      final tokens = tokenizeCode('#include <vector>\nint main() { return 0; }', CodeLanguage.cpp);
      expect(texts(tokens, CodeTokenKind.keyword), ['#include', 'int', 'return']);
    });

    test('never loses or reorders the source', () {
      const source = "int x = 3; // a\n\"s\" 'q' `t` #c --d /* e */ {\"k\": 1} - k: v\n";
      for (final language in CodeLanguage.values) {
        final joined = tokenizeCode(source, language).map((t) => t.text).join();
        expect(joined, source, reason: language.name);
      }
    });

    test('picks the language from the file name', () {
      expect(CodeLanguage.fromFileName('vault.dart'), CodeLanguage.dart);
      expect(CodeLanguage.fromFileName('train.PY'), CodeLanguage.python);
      expect(CodeLanguage.fromFileName('app.tsx'), CodeLanguage.typescript);
      expect(CodeLanguage.fromFileName('Makefile'), CodeLanguage.plain);
    });
  });

  group('CodeSection', () {
    testWidgets('switches file with the tabs and copies the shown file', (tester) async {
      String? clipboard;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') clipboard = (call.arguments as Map)['text'] as String;
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));

      await pumpSection(tester, _codeSection());
      expect(_text('final key = 1;'), findsOneWidget);
      expect(_text('await aes.encrypt'), findsNothing);

      await tester.tap(find.text('encrypt.dart'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(_text('await aes.encrypt'), findsOneWidget);
      expect(_text('final key = 1;'), findsNothing);

      expect(find.text('Copy'), findsOneWidget);
      await tester.tap(find.text('Copy'));
      await tester.pump();
      expect(clipboard, 'final box = await aes.encrypt();');
      expect(find.text('Copied'), findsOneWidget);
      expect(find.text('Copy'), findsNothing);

      await tester.pump(const Duration(milliseconds: 1500));
      expect(find.text('Copied'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Copy'), findsOneWidget);
      expect(find.text('Copied'), findsNothing);
    });

    testWidgets('marks the open tab as selected for assistive technology', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSection(tester, _codeSection());
      expect(tester.getSemantics(find.text('vault.dart')).flagsCollection.isSelected, Tristate.isTrue);
      expect(tester.getSemantics(find.text('encrypt.dart')).flagsCollection.isSelected, Tristate.isFalse);
      handle.dispose();
    });
  });

  group('TabsSection', () {
    testWidgets('shows the first tab and switches panel on tap', (tester) async {
      await pumpSection(tester, engSamples().firstWhere((s) => s.number == 43).section, width: 1072);
      await tester.pump(const Duration(seconds: 1));
      expect(_text('Admin can'), findsOneWidget);
      expect(_text('Seller can'), findsNothing);

      await tester.tap(find.text('Seller'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(_text('Seller can'), findsOneWidget);
      expect(_text('Admin can'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('slides the pill to the chosen tab', (tester) async {
      await pumpSection(tester, engSamples().firstWhere((s) => s.number == 43).section, width: 1072);
      Rect pill() {
        final positioned = tester.widget<AnimatedPositioned>(find.byType(AnimatedPositioned).first);
        return Rect.fromLTWH(positioned.left!, positioned.top!, positioned.width!, positioned.height!);
      }

      final first = pill();
      await tester.tap(find.text('Buyer'));
      await tester.pump();
      expect(pill().left, greaterThan(first.left));
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('lets a tab recolour the sections under it', (tester) async {
      await pumpSection(tester, engSamples().firstWhere((s) => s.number == 43).section, width: 1072);
      await tester.pump(const Duration(seconds: 1));
      Color? tileColor() {
        final box = tester.widget<Container>(
          find.ancestor(of: _text('dashboard'), matching: find.byType(Container)).first,
        );
        return (box.decoration as BoxDecoration).color;
      }

      expect(tileColor(), AppColors.aqua);
      await tester.tap(find.text('Seller'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(tileColor(), AppColors.butter);
    });
  });

  group('RolesSection', () {
    testWidgets('describes every dot to screen readers', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSection(tester, engSamples().firstWhere((s) => s.number == 40).section, width: 680);
      await settle(tester);
      expect(find.bySemanticsLabel('Admin can'), findsNWidgets(2));
      expect(find.bySemanticsLabel('Admin cannot'), findsNWidgets(2));
      expect(find.bySemanticsLabel('Seller can'), findsNWidgets(2));
      expect(find.bySemanticsLabel('Buyer can'), findsNWidgets(2));
      expect(find.bySemanticsLabel('Buyer cannot'), findsNWidgets(2));
      handle.dispose();
    });

    testWidgets('scrolls sideways instead of overflowing on a phone', (tester) async {
      await pumpSection(tester, engSamples().firstWhere((s) => s.number == 40).section, width: 320);
      await settle(tester);
      expect(tester.takeException(), isNull);
      expect(find.byType(SingleChildScrollView), findsWidgets);
      expect(tester.getSize(find.text('Browse products')).width, lessThan(320));
    });
  });

  group('TerminalSection', () {
    const terminal = TerminalSection(
      command: 'python train.py --epochs 10',
      lines: [TerminalLine('saved model'), TerminalLine('done in 4s', highlight: true)],
    );

    testWidgets('shows the whole command and every line at once with reduced motion', (tester) async {
      await pumpSection(tester, terminal, reducedMotion: true);
      expect(_text('python train.py --epochs 10'), findsOneWidget);
      for (final line in ['saved model', 'done in 4s']) {
        final fade = tester.widget<Opacity>(find.ancestor(of: find.text(line), matching: find.byType(Opacity)).first);
        expect(fade.opacity, 1, reason: line);
      }
    });

    testWidgets('types the command out, then shows the output', (tester) async {
      await pumpSection(tester, terminal);
      await tester.pump(const Duration(milliseconds: 100));
      expect(_text('python train.py --epochs 10'), findsNothing);
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pump(const Duration(milliseconds: 700));
      expect(_text('python train.py --epochs 10'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(seconds: 1));
      final fade = tester.widget<Opacity>(
        find.ancestor(of: find.text('done in 4s'), matching: find.byType(Opacity)).first,
      );
      expect(fade.opacity, 1);
    });

    testWidgets('reads as one text for screen readers', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSection(tester, terminal);
      expect(find.bySemanticsLabel(RegExp(r'Terminal.*python train.py --epochs 10.*done in 4s')), findsOneWidget);
      handle.dispose();
    });
  });

  group('other sections', () {
    testWidgets('DiagramSection is described in words', (tester) async {
      final section = engSamples().firstWhere((s) => s.number == 34).section as DiagramSection;
      expect(
        section.description,
        'Architecture diagram: Flutter app Riverpod, sends REST to, Node.js Express, sends query to, '
        'MongoDB [cluster]. Note: Auth: [provider] | sits beside the API.',
      );
      final handle = tester.ensureSemantics();
      await pumpSection(tester, section);
      expect(find.bySemanticsLabel(section.description), findsOneWidget);
      handle.dispose();
    });

    testWidgets('DiagramSection stacks its boxes on a phone and keeps the note', (tester) async {
      final section = engSamples().firstWhere((s) => s.number == 34).section;
      await pumpSection(tester, section, width: 320);
      await settle(tester);
      final flutter = tester.getTopLeft(find.text('Flutter app'));
      final node = tester.getTopLeft(find.text('Node.js'));
      expect(node.dy, greaterThan(flutter.dy + 40));
      expect(find.text('Auth: [provider] | sits beside the API'), findsOneWidget);
    });

    testWidgets('SchemaSection is described in words', (tester) async {
      final section = engSamples().firstWhere((s) => s.number == 37).section as SchemaSection;
      expect(section.description, startsWith('Data model: users with id uuid, name text, role enum; linked 1:n to;'));
      await pumpSection(tester, section);
      for (final name in ['users', 'orders', 'products']) {
        expect(find.text(name), findsOneWidget);
      }
    });

    test('endpoint chips are coloured by what the method does', () {
      Color color(String method) => Endpoint(method: method, path: '/x', what: '').color;
      expect(color('GET'), AppColors.sky);
      expect(color('post'), AppColors.aqua);
      expect(color('PUT'), AppColors.butter);
      expect(color('PATCH'), AppColors.butter);
      expect(color('DELETE'), AppColors.salmon);
    });

    testWidgets('EndpointsSection lists every route with its method', (tester) async {
      await pumpSection(tester, engSamples().firstWhere((s) => s.number == 36).section);
      await settle(tester);
      expect(find.text('GET'), findsOneWidget);
      expect(find.text('POST'), findsNWidgets(2));
      expect(find.text('/products/:id'), findsNWidgets(2));
    });

    testWidgets('StackSection shows a logo in place of the shape', (tester) async {
      await pumpSection(
        tester,
        const StackSection(
          items: [
            StackItem(
              name: 'Flutter',
              role: 'App UI',
              logo: SizedBox(key: Key('logo')),
            ),
            StackItem(name: 'Dart', role: 'Logic'),
          ],
        ),
      );
      await settle(tester);
      expect(find.byKey(const Key('logo')), findsOneWidget);
      expect(find.text('Dart'), findsOneWidget);
    });

    testWidgets('FeaturesSection lifts a card on hover', (tester) async {
      await pumpSection(
        tester,
        const FeaturesSection(
          items: [FeatureItem(title: 'Keys', text: 'One line')],
        ),
      );
      await settle(tester);
      final before = tester.getTopLeft(find.text('Keys'));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.text('Keys')));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(tester.getTopLeft(find.text('Keys')).dy, lessThan(before.dy - 3));
    });

    testWidgets('LinksSection cards are links, and an empty address is not one', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSection(
        tester,
        const LinksSection(
          links: [
            ProjectLink.repo(title: 'portfolio', url: 'https://example.com/repo', detail: 'Dart | 12'),
            ProjectLink.demo(url: ''),
          ],
        ),
      );
      await settle(tester);
      expect(find.bySemanticsLabel('GitHub: portfolio, Dart | 12'), findsOneWidget);
      final repo = tester.getSemantics(find.bySemanticsLabel('GitHub: portfolio, Dart | 12'));
      expect(repo.flagsCollection.isLink, isTrue);
      handle.dispose();
    });

    testWidgets('ChangelogSection shows both versions and every change', (tester) async {
      await pumpSection(tester, engSamples().firstWhere((s) => s.number == 42).section);
      await settle(tester);
      for (final text in ['v1', 'v2', 'added', 'changed', 'removed', "[What's new]"]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
    });
  });
}
