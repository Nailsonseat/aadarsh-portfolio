import 'package:flutter/painting.dart';

/// Languages the code section colours. Anything else is shown as plain text.
enum CodeLanguage {
  dart,
  python,
  javascript,
  typescript,
  json,
  yaml,
  sql,
  bash,
  cpp,
  plain;

  /// The language a file name suggests ("vault.dart" is Dart).
  static CodeLanguage fromFileName(String name) {
    final dot = name.lastIndexOf('.');
    final extension = (dot < 0 ? name : name.substring(dot + 1)).toLowerCase();
    return switch (extension) {
      'dart' => dart,
      'py' => python,
      'js' || 'mjs' || 'cjs' || 'jsx' => javascript,
      'ts' || 'tsx' => typescript,
      'json' => json,
      'yaml' || 'yml' => yaml,
      'sql' => sql,
      'sh' || 'bash' || 'zsh' => bash,
      'c' || 'cc' || 'cpp' || 'cxx' || 'h' || 'hpp' => cpp,
      _ => plain,
    };
  }
}

enum CodeTokenKind { plain, keyword, string, comment, number, type, key }

/// A run of source text of one [kind].
class CodeToken {
  const CodeToken(this.kind, this.text);

  final CodeTokenKind kind;
  final String text;

  @override
  String toString() => '${kind.name}(${text.replaceAll('\n', r'\n')})';
}

const _dartKeywords =
    'abstract as assert async await break case catch class const continue covariant default deferred do dynamic '
    'else enum export extends extension external factory false final finally for Function get hide if implements '
    'import in interface is late library mixin new null on operator part required rethrow return sealed set show '
    'static super switch sync this throw true try typedef var void when while with yield';

const _pythonKeywords =
    'and as assert async await break class continue def del elif else except False finally for from global if '
    'import in is lambda None nonlocal not or pass raise return self True try while with yield';

const _jsKeywords =
    'async await break case catch class const continue debugger default delete do else export extends false '
    'finally for from function if import in instanceof let new null of return static super switch this throw true '
    'try typeof undefined var void while with yield';

const _tsKeywords =
    '$_jsKeywords abstract as declare enum implements interface keyof namespace private protected public readonly '
    'type';

const _sqlKeywords =
    'select from where join left right inner outer on group by order having limit offset insert into values update '
    'set delete create table alter drop index primary key foreign references not null and or as distinct union all '
    'case when then else end in is like between default unique check constraint exists';

const _bashKeywords =
    'if then else elif fi for while until do done case esac function in echo cd export source return exit set unset '
    'local readonly sudo';

const _cppKeywords =
    'alignas auto bool break case catch char class const constexpr continue default delete do double else enum '
    'explicit extern false float for friend if inline int long namespace new noexcept nullptr operator private '
    'protected public return short signed sizeof static struct switch template this throw true try typedef '
    'typename union unsigned using virtual void volatile while std';

typedef _Rule = (CodeTokenKind, String);

String _words(String list) => '\\b(?:${list.split(' ').join('|')})\\b';

const _slashComments = r'//[^\n]*|/\*[\s\S]*?\*/';
const _hashComment = r'#[^\n]*';
const _quotedStrings =
    r'"(?:\\.|[^"\\\n])*"|'
    r"'(?:\\.|[^'\\\n])*'";
const _numbers = r'\b0x[0-9a-fA-F]+\b|\b\d+(?:\.\d+)?(?:[eE][+-]?\d+)?\b';
const _typeNames = r'\b[A-Z][A-Za-z0-9_]*\b';

/// Rules in priority order: at each position the first rule that matches wins.
List<_Rule> _rules(CodeLanguage language) => switch (language) {
  CodeLanguage.dart => [
    (CodeTokenKind.comment, _slashComments),
    (
      CodeTokenKind.string,
      r"'''[\s\S]*?'''|"
          r'"""[\s\S]*?"""|'
          '$_quotedStrings',
    ),
    (CodeTokenKind.keyword, _words(_dartKeywords)),
    (CodeTokenKind.number, _numbers),
    (CodeTokenKind.type, _typeNames),
  ],
  CodeLanguage.python => [
    (CodeTokenKind.comment, _hashComment),
    (
      CodeTokenKind.string,
      r"'''[\s\S]*?'''|"
          r'"""[\s\S]*?"""|'
          '$_quotedStrings',
    ),
    (CodeTokenKind.keyword, _words(_pythonKeywords)),
    (CodeTokenKind.number, _numbers),
    (CodeTokenKind.type, _typeNames),
  ],
  CodeLanguage.javascript || CodeLanguage.typescript => [
    (CodeTokenKind.comment, _slashComments),
    (
      CodeTokenKind.string,
      '$_quotedStrings|'
          r'`(?:\\.|[^`\\])*`',
    ),
    (CodeTokenKind.keyword, _words(language == CodeLanguage.typescript ? _tsKeywords : _jsKeywords)),
    (CodeTokenKind.number, _numbers),
    (CodeTokenKind.type, _typeNames),
  ],
  CodeLanguage.json => [
    (CodeTokenKind.key, r'"(?:\\.|[^"\\\n])*"(?=\s*:)'),
    (CodeTokenKind.string, r'"(?:\\.|[^"\\\n])*"'),
    (CodeTokenKind.keyword, _words('true false null')),
    (CodeTokenKind.number, r'-?\b\d+(?:\.\d+)?(?:[eE][+-]?\d+)?\b'),
  ],
  CodeLanguage.yaml => [
    (CodeTokenKind.comment, _hashComment),
    (CodeTokenKind.key, r'(?<=^[ \t]*(?:-[ \t]+)?)[\w.\-/]+(?=[ \t]*:)'),
    (CodeTokenKind.string, _quotedStrings),
    (CodeTokenKind.keyword, _words('true false null yes no')),
    (CodeTokenKind.number, _numbers),
  ],
  CodeLanguage.sql => [
    (CodeTokenKind.comment, r'--[^\n]*|/\*[\s\S]*?\*/'),
    (CodeTokenKind.string, r"'(?:''|[^'])*'"),
    (CodeTokenKind.keyword, _words(_sqlKeywords)),
    (CodeTokenKind.number, _numbers),
  ],
  CodeLanguage.bash => [
    (CodeTokenKind.comment, r'(?<![$\w])#[^\n]*'),
    (CodeTokenKind.string, _quotedStrings),
    (CodeTokenKind.type, r'\$\{[^}\n]*\}|\$[A-Za-z_]\w*|\$[0-9?!#@*$]'),
    (CodeTokenKind.keyword, _words(_bashKeywords)),
    (CodeTokenKind.number, _numbers),
  ],
  CodeLanguage.cpp => [
    (CodeTokenKind.comment, _slashComments),
    (CodeTokenKind.keyword, r'^[ \t]*#[ \t]*\w+'),
    (CodeTokenKind.string, _quotedStrings),
    (CodeTokenKind.keyword, _words(_cppKeywords)),
    (CodeTokenKind.number, _numbers),
    (CodeTokenKind.type, _typeNames),
  ],
  CodeLanguage.plain => const [],
};

final Map<CodeLanguage, RegExp> _grammars = {};

RegExp _grammar(CodeLanguage language) => _grammars.putIfAbsent(language, () {
  final rules = _rules(language);
  return RegExp(rules.map((r) => '(${r.$2})').join('|'), multiLine: true, caseSensitive: language != CodeLanguage.sql);
});

/// Splits [code] into coloured runs. Joining the tokens' text gives [code]
/// back unchanged.
List<CodeToken> tokenizeCode(String code, CodeLanguage language) {
  final rules = _rules(language);
  if (rules.isEmpty || code.isEmpty) return [CodeToken(CodeTokenKind.plain, code)];
  final tokens = <CodeToken>[];
  var cursor = 0;
  for (final match in _grammar(language).allMatches(code)) {
    if (match.end == match.start) continue;
    if (match.start > cursor) tokens.add(CodeToken(CodeTokenKind.plain, code.substring(cursor, match.start)));
    var kind = CodeTokenKind.plain;
    for (var i = 0; i < rules.length; i++) {
      if (match.group(i + 1) != null) {
        kind = rules[i].$1;
        break;
      }
    }
    tokens.add(CodeToken(kind, match.group(0)!));
    cursor = match.end;
  }
  if (cursor < code.length) tokens.add(CodeToken(CodeTokenKind.plain, code.substring(cursor)));
  return tokens;
}

/// Colours of the code card, from the paint chips on a dark ground.
abstract final class CodeColors {
  static const Color background = Color(0xFF16161D);
  static const Color tabBar = Color(0xFF202028);
  static const Color text = Color(0xFFE8EAED);
  static const Color tabText = Color(0xFF9AA3AE);
  static const Color keyword = Color(0xFF9EFFDD);
  static const Color string = Color(0xFFFFE98C);
  static const Color number = Color(0xFFFFAD99);
  static const Color type = Color(0xFFC3DBF7);
  static const Color comment = Color(0xFF9AA3AE);

  static Color of(CodeTokenKind kind) => switch (kind) {
    CodeTokenKind.plain => text,
    CodeTokenKind.keyword => keyword,
    CodeTokenKind.string => string,
    CodeTokenKind.number => number,
    CodeTokenKind.type || CodeTokenKind.key => type,
    CodeTokenKind.comment => comment,
  };
}

/// [code] as coloured text spans in [base] style.
TextSpan highlightCode(String code, CodeLanguage language, TextStyle base) => TextSpan(
  style: base,
  children: [
    for (final token in tokenizeCode(code, language))
      TextSpan(
        text: token.text,
        style: token.kind == CodeTokenKind.plain ? null : TextStyle(color: CodeColors.of(token.kind)),
      ),
  ],
);
