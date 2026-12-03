import 'dart:convert';

import 'package:flutter/foundation.dart' show FlutterError;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_website/sections/html_section.dart';

/// Serves [files] by path, like the app's asset bundle.
class _FakeBundle extends CachingAssetBundle {
  _FakeBundle(this.files);

  final Map<String, String> files;

  @override
  Future<ByteData> load(String key) async {
    final text = files[key];
    if (text == null) throw FlutterError('Unable to load asset: $key');
    final bytes = Uint8List.fromList(utf8.encode(text));
    return ByteData.view(bytes.buffer);
  }
}

void main() {
  group('splitHtml', () {
    test('makes a part of every top level element and keeps their order', () {
      final parts = splitHtml('<p>One</p><h2>Two</h2><ul><li>Three</li></ul>');
      expect(parts.map((p) => p.html), ['<p>One</p>', '<h2>Two</h2>', '<ul><li>Three</li></ul>']);
    });

    test('turns loose text into a paragraph', () {
      final parts = splitHtml('Before<p>Inside</p>After');
      expect(parts.map((p) => p.html), ['<p>Before</p>', '<p>Inside</p>', '<p>After</p>']);
    });

    test('marks parts with pictures, tables or SVG as media', () {
      final parts = splitHtml(
        '<p>Text</p><div><img src="a.png"></div><table><tr><td>x</td></tr></table><svg></svg><img src="b.png">',
      );
      expect(parts.map((p) => p.media), [false, true, true, true, true]);
    });

    test('skips <style>, <br> and empty elements', () {
      final parts = splitHtml('<style>td { color: red; }</style><br><div>   </div><p>Kept</p>');
      expect(parts.map((p) => p.html), ['<p>Kept</p>']);
    });

    test('an empty file has no parts', () {
      expect(splitHtml(''), isEmpty);
    });
  });

  group('HtmlSection', () {
    test('drops a first heading that repeats the section title', () async {
      final section = HtmlSection(title: 'Authentication', bodyPath: 'a.html');
      await section.load(_FakeBundle({'a.html': '<h2> authentication </h2><p>Body</p>'}));
      expect(_parts(section), ['<p>Body</p>']);
    });

    test('keeps a first heading that says something else', () async {
      final section = HtmlSection(title: 'Admin Role', bodyPath: 'a.html');
      await section.load(_FakeBundle({'a.html': '<h1>Admin</h1><p>Body</p>'}));
      expect(_parts(section), ['<h1>Admin</h1>', '<p>Body</p>']);
    });

    test('keeps a heading further down, even when it matches', () async {
      final section = HtmlSection(title: 'Usage', bodyPath: 'a.html');
      await section.load(_FakeBundle({'a.html': '<p>Body</p><h3>Usage</h3>'}));
      expect(_parts(section), ['<p>Body</p>', '<h3>Usage</h3>']);
    });

    test('a section without a title keeps all its parts', () async {
      final section = HtmlSection(title: '', bodyPath: 'a.html');
      await section.load(_FakeBundle({'a.html': '<h2>Same</h2><p>Body</p>'}));
      expect(_parts(section), ['<h2>Same</h2>', '<p>Body</p>']);
    });

    test('reads its file once', () async {
      final bundle = _FakeBundle({'a.html': '<p>Body</p>'});
      final section = HtmlSection(title: 'T', bodyPath: 'a.html');
      await section.load(bundle);
      bundle.files['a.html'] = '<p>Changed</p>';
      bundle.evict('a.html');
      await section.load(bundle);
      expect(_parts(section), ['<p>Body</p>']);
    });

    test('is a text section in the table of contents', () {
      expect(HtmlSection(title: 'T', bodyPath: 'a.html').kind, 'text');
    });
  });
}

List<String> _parts(HtmlSection section) => section.loadedParts.map((p) => p.html).toList();
