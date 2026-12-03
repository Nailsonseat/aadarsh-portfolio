import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../utils/open_url.dart';

/// One run of text with the same inline style, from [parseInline].
class InlineRun {
  const InlineRun(this.text, {this.bold = false, this.italic = false, this.code = false, this.url});

  final String text;
  final bool bold;
  final bool italic;
  final bool code;

  /// Set when the run is part of a link.
  final String? url;

  InlineRun withUrl(String url) => InlineRun(text, bold: bold, italic: italic, code: code, url: url);

  @override
  bool operator ==(Object other) =>
      other is InlineRun &&
      other.text == text &&
      other.bold == bold &&
      other.italic == italic &&
      other.code == code &&
      other.url == url;

  @override
  int get hashCode => Object.hash(text, bold, italic, code, url);

  @override
  String toString() =>
      'InlineRun(${[if (bold) 'bold', if (italic) 'italic', if (code) 'code', if (url != null) url].join(' ')}: $text)';
}

/// Parses the inline markup of the text sections into runs:
///
/// - `**bold**`
/// - `*italic*`
/// - `` `code` ``, shown in DM Mono, nothing inside it is parsed
/// - `[label](https://example.com)`, a link; the label can be bold or italic
/// - `\*`, `\`` , `\[`, `\\`: the character itself
///
/// Markers that are never closed simply stay on until the end of the text.
List<InlineRun> parseInline(String source) {
  final runs = <InlineRun>[];
  final buffer = StringBuffer();
  var bold = false;
  var italic = false;

  void flush() {
    if (buffer.isEmpty) return;
    runs.add(InlineRun(buffer.toString(), bold: bold, italic: italic));
    buffer.clear();
  }

  var i = 0;
  while (i < source.length) {
    final char = source[i];
    if (char == r'\' && i + 1 < source.length) {
      buffer.write(source[i + 1]);
      i += 2;
    } else if (char == '*' && source.startsWith('**', i)) {
      flush();
      bold = !bold;
      i += 2;
    } else if (char == '*') {
      flush();
      italic = !italic;
      i += 1;
    } else if (char == '`') {
      final end = source.indexOf('`', i + 1);
      if (end < 0) {
        buffer.write(char);
        i += 1;
      } else {
        flush();
        runs.add(InlineRun(source.substring(i + 1, end), bold: bold, italic: italic, code: true));
        i = end + 1;
      }
    } else if (char == '[') {
      final close = source.indexOf('](', i + 1);
      final end = close < 0 ? -1 : source.indexOf(')', close + 2);
      if (close < 0 || end < 0) {
        buffer.write(char);
        i += 1;
      } else {
        flush();
        final url = source.substring(close + 2, end).trim();
        for (final run in parseInline(source.substring(i + 1, close))) {
          runs.add(InlineRun(run.text, bold: run.bold || bold, italic: run.italic || italic, code: run.code, url: url));
        }
        i = end + 1;
      }
    } else {
      buffer.write(char);
      i += 1;
    }
  }
  flush();
  return runs;
}

/// The plain text of [source] with the markup taken out; what a screen reader
/// reads and what tests compare against.
String plainText(String source) => parseInline(source).map((run) => run.text).join();

/// Body text with inline markup: bold, italic, code and links in the project
/// page's type (board 01). Links open in a new tab and turn cobalt on hover.
class RichProse extends StatefulWidget {
  const RichProse(this.markup, {super.key, required this.style, this.textAlign});

  final String markup;

  /// The text style of the paragraph; the runs add weight, slant and colour.
  final TextStyle style;
  final TextAlign? textAlign;

  @override
  State<RichProse> createState() => _RichProseState();
}

class _RichProseState extends State<RichProse> {
  final List<TapGestureRecognizer> _recognizers = [];
  int? _hovered;

  @override
  void dispose() {
    _disposeRecognizers();
    super.dispose();
  }

  void _disposeRecognizers() {
    for (final recognizer in _recognizers) {
      recognizer.dispose();
    }
    _recognizers.clear();
  }

  List<InlineSpan> _spans(List<InlineRun> runs) {
    _disposeRecognizers();
    final base = widget.style;
    final fontSize = base.fontSize ?? 18;
    final spans = <InlineSpan>[];
    for (final (index, run) in runs.indexed) {
      final url = run.url;
      var style = TextStyle(
        fontWeight: run.bold ? FontWeight.w600 : null,
        fontStyle: run.italic ? FontStyle.italic : null,
        color: run.bold ? AppColors.ink : null,
      );
      if (run.code) {
        spans.add(
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: _Code(run.text, fontSize: fontSize * .8, link: url != null),
          ),
        );
        continue;
      }
      if (url != null) {
        final hovered = _hovered == index;
        final recognizer = TapGestureRecognizer()..onTap = () => openUrl(url);
        _recognizers.add(recognizer);
        style = style.copyWith(
          color: hovered ? AppColors.cobalt : AppColors.ink,
          decoration: TextDecoration.underline,
          decorationColor: AppColors.cobalt,
          decorationThickness: 2,
        );
        spans.add(
          TextSpan(
            text: run.text,
            style: style,
            recognizer: recognizer,
            mouseCursor: SystemMouseCursors.click,
            onEnter: (_) => setState(() => _hovered = index),
            onExit: (_) => setState(() => _hovered = null),
            semanticsLabel: run.text,
          ),
        );
      } else {
        spans.add(TextSpan(text: run.text, style: style));
      }
    }
    return spans;
  }

  @override
  Widget build(BuildContext context) {
    final runs = parseInline(widget.markup);
    return Text.rich(
      TextSpan(style: widget.style, children: _spans(runs)),
      textAlign: widget.textAlign,
    );
  }
}

/// Inline code: DM Mono on a chip-coloured pill.
class _Code extends StatelessWidget {
  const _Code(this.text, {required this.fontSize, required this.link});

  final String text;
  final double fontSize;
  final bool link;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: AppColors.chip, borderRadius: BorderRadius.circular(6)),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      child: Text(text, style: AppText.mono(fontSize, color: link ? AppColors.cobalt : AppColors.ink, height: 1.3)),
    ),
  );
}
