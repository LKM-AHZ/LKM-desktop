/// Lightweight, zero-dependency syntax highlighter for [SolarCodeBlockWidget].
///
/// Produces a [TextSpan] whose concatenated plain text is guaranteed to match
/// the input [source] character-for-character so [IslandRichText] cursor
/// geometry, selection, copy/paste, and IME stay exact.
library;

import 'package:flutter/material.dart';

/// Supported languages shown in the code block language autocomplete.
const List<({String id, String label})> kSolarCodeLanguages = [
  (id: '', label: 'Plain Text'),
  (id: 'dart', label: 'Dart'),
  (id: 'javascript', label: 'JavaScript'),
  (id: 'typescript', label: 'TypeScript'),
  (id: 'python', label: 'Python'),
  (id: 'rust', label: 'Rust'),
  (id: 'go', label: 'Go'),
  (id: 'swift', label: 'Swift'),
  (id: 'kotlin', label: 'Kotlin'),
  (id: 'java', label: 'Java'),
  (id: 'cpp', label: 'C / C++'),
  (id: 'csharp', label: 'C#'),
  (id: 'php', label: 'PHP'),
  (id: 'ruby', label: 'Ruby'),
  (id: 'lua', label: 'Lua'),
  (id: 'zig', label: 'Zig'),
  (id: 'json', label: 'JSON'),
  (id: 'yaml', label: 'YAML'),
  (id: 'toml', label: 'TOML'),
  (id: 'bash', label: 'Bash'),
  (id: 'sql', label: 'SQL'),
  (id: 'graphql', label: 'GraphQL'),
  (id: 'html', label: 'HTML'),
  (id: 'css', label: 'CSS'),
  (id: 'markdown', label: 'Markdown'),
  (id: 'dockerfile', label: 'Dockerfile'),
  (id: 'diff', label: 'Diff'),
];

/// Returns the human-readable label for a language identifier.
String solarCodeLanguageLabel(String? raw) {
  final trimmed = (raw ?? '').trim();
  if (trimmed.isEmpty) return 'Plain Text';
  final normalized = normalizeSolarCodeLanguage(trimmed);
  for (final entry in kSolarCodeLanguages) {
    if (entry.id == normalized) return entry.label;
  }
  return trimmed;
}

/// Normalizes common language aliases (e.g. `js` → `javascript`, `py` → `python`).
String normalizeSolarCodeLanguage(String? raw) {
  final lower = (raw ?? '').trim().toLowerCase();
  return switch (lower) {
    'js' || 'jsx' || 'mjs' || 'cjs' => 'javascript',
    'ts' || 'tsx' => 'typescript',
    'py' || 'python3' => 'python',
    'rs' => 'rust',
    'golang' => 'go',
    'kt' || 'kts' => 'kotlin',
    'c' || 'c++' || 'cc' || 'cxx' || 'h' || 'hpp' => 'cpp',
    'cs' || 'c#' => 'csharp',
    'yml' => 'yaml',
    'sh' || 'zsh' || 'shell' => 'bash',
    'xml' || 'svg' => 'html',
    'scss' || 'less' => 'css',
    _ => lower,
  };
}

class _SyntaxPalette {
  const _SyntaxPalette({
    required this.comment,
    required this.string,
    required this.keyword,
    required this.type,
    required this.number,
    required this.literal,
    required this.annotation,
    required this.property,
  });

  final Color comment;
  final Color string;
  final Color keyword;
  final Color type;
  final Color number;
  final Color literal;
  final Color annotation;
  final Color property;

  static const light = _SyntaxPalette(
    comment: Color(0xFF6A737D),
    string: Color(0xFF22863A),
    keyword: Color(0xFFD73A49),
    type: Color(0xFF6F42C1),
    number: Color(0xFF005CC5),
    literal: Color(0xFF005CC5),
    annotation: Color(0xFFE36209),
    property: Color(0xFF005CC5),
  );

  static const dark = _SyntaxPalette(
    comment: Color(0xFF8B949E),
    string: Color(0xFFA5D6FF),
    keyword: Color(0xFFFF7B72),
    type: Color(0xFFD2A8FF),
    number: Color(0xFF79C0FF),
    literal: Color(0xFF79C0FF),
    annotation: Color(0xFFFFA657),
    property: Color(0xFF7EE787),
  );
}

const Set<String> _commonKeywords = {
  'if', 'else', 'for', 'while', 'do', 'switch', 'case', 'default', 'break',
  'continue', 'return', 'try', 'catch', 'finally', 'throw', 'new', 'class',
  'extends', 'implements', 'interface', 'abstract', 'enum', 'struct', 'type',
  'import', 'export', 'from', 'as', 'in', 'is', 'of', 'var', 'let', 'const',
  'final', 'static', 'void', 'async', 'await', 'yield', 'function', 'def',
  'fn', 'func', 'pub', 'private', 'protected', 'public', 'override', 'super',
  'this', 'self', 'package', 'module', 'namespace', 'using', 'with', 'match',
  'mut', 'impl', 'trait', 'where', 'select', 'insert', 'update', 'delete',
  'create', 'table', 'drop', 'alter', 'join', 'on', 'group', 'order', 'by',
  'limit', 'and', 'or', 'not', 'lambda', 'pass', 'raise', 'elif', 'except',
  'late', 'required', 'mixin', 'sealed', 'factory', 'get', 'set', 'defer',
  'go', 'chan', 'range', 'guard', 'protocol', 'extension', 'val', 'fun',
  'object', 'companion', 'data', 'when',
};

const Set<String> _literals = {
  'true', 'false', 'null', 'nil', 'none', 'None', 'True', 'False',
  'undefined', 'NaN', 'Infinity',
};

bool _usesHashComments(String lang) =>
    lang == 'python' || lang == 'yaml' || lang == 'bash';

bool _usesSqlComments(String lang) => lang == 'sql';

/// Highlights [source] for [language] using [baseStyle] and [brightness].
TextSpan highlightSolarCode(
  String source, {
  required String language,
  required TextStyle baseStyle,
  required Brightness brightness,
}) {
  if (source.isEmpty) {
    return TextSpan(text: '', style: baseStyle);
  }

  final lang = normalizeSolarCodeLanguage(language);
  final palette = brightness == Brightness.dark
      ? _SyntaxPalette.dark
      : _SyntaxPalette.light;

  final spans = <TextSpan>[];
  final plainBuf = StringBuffer();

  void flushPlain() {
    if (plainBuf.isNotEmpty) {
      spans.add(TextSpan(text: plainBuf.toString()));
      plainBuf.clear();
    }
  }

  void addStyled(String text, TextStyle style) {
    flushPlain();
    spans.add(TextSpan(text: text, style: style));
  }

  final len = source.length;
  var i = 0;

  while (i < len) {
    final ch = source[i];

    // 1. Block comments: /* ... */ or <!-- ... -->
    if (ch == '/' && i + 1 < len && source[i + 1] == '*') {
      final end = source.indexOf('*/', i + 2);
      final next = end == -1 ? len : end + 2;
      addStyled(
        source.substring(i, next),
        TextStyle(color: palette.comment, fontStyle: FontStyle.italic),
      );
      i = next;
      continue;
    }
    if (lang == 'html' && source.startsWith('<!--', i)) {
      final end = source.indexOf('-->', i + 4);
      final next = end == -1 ? len : end + 3;
      addStyled(
        source.substring(i, next),
        TextStyle(color: palette.comment, fontStyle: FontStyle.italic),
      );
      i = next;
      continue;
    }

    // 2. Line comments: // ..., # ..., -- ...
    final isSlashComment = ch == '/' && i + 1 < len && source[i + 1] == '/';
    final isHashComment = ch == '#' && (_usesHashComments(lang) || lang.isEmpty);
    final isSqlComment =
        _usesSqlComments(lang) && ch == '-' && i + 1 < len && source[i + 1] == '-';
    if (isSlashComment || isHashComment || isSqlComment) {
      final nl = source.indexOf('\n', i);
      final next = nl == -1 ? len : nl;
      addStyled(
        source.substring(i, next),
        TextStyle(color: palette.comment, fontStyle: FontStyle.italic),
      );
      i = next;
      continue;
    }

    // 3. Strings: triple-quoted or single/double/backtick quoted
    if (ch == '"' || ch == "'" || ch == '`') {
      final isTriple =
          (ch == '"' || ch == "'") &&
          i + 2 < len &&
          source[i + 1] == ch &&
          source[i + 2] == ch;
      var j = i + (isTriple ? 3 : 1);
      if (isTriple) {
        final marker = ch * 3;
        final end = source.indexOf(marker, j);
        j = end == -1 ? len : end + 3;
      } else {
        while (j < len) {
          final c = source[j];
          if (c == r'\' && j + 1 < len) {
            j += 2;
            continue;
          }
          if (c == ch) {
            j++;
            break;
          }
          if (c == '\n' && ch != '`') break;
          j++;
        }
      }
      final token = source.substring(i, j);
      // In JSON, quoted strings immediately followed by `:` are property keys.
      if (lang == 'json') {
        var look = j;
        while (look < len && (source[look] == ' ' || source[look] == '\t')) {
          look++;
        }
        if (look < len && source[look] == ':') {
          addStyled(token, TextStyle(color: palette.property));
          i = j;
          continue;
        }
      }
      addStyled(token, TextStyle(color: palette.string));
      i = j;
      continue;
    }

    // 4. HTML/XML tags: <tag or </tag
    if (lang == 'html' && ch == '<') {
      final tagMatch = RegExp(r'^<\/?[A-Za-z][A-Za-z0-9:\-]*').firstMatch(
        source.substring(i),
      );
      if (tagMatch != null) {
        final token = tagMatch.group(0)!;
        addStyled(token, TextStyle(color: palette.keyword));
        i += token.length;
        continue;
      }
    }

    // 5. Annotations / decorators: @override, @RoutePage
    if (ch == '@' && i + 1 < len && _isIdentStart(source.codeUnitAt(i + 1))) {
      var j = i + 2;
      while (j < len && _isIdentPart(source.codeUnitAt(j))) {
        j++;
      }
      addStyled(source.substring(i, j), TextStyle(color: palette.annotation));
      i = j;
      continue;
    }

    // 6. Numbers: hex, float, int
    if (_isDigit(source.codeUnitAt(i))) {
      var j = i;
      if (ch == '0' &&
          i + 1 < len &&
          (source[i + 1] == 'x' || source[i + 1] == 'X')) {
        j += 2;
        while (j < len && _isHexDigit(source.codeUnitAt(j))) {
          j++;
        }
      } else {
        while (j < len &&
            (_isDigit(source.codeUnitAt(j)) || source[j] == '_')) {
          j++;
        }
        if (j < len &&
            source[j] == '.' &&
            j + 1 < len &&
            _isDigit(source.codeUnitAt(j + 1))) {
          j++;
          while (j < len && _isDigit(source.codeUnitAt(j))) {
            j++;
          }
        }
      }
      addStyled(source.substring(i, j), TextStyle(color: palette.number));
      i = j;
      continue;
    }

    // 7. Identifiers, keywords, literals, types, YAML keys
    if (_isIdentStart(source.codeUnitAt(i))) {
      var j = i + 1;
      while (j < len && _isIdentPart(source.codeUnitAt(j))) {
        j++;
      }
      final word = source.substring(i, j);
      if (lang == 'yaml' && j < len && source[j] == ':') {
        addStyled(word, TextStyle(color: palette.property));
      } else if (_literals.contains(word)) {
        addStyled(word, TextStyle(color: palette.literal));
      } else if (_commonKeywords.contains(word) ||
          (lang == 'sql' && _commonKeywords.contains(word.toLowerCase()))) {
        addStyled(
          word,
          TextStyle(color: palette.keyword, fontWeight: FontWeight.w500),
        );
      } else if (word.length > 1 && _isUpper(word.codeUnitAt(0))) {
        addStyled(word, TextStyle(color: palette.type));
      } else {
        plainBuf.write(word);
      }
      i = j;
      continue;
    }

    plainBuf.write(ch);
    i++;
  }

  flushPlain();
  return TextSpan(style: baseStyle, children: spans);
}

bool _isDigit(int c) => c >= 0x30 && c <= 0x39;
bool _isUpper(int c) => c >= 0x41 && c <= 0x5A;
bool _isLower(int c) => c >= 0x61 && c <= 0x7A;
bool _isIdentStart(int c) => _isUpper(c) || _isLower(c) || c == 0x5F;
bool _isIdentPart(int c) => _isIdentStart(c) || _isDigit(c);
bool _isHexDigit(int c) =>
    _isDigit(c) || (c >= 0x41 && c <= 0x46) || (c >= 0x61 && c <= 0x66);
