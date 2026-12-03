import 'package:flutter/widgets.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_html_svg/flutter_html_svg.dart';
import 'package:flutter_html_table/flutter_html_table.dart';
import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html_parser;

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../utils/open_url.dart';
import '../widgets/entrance.dart';
import 'project_section.dart';

/// A section written as an HTML file in the assets (board 01, "Rich text").
///
/// This is how the existing project write-ups are stored. The file is split
/// into its top level elements and each one is a block of its own, so the
/// project page can move the paragraphs and pictures past the table of
/// contents one by one. Elements that hold pictures, tables or SVG are media
/// blocks; the rest keep the reading width.
class HtmlSection extends ProjectSection {
  HtmlSection({required super.title, required this.bodyPath});

  /// Asset path of the HTML file.
  final String bodyPath;

  List<HtmlPart>? _parts;

  /// The loaded parts, for tests.
  @visibleForTesting
  List<HtmlPart> get loadedParts => _parts ?? const [];

  @override
  String get kind => 'text';

  @override
  Future<void> load(AssetBundle bundle) async {
    _parts ??= _withoutTitleHeading(splitHtml(await bundle.loadString(bodyPath)), title);
  }

  @override
  List<SectionBlock> blocks(BuildContext context) => [
    for (final part in _parts ?? const <HtmlPart>[]) SectionBlock(HtmlBlock(part.html), media: part.media),
  ];
}

/// Drops a first element that is a heading saying the same as the section
/// [title]: the page already shows that heading.
List<HtmlPart> _withoutTitleHeading(List<HtmlPart> parts, String title) {
  if (parts.isEmpty || title.isEmpty) return parts;
  final first = html_parser.parseFragment(parts.first.html).children.firstOrNull;
  if (first == null || !const {'h1', 'h2', 'h3', 'h4'}.contains(first.localName)) return parts;
  String normalise(String text) => text.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();
  return normalise(first.text) == normalise(title) ? parts.sublist(1) : parts;
}

/// One top level element of an HTML file, as markup.
typedef HtmlPart = ({String html, bool media});

const _mediaTags = {'img', 'table', 'svg', 'iframe', 'video'};
final String _mediaSelector = _mediaTags.join(', ');

/// Splits an HTML document into the markup of its top level elements in the
/// body. Loose text between elements becomes a paragraph of its own.
List<HtmlPart> splitHtml(String source) {
  final body = html_parser.parse(source).body;
  if (body == null) return const [];
  final parts = <HtmlPart>[];
  final loose = StringBuffer();

  void flushLoose() {
    final text = loose.toString().trim();
    loose.clear();
    if (text.isNotEmpty) parts.add((html: '<p>$text</p>', media: false));
  }

  for (final node in body.nodes) {
    if (node is dom.Element) {
      flushLoose();
      if (node.localName == 'br' || node.localName == 'style') continue;
      final hasMedia = _mediaTags.contains(node.localName) || node.querySelector(_mediaSelector) != null;
      if (node.text.trim().isEmpty && !hasMedia) continue;
      parts.add((html: node.outerHtml, media: hasMedia));
    } else if (node is dom.Text) {
      loose.write(node.text);
    }
  }
  flushLoose();
  return parts;
}

/// Renders one piece of an [HtmlSection] in the project page's type.
class HtmlBlock extends StatelessWidget {
  const HtmlBlock(this.html, {super.key});

  final String html;

  static Style _heading(double size) => Style(
    fontFamily: 'Outfit',
    fontSize: FontSize(size),
    fontWeight: FontWeight.w600,
    letterSpacing: size * -0.03,
    lineHeight: const LineHeight(1.15),
    color: AppColors.ink,
    margin: Margins.only(top: 8, bottom: 12),
  );

  @override
  Widget build(BuildContext context) {
    final body = AppText.body(18, height: 1.7, color: AppColors.ink2);
    return Reveal(
      child: Html(
        data: html,
        shrinkWrap: true,
        style: {
          'html': Style(margin: Margins.zero, padding: HtmlPaddings.zero),
          'body': Style(
            margin: Margins.zero,
            padding: HtmlPaddings.zero,
            fontFamily: body.fontFamily,
            fontSize: FontSize(18),
            lineHeight: const LineHeight(1.7),
            color: AppColors.ink2,
          ),
          'p': Style(margin: Margins.only(bottom: 12)),
          'h1': _heading(40),
          'h2': _heading(32),
          'h3': _heading(24),
          'h4': _heading(20),
          'b': Style(fontWeight: FontWeight.w600, color: AppColors.ink),
          'strong': Style(fontWeight: FontWeight.w600, color: AppColors.ink),
          'a': Style(color: AppColors.ink, textDecorationColor: AppColors.cobalt, textDecorationThickness: 2),
          'li': Style(margin: Margins.only(bottom: 8)),
          'td': Style(textAlign: TextAlign.center, padding: HtmlPaddings.all(6), verticalAlign: VerticalAlign.top),
          // Classes the old pages use.
          '.techstack': Style(height: Height(72), width: Width(72), margin: Margins.only(right: 16)),
          '.techstack-small': Style(height: Height(84), width: Width(84), margin: Margins.only(right: 16)),
          '.old-new': Style(padding: HtmlPaddings.symmetric(horizontal: 8)),
          '.demo-img': Style(height: Height(480)),
          '.portrait-img': Style(height: Height(480), margin: Margins.only(right: 40)),
          '.center': Style(
            textAlign: TextAlign.center,
            margin: Margins(left: Margin.auto(), right: Margin.auto()),
            display: Display.block,
          ),
        },
        onAnchorTap: (url, _, _) {
          if (url != null) openUrl(url);
        },
        extensions: const [TableHtmlExtension(), SvgHtmlExtension()],
      ),
    );
  }
}
