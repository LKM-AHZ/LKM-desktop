import 'package:flutter_test/flutter_test.dart';
import 'package:island_editor/island_editor.dart';
import 'package:solar_network_foundation/src/solar_editor/blocks/solar_code_block.dart';
import 'package:solar_network_foundation/src/solar_editor/blocks/solar_highlight_spoiler_syntaxes.dart';
import 'package:solar_network_foundation/src/solar_editor/solar_markdown_codec.dart';

void main() {
  group('solar markdown codec', () {
    test('plain markdown round-trips through the editor document', () {
      const src = '# Title\n\nhello **world** and `code`\n\n> quoted';
      final document = solarMarkdownToDocument(src);
      expect(document.root.children, isNotEmpty);

      final out = solarDocumentToMarkdown(document);
      expect(out, contains('# Title'));
      expect(out, contains('**world**'));
      expect(out, contains('> quoted'));
    });

    test('mention becomes an attributed insert and round-trips', () {
      const src = 'hello @alice how are you';
      final document = solarMarkdownToDocument(src);
      final paragraph = document.root.children.first;
      final delta = paragraph.delta!;

      final mentionRun = delta.toList().firstWhere(
            (op) => op.attributes?.containsKey(SolarInlineKeys.mention) == true,
          );
      expect(mentionRun.data, '@alice');

      final out = solarDocumentToMarkdown(document);
      expect(out, contains('@alice'));
    });

    test('highlight and spoiler round-trip', () {
      const src = 'a ==marked== and =!hidden!= end';
      final document = solarMarkdownToDocument(src);
      final delta = document.root.children.first.delta!;

      expect(
        delta.toList().any(
              (op) => op.attributes?[SolarInlineKeys.highlight] == true &&
                  op.data == 'marked',
            ),
        isTrue,
      );
      expect(
        delta.toList().any(
              (op) => op.attributes?[SolarInlineKeys.spoiler] == true &&
                  op.data == 'hidden',
            ),
        isTrue,
      );

      final out = solarDocumentToMarkdown(document);
      expect(out, contains('==marked=='));
      expect(out, contains('=!hidden!='));
    });

    test('sticker round-trips with its slug', () {
      const src = 'nice :fire+red: sticker';
      final document = solarMarkdownToDocument(src);
      final delta = document.root.children.first.delta!;

      final stickerRun = delta.toList().firstWhere(
            (op) => op.attributes?.containsKey(SolarInlineKeys.sticker) == true,
          );
      expect(stickerRun.data, ':fire+red:');
      expect(stickerRun.attributes![SolarInlineKeys.sticker], 'fire+red');

      final out = solarDocumentToMarkdown(document);
      expect(out, contains(':fire+red:'));
    });

    test('solarNormalizeNode annotates text inserted after decode', () {
      // Typing (or a toolbar insert) puts the marker in as plain text; the
      // rule re-annotates it so the editor renders it without a reload.
      final document = solarMarkdownToDocument('hello ');
      final node = document.root.children.first;
      // Plain text lands in the delta exactly like a keystroke or toolbar
      // insert does; the normalizer then annotates it.
      final delta = node.delta!
        ..insert('ping @alice :fire+red: now');
      node.updateAttributes({'delta': delta.toJson()});
      solarNormalizeNode(node);

      final normalized = node.delta!;
      final mention = normalized.toList().firstWhere(
        (op) => op.attributes?.containsKey(SolarInlineKeys.mention) == true,
      );
      expect(mention.data, '@alice');
      final sticker = normalized.toList().firstWhere(
        (op) => op.attributes?.containsKey(SolarInlineKeys.sticker) == true,
      );
      expect(sticker.attributes![SolarInlineKeys.sticker], 'fire+red');

      final out = solarDocumentToMarkdown(document);
      expect(out, contains('@alice'));
      expect(out, contains(':fire+red:'));
    });

    test('solarNormalizeNode leaves already-annotated runs stable', () {
      // Re-normalizing is idempotent: markup in, same delta out, so the
      // per-transaction hook can run on every keystroke without churn.
      final document = solarMarkdownToDocument('hi @alice :fire+red:');
      final node = document.root.children.first;
      final before = node.delta!.toJson();
      solarNormalizeNode(node);
      expect(node.delta!.toJson(), before);
    });

    test('solar syntaxes inside bold keep both attributes', () {
      const src = '**bold ==inner==**';
      final document = solarMarkdownToDocument(src);
      final delta = document.root.children.first.delta!;

      final run = delta.toList().firstWhere(
            (op) => op.attributes?[SolarInlineKeys.highlight] == true,
          );
      expect(run.attributes![SolarInlineKeys.highlight], isTrue);
    });

    test('mentions inside lists and quotes survive', () {
      const src = '- item @bob here\n\n> quote @carol';
      final document = solarMarkdownToDocument(src);

      final out = solarDocumentToMarkdown(document);
      expect(out, contains('@bob'));
      expect(out, contains('@carol'));
    });

    test('blocks are separated by a blank line', () {
      // `---` directly under a paragraph is a setext heading underline, so a
      // missing blank line silently turns the block above into a heading.
      const src = 'paragraph\n\n---\n\nafter';
      final out = solarDocumentToMarkdown(solarMarkdownToDocument(src));
      expect(out, src);
      expect(out.contains('paragraph\n---'), isFalse);
    });

    test('a divider after a heading does not swallow it', () {
      const src = '# Title\n\n---\n\nbody';
      expect(solarDocumentToMarkdown(solarMarkdownToDocument(src)), src);
    });

    test('consecutive list items stay one tight list', () {
      final out = solarDocumentToMarkdown(
        solarMarkdownToDocument('- a\n- b\n- c'),
      );
      // Tight: no blank lines between items, so markdown reads them as one
      // list instead of three separate ones.
      expect(out.split('\n').where((l) => l.trim().isEmpty), isEmpty);
      expect(out, contains('* a'));
      expect(out, contains('* b'));
    });

    test('a list after a paragraph keeps its blank line', () {
      final out = solarDocumentToMarkdown(
        solarMarkdownToDocument('intro\n\n- a\n- b'),
      );
      expect(out, startsWith('intro\n\n'));
    });

    test('quote and image blocks stay separated', () {
      const src = '> quoted\n\n![alt](solian://files/1)';
      final out = solarDocumentToMarkdown(solarMarkdownToDocument(src));
      expect(out, contains('> quoted\n\n![alt](solian://files/1)'));
    });

    test('image alt, layout and caption round-trip through the title', () {
      const src =
          '![A cat](solian://files/1 "lkm:align=right;w=320;caption=Nice%20cat")';
      final document = solarMarkdownToDocument(src);
      final node = document.root.children.single;

      expect(node.type, ImageBlockKeys.type);
      expect(node.attributes[ImageBlockKeys.alt], 'A cat');
      expect(node.attributes[ImageBlockKeys.align], 'right');
      expect(node.attributes[ImageBlockKeys.width], 320.0);
      expect(node.attributes[ImageBlockKeys.caption], 'Nice cat');

      final out = solarDocumentToMarkdown(document);
      expect(out, contains('![A cat](solian://files/1 "lkm:'));
      // Second pass is stable (the encoder normalizes key order).
      expect(
        solarDocumentToMarkdown(solarMarkdownToDocument(out)),
        out,
      );
    });

    test('a plain markdown title is not mistaken for Solar metadata', () {
      const src = '![x](https://example.com/a.png "just a title")';
      final document = solarMarkdownToDocument(src);
      final node = document.root.children.single;

      expect(node.attributes[ImageBlockKeys.alt], 'x');
      expect(node.attributes[ImageBlockKeys.align], 'center');
      expect(node.attributes[ImageBlockKeys.caption], isNull);
    });

    test('fenced code decodes to a code node and round-trips', () {
      const src = '```dart\nvoid main() {\n  print("hi");\n}\n```';
      final document = solarMarkdownToDocument(src);
      final node = document.root.children.single;

      expect(node.type, SolarCodeBlockKeys.type);
      expect(node.attributes[SolarCodeBlockKeys.language], 'dart');
      expect(node.delta!.toPlainText(), 'void main() {\n  print("hi");\n}');
      expect(solarDocumentToMarkdown(document), src);
    });

    test('a language-less fence round-trips', () {
      const src = '```\nplain text\n```';
      final document = solarMarkdownToDocument(src);
      final node = document.root.children.single;

      expect(node.type, SolarCodeBlockKeys.type);
      expect(node.attributes[SolarCodeBlockKeys.language], '');
      expect(solarDocumentToMarkdown(document), src);
    });

    test('solar inline syntaxes stay literal inside a code block', () {
      const src = '```\nx ==hi== @alice :fire+red:\n```';
      final document = solarMarkdownToDocument(src);
      final node = document.root.children.single;

      // Code blocks are skipped by the inline pass, so the markers survive
      // verbatim instead of becoming highlight/mention/sticker runs.
      expect(node.delta!.toList().every((op) => op.attributes == null), isTrue);
      expect(node.delta!.toPlainText(), 'x ==hi== @alice :fire+red:');
      expect(solarDocumentToMarkdown(document), src);
    });
  });
}
