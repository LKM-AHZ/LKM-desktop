/// The markdown ⇄ Island Editor [Document] bridge with LKM inline syntaxes.
///
/// `markdownToEditorDocument` and `editorDocumentToMarkdown` are the two
/// functions every LKM client uses to enter/exit the editor world.
///
/// LKM's own inline syntaxes (`@mention`, `==highlight==`, `=!spoiler!=`,
/// `:sticker:`) are kept intact by a text-level pass: after the standard
/// Island Editor markdown decode, every plain text insert is re-scanned with the
/// LKM regexes and split into attributed runs ([InlineKeys]); before
/// encode, attributed runs are re-written to their markdown markers. This
/// works on the delta level, so it survives every block type the standard
/// pipeline supports and needs no upstream hooks.
library;

import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:island_editor/island_editor.dart';

import 'blocks/code_block.dart';
import 'blocks/highlight_spoiler_syntaxes.dart';
import 'blocks/image_block.dart';

const _deepEquality = DeepCollectionEquality();

/// Decodes LKM markdown into an editor [Document].
Document markdownToEditorDocument(String markdown) {
  final document = markdownToDocument(
    markdown,
    markdownParsers: const [
      CodeBlockParser(),
      ImageBlockMarkdownParser(),
    ],
  );
  _applyInlineSyntaxToDocument(document);
  return document;
}

/// Encodes an editor [Document] back to LKM markdown.
///
/// [customParsers] lets a host register encoders for its own custom blocks;
/// LKM inline attributes are always handled.
///
/// Blocks are joined here rather than by the Island Editor codec, whose parsers
/// are inconsistent about trailing newlines (paragraphs, quotes and lists
/// emit one, headings, images and tables only when another node follows, and
/// a divider always emits `---\n`). Concatenating those puts a divider
/// directly under the previous line, where `---` is a setext underline and
/// turns the paragraph above it into a heading. Joining with a blank line
/// keeps every block distinct, while consecutive list items stay tight.
String editorDocumentToMarkdown(
  Document document, {
  List<NodeParser> customParsers = const [],
}) {
  final rewritten = _applyInlineAttributesToMarkers(document);
  final encoder = DocumentMarkdownEncoder(
    parsers: [
      ...customParsers,
      const TextNodeParser(),
      const BulletedListNodeParser(),
      const NumberedListNodeParser(),
      const TodoListNodeParser(),
      const QuoteNodeParser(),
      const CodeBlockNodeParser(),
      const HeadingNodeParser(),
      // Before the stock parser: ours writes alt/caption/layout metadata.
      const ImageBlockNodeParser(),
      const ImageNodeParser(),
      const TableNodeParser(),
      const DividerNodeParser(),
    ],
  );

  final nodes = rewritten.root.children.toList(growable: false);
  final buffer = StringBuffer();
  for (var i = 0; i < nodes.length; i++) {
    final block = encoder
        .convertNodes([nodes[i]])
        .replaceAll(RegExp(r'\n+$'), '');
    if (i > 0) {
      buffer.write(_isTightListPair(nodes[i - 1], nodes[i]) ? '\n' : '\n\n');
    }
    buffer.write(block);
  }
  return buffer.toString();
}

/// Two neighbouring list items of the same kind render as one tight list;
/// a blank line between them would split it into separate lists.
bool _isTightListPair(Node previous, Node next) {
  if (previous.type != next.type) return false;
  return next.type == BulletedListBlockKeys.type ||
      next.type == NumberedListBlockKeys.type ||
      next.type == TodoListBlockKeys.type;
}

/// Returns a copy of [document] whose deltas carry the LKM markers
/// (`==…==`, `=!…!=`, `:…:`) as plain text, so the standard markdown
/// encoder writes them out verbatim. Mentions already store the `@alias`
/// as the run text and need no rewriting.
Document _applyInlineAttributesToMarkers(Document document) {
  if (!_hasInlineAttributes(document.root)) {
    return document;
  }
  final copy = Document.fromJson({
    'document': document.root.toJson(),
  });
  _rewriteSubtree(copy.root);
  return copy;
}

bool _hasInlineAttributes(Node node) {
  if (node.type != 'code') {
    final delta = node.delta;
    if (delta != null) {
      for (final op in delta) {
        final attrs = op.attributes;
        if (attrs != null &&
            (attrs[InlineKeys.mention] is String ||
                attrs[InlineKeys.sticker] is String ||
                attrs[InlineKeys.highlight] == true ||
                attrs[InlineKeys.spoiler] == true)) {
          return true;
        }
      }
    }
  }
  for (final child in node.children) {
    if (_hasInlineAttributes(child)) return true;
  }
  return false;
}

void _rewriteSubtree(Node node) {
  if (node.type != 'code') {
    final delta = node.delta;
    if (delta != null) {
      final rewritten = _markersFromAttributes(delta);
      if (rewritten != delta) {
        node.updateAttributes({'delta': rewritten.toJson()});
      }
    }
  }
  for (final child in node.children.toList(growable: false)) {
    _rewriteSubtree(child);
  }
}

Delta _markersFromAttributes(Delta delta) {
  final result = Delta();
  for (final op in delta.toList()) {
    final data = op.data;
    final attributes = op.attributes;
    if (data is! String || attributes == null) {
      result.add(op);
      continue;
    }
    final mention = attributes[InlineKeys.mention];
    final sticker = attributes[InlineKeys.sticker];
    final highlight = attributes[InlineKeys.highlight] == true;
    final spoiler = attributes[InlineKeys.spoiler] == true;

    if (mention is String) {
      // The run text is the `@alias` itself; nothing to wrap.
      result.insert(data);
      continue;
    }
    if (sticker is String) {
      result.insert(':$sticker:', attributes: _withoutInlineAttributes(attributes));
      continue;
    }
    if (spoiler) {
      result.insert('=!$data!=', attributes: _withoutInlineAttributes(attributes));
      continue;
    }
    if (highlight) {
      result.insert('==$data==', attributes: _withoutInlineAttributes(attributes));
      continue;
    }
    result.add(op);
  }
  return result;
}

Attributes _withoutInlineAttributes(Attributes attributes) {
  final copy = {...attributes};
  for (final key in InlineKeys.all) {
    copy.remove(key);
  }
  return copy;
}

// --- Decode pass ---------------------------------------------------------

/// Re-scans every text-bearing node's delta and splits plain runs into
/// LKM-attributed inserts. Runs once per document decode; block deltas
/// (code fences) are skipped — the code block stores raw text.
void _applyInlineSyntaxToDocument(Document document) {
  for (final node in document.root.children.toList(growable: false)) {
    _applyToSubtree(node);
  }
}

void _applyToSubtree(Node node) {
  if (node.type == 'code') return;
  final delta = node.delta;
  if (delta != null) {
    node.updateAttributes({
      'delta': _splitDelta(delta).toJson(),
    });
  }
  for (final child in node.children.toList(growable: false)) {
    _applyToSubtree(child);
  }
}

Delta _splitDelta(Delta delta) {
  final result = Delta();
  for (final op in delta.toList()) {
    final data = op.data;
    if (data is! String) {
      result.add(op);
      continue;
    }
    result.addAll(_splitText(data, op.attributes ?? const {}));
  }
  return result;
}

/// Normalizes one node in place: splits any plain run containing a LKM
/// marker into attributed runs. Exposed for the live typing rule, which
/// re-applies it after every transaction so `@mention`, `:pack+slug:`,
/// `==highlight==` and `=!spoiler!=` render as they are typed or inserted
/// instead of only after a document reload.
///
/// No-op for code blocks, which keep raw text, and for nodes already
/// annotated (their attributes survive because [_splitText] preserves the
/// base attributes without duplicating LKM keys).
///
/// Returns whether the node's text changed. Callers that run this while the
/// platform IME is attached must re-sync the IME when it did: the markers are
/// removed from the document, so the IME's own copy of the text is longer and
/// every later delta it sends would land at the wrong offset.
bool normalizeInlineNode(Node node) {
  if (node.type == 'code') return false;
  final delta = node.delta;
  if (delta == null) return false;
  final split = _splitDelta(delta);
  final splitJson = split.toJson();
  final deltaJson = delta.toJson();
  if (_deepEquality.equals(splitJson, deltaJson)) return false;
  node.updateAttributes({'delta': splitJson});
  return true;
}

/// Splits [text] into plain and LKM-attributed inserts, preserving the
/// surrounding [base] attributes (bold, code, …) on every piece.
Iterable<TextOperation> _splitText(String text, Attributes base) sync* {
  var index = 0;
  while (index < text.length) {
    final match = _startMatch(text, index);
    if (match == null) {
      yield TextInsert(
        text.substring(index),
        attributes: base.isEmpty ? null : base,
      );
      return;
    }

    if (match.start > index) {
      final plain = text.substring(index, match.start);
      yield TextInsert(plain, attributes: base.isEmpty ? null : base);
    }

    switch (match.kind) {
      case RunKind.sticker:
        yield TextInsert(
          match.text,
          attributes: {...base, InlineKeys.sticker: match.text.substring(1, match.text.length - 1)},
        );
      case RunKind.spoiler:
        yield TextInsert(
          match.inner!,
          attributes: {...base, InlineKeys.spoiler: true},
        );
      case RunKind.highlight:
        yield TextInsert(
          match.inner!,
          attributes: {...base, InlineKeys.highlight: true},
        );
      case RunKind.mention:
        final alias = match.text;
        final parts = alias.substring(1).split('/');
        final type = switch (parts.length == 1 ? 'u' : parts.first) {
          'u' => 'accounts',
          'r' => 'realms',
          'p' => 'publishers',
          _ => '',
        };
        yield TextInsert(
          alias,
          attributes: {
            ...base,
            InlineKeys.mention: jsonEncode({'alias': alias, 'type': type}),
          },
        );
    }
    index = match.end;
  }
}

enum RunKind { sticker, spoiler, highlight, mention }

/// One matched LKM inline run inside a text insert.
class _RunMatch {
  const _RunMatch({
    required this.kind,
    required this.start,
    required this.end,
    required this.text,
    this.inner,
  });

  final RunKind kind;
  final int start;
  final int end;

  /// The full matched source text (written back verbatim on export).
  final String text;

  /// The content between the markers for spoiler/highlight.
  final String? inner;

}

const _mentionBoundary = r'[^A-Za-z0-9._%+\-/\[]';

/// Finds the first LKM run at or after [start] in [text].
_RunMatch? _startMatch(String text, int start) {
  final scanners = <RunKind, RegExp>{
    RunKind.sticker: RegExp(r':[a-z0-9_]+\+[a-z0-9_\-]+:'),
    RunKind.spoiler: RegExp(r'=![^!]+!='),
    RunKind.highlight: RegExp(r'==[^=]+=='),
    RunKind.mention: RegExp(r'@[A-Za-z0-9_./\-]+'),
  };

  _RunMatch? best;
  for (final entry in scanners.entries) {
    for (var i = start; i < text.length; i++) {
      final match = entry.value.matchAsPrefix(text, i);
      if (match == null) continue;
      if (entry.key == RunKind.mention && i > 0) {
        // Mentions need a non-word boundary before the '@'.
        if (!RegExp(_mentionBoundary).hasMatch(text[i - 1])) continue;
      }
      final candidate = _RunMatch(
        kind: entry.key,
        start: i,
        end: match.end,
        text: match.group(0)!,
      );
      if (best == null || candidate.start < best.start) {
        best = candidate;
      }
      break;
    }
  }
  if (best == null) return null;
  return switch (best.kind) {
    RunKind.spoiler => _RunMatch(
        kind: best.kind,
        start: best.start,
        end: best.end,
        text: best.text,
        inner: best.text.substring(2, best.text.length - 2),
      ),
    RunKind.highlight => _RunMatch(
        kind: best.kind,
        start: best.start,
        end: best.end,
        text: best.text,
        inner: best.text.substring(2, best.text.length - 2),
      ),
    _ => best,
  };
}
