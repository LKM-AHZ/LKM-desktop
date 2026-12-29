/// LKM's own inline markdown syntaxes for the Island Editor bridge.
///
/// These are the syntaxes lkm's renderer (`MarkdownTextContent`) already
/// supports; registering them with the editor's markdown codec keeps the
/// editor and the published post in agreement:
///
/// - `@user`, `@r/realm`, `@p/publisher` → `mention` attribute
/// - `==text==` → `highlight` attribute (rendered as background color)
/// - `=!text!=` → `spoiler` attribute
/// - `:pack+slug:` → `sticker` attribute
library;

import 'package:markdown/markdown.dart' as md;

/// Attribute keys used inside editor deltas for LKM-specific inline runs.
///
/// They flow through `textSpanDecoratorForCustomAttributes` for rendering
/// and through [markdownToEditorDocument]/[editorDocumentToMarkdown] for the
/// markdown round-trip.
class InlineKeys {
  InlineKeys._();

  /// `@alias` — value: the alias without the `@` (`u/xxx`, `r/realm`, …).
  static const mention = 'mention';

  /// `==text==` — value: always `true`.
  static const highlight = 'highlight';

  /// `=!text!=` — value: always `true`.
  static const spoiler = 'spoiler';

  /// `:pack+slug:` — value: the slug (`pack+slug`).
  static const sticker = 'sticker';

  /// All LKM attribute keys.
  static const List<String> all = [
    mention,
    highlight,
    spoiler,
    sticker,
  ];
}

/// The `@mention` syntax. The match carries the alias (without `@`) and a
/// resolved type (`accounts` / `realms` / `publishers`) mirroring the
/// renderer's `mention-chip`.
class MentionInlineSyntax extends md.InlineSyntax {
  MentionInlineSyntax()
    : super(r'(^|[^A-Za-z0-9._%+\-/\[])(@[-A-Za-z0-9_./]+)');

  @override
  bool onMatch(md.InlineParser parser, Match match) {
    final prefix = match[1] ?? '';
    final alias = match[2]!;
    if (prefix.isNotEmpty) parser.addNode(md.Text(prefix));

    final parts = alias.substring(1).split('/');
    final type = switch (parts.length == 1 ? 'u' : parts.first) {
      'u' => 'accounts',
      'r' => 'realms',
      'p' => 'publishers',
      _ => '',
    };
    final element = md.Element('mention-tag', [md.Text(alias)])
      ..attributes['alias'] = alias.substring(1)
      ..attributes['type'] = type;
    parser.addNode(element);
    return true;
  }
}

/// The `==highlight==` syntax.
class HighlightInlineSyntax extends md.InlineSyntax {
  HighlightInlineSyntax() : super(r'==([^=]+)==');

  @override
  bool onMatch(md.InlineParser parser, Match match) {
    parser.addNode(
      md.Element('highlight-tag', [md.Text(match[1]!)]),
    );
    return true;
  }
}

/// The `=!spoiler!=` syntax.
class SpoilerInlineSyntax extends md.InlineSyntax {
  SpoilerInlineSyntax() : super(r'=!([^!]+)!=');

  @override
  bool onMatch(md.InlineParser parser, Match match) {
    parser.addNode(md.Element('spoiler-tag', [md.Text(match[1]!)]));
    return true;
  }
}

/// The `:pack+slug:` sticker syntax.
class StickerInlineSyntax extends md.InlineSyntax {
  StickerInlineSyntax() : super(r':([a-z0-9_]+\+[a-z0-9_\-]+):');

  @override
  bool onMatch(md.InlineParser parser, Match match) {
    final element = md.Element('sticker-tag', [md.Text(match[0]!)])
      ..attributes['slug'] = match[1]!;
    parser.addNode(element);
    return true;
  }
}

/// All LKM inline syntaxes, in registration order (spoiler before
/// highlight so `=!x!=` is never read as `=` + `!x!`).
List<md.InlineSyntax> inlineSyntaxes() => [
      StickerInlineSyntax(),
      SpoilerInlineSyntax(),
      HighlightInlineSyntax(),
      MentionInlineSyntax(),
    ];
