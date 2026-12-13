import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:html/dom.dart' as html_dom;
import 'package:html/parser.dart' as html_parser;
import 'package:xml/xml.dart';

import 'file_preview_types.dart';
import 'ole2_doc_parser.dart';

/// Pure-Dart file preview parser engine for Office documents (`.docx`, `.doc`,
/// `.pptx`, `.ppt`, `.xlsx`, `.xls`), OpenDocument (`.odt`, `.odp`, `.ods`),
/// Markdown (`.md`), CSV/TSV, RTF, Archives (`.zip`, `.tar`, `.gz`), JSON, XML,
/// YAML, HTML, source code, and plain text.
class FilePreviewEngine {
  static const int maxSpreadsheetRows = 500;
  static const int maxSpreadsheetCols = 64;
  static const int maxArchiveEntries = 1000;

  /// Parses [bytes] into a structured [FilePreviewDocument] based on [filename]
  /// and [mimeType]. Never throws on malformed input; falls back gracefully to
  /// [UnsupportedPreviewDocument] with an explanatory message.
  static FilePreviewDocument parseBytes({
    required Uint8List bytes,
    required String filename,
    required String mimeType,
  }) {
    final kind = detectFilePreviewKind(filename: filename, mimeType: mimeType);
    final ext = normalizedFileExtension(filename);

    try {
      return switch (kind) {
        FilePreviewKind.pdf => PdfPreviewDocument(
          bytes: bytes,
          sourceName: filename.isEmpty ? 'document.pdf' : filename,
        ),
        FilePreviewKind.markdown => MarkdownPreviewDocument(_decodeText(bytes)),
        FilePreviewKind.wordDocument => _parseWordDocument(bytes, ext),
        FilePreviewKind.presentation => _parsePresentation(bytes, ext),
        FilePreviewKind.spreadsheet => _parseSpreadsheet(bytes, ext, filename),
        FilePreviewKind.structuredData => _parseStructuredData(bytes, ext),
        FilePreviewKind.html => CodePreviewDocument(
          content: _decodeText(bytes),
          language: 'HTML',
        ),
        FilePreviewKind.archive => _parseArchive(bytes, ext),
        FilePreviewKind.code => CodePreviewDocument(
          content: _decodeText(bytes),
          language: ext.isEmpty ? 'CODE' : ext.toUpperCase(),
        ),
        FilePreviewKind.plainText => CodePreviewDocument(
          content: _decodeText(bytes),
          language: ext.isEmpty ? 'TXT' : ext.toUpperCase(),
        ),
        FilePreviewKind.unsupported => const UnsupportedPreviewDocument(
          'This file format does not support in-app preview.',
        ),
      };
    } catch (e) {
      return UnsupportedPreviewDocument('Could not parse file preview: $e');
    }
  }

  static bool _looksLikeZip(Uint8List bytes) =>
      bytes.length >= 4 &&
      bytes[0] == 0x50 &&
      bytes[1] == 0x4B &&
      (bytes[2] == 0x03 || bytes[2] == 0x05 || bytes[2] == 0x07);

  static bool _looksLikeRtf(Uint8List bytes) {
    if (bytes.length < 5) return false;
    return bytes[0] == 0x7B && // '{'
        bytes[1] == 0x5C && // '\'
        bytes[2] == 0x72 && // 'r'
        bytes[3] == 0x74 && // 't'
        bytes[4] == 0x66; // 'f'
  }

  static String _decodeText(Uint8List bytes) {
    if (bytes.length >= 3 &&
        bytes[0] == 0xEF &&
        bytes[1] == 0xBB &&
        bytes[2] == 0xBF) {
      return utf8.decode(bytes.sublist(3), allowMalformed: true);
    }
    return utf8.decode(bytes, allowMalformed: true);
  }

  // ---------------------------------------------------------------------------
  // Word / Rich text (.docx, .odt, .rtf, .doc)
  // ---------------------------------------------------------------------------

  static bool _looksLikeHtml(Uint8List bytes) {
    final probe = _decodeText(bytes.sublist(0, math.min(bytes.length, 512)))
        .trimLeft()
        .toLowerCase();
    return probe.startsWith('<!doctype html') ||
        probe.startsWith('<html') ||
        probe.startsWith('<head') ||
        probe.startsWith('<meta') ||
        probe.contains('<body');
  }

  static FilePreviewDocument _parseWordDocument(Uint8List bytes, String ext) {
    if (_looksLikeRtf(bytes) || ext == 'rtf') {
      return _parseRtf(bytes);
    }
    if (_looksLikeZip(bytes)) {
      final archive = ZipDecoder().decodeBytes(bytes);
      if (archive.findFile('word/document.xml') != null) {
        return _parseDocxArchive(archive);
      }
      if (archive.findFile('content.xml') != null) {
        return _parseOdtArchive(archive);
      }
    }
    if (!Ole2DocParser.isOle2CompoundFile(bytes) && _looksLikeHtml(bytes)) {
      return _parseHtmlDocument(bytes);
    }
    // Structured OLE2 Compound Binary (.doc) piece-table extraction.
    final oleResult = Ole2DocParser.tryParseDoc(bytes);
    if (oleResult != null) return oleResult;

    // Fallback for non-standard or truncated legacy binary .doc files.
    final extracted = _extractLegacyOfficeStrings(bytes);
    if (extracted.isEmpty) {
      return const UnsupportedPreviewDocument(
        'Legacy binary .doc file could not be extracted. Download or open in web preview.',
      );
    }
    return RichTextPreviewDocument(
      blocks: [
        for (final p in extracted)
          PreviewDocBlock(kind: PreviewDocBlockKind.paragraph, text: p),
      ],
      note:
          'Legacy .doc text preview — layout and formatting may be simplified.',
    );
  }

  static RichTextPreviewDocument _parseHtmlDocument(Uint8List bytes) {
    final doc = html_parser.parse(_decodeText(bytes));
    final root = doc.body ?? doc.documentElement;
    if (root == null) return const RichTextPreviewDocument(blocks: []);

    final blocks = <PreviewDocBlock>[];
    void walk(html_dom.Element el) {
      final tag = el.localName?.toLowerCase();
      if (tag == 'script' || tag == 'style' || tag == 'head') return;
      if (tag == 'h1' || tag == 'h2' || tag == 'h3' || tag == 'h4') {
        final t = el.text.replaceAll(RegExp(r'\s+'), ' ').trim();
        if (t.isNotEmpty) {
          final kind = tag == 'h1'
              ? PreviewDocBlockKind.heading1
              : (tag == 'h2'
                    ? PreviewDocBlockKind.heading2
                    : PreviewDocBlockKind.heading3);
          blocks.add(PreviewDocBlock(kind: kind, text: t));
        }
        return;
      }
      if (tag == 'li') {
        final t = el.text.replaceAll(RegExp(r'\s+'), ' ').trim();
        if (t.isNotEmpty) {
          blocks.add(PreviewDocBlock(kind: PreviewDocBlockKind.listItem, text: t));
        }
        return;
      }
      if (tag == 'table') {
        final rows = <List<String>>[];
        for (final tr in el.querySelectorAll('tr')) {
          final cells = tr
              .querySelectorAll('th, td')
              .map((c) => c.text.replaceAll(RegExp(r'\s+'), ' ').trim())
              .toList();
          if (cells.isNotEmpty) rows.add(cells);
        }
        if (rows.isNotEmpty) blocks.add(PreviewDocBlock.table(rows));
        return;
      }
      if (tag == 'p') {
        final t = el.text.replaceAll(RegExp(r'\s+'), ' ').trim();
        if (t.isNotEmpty) {
          blocks.add(PreviewDocBlock(kind: PreviewDocBlockKind.paragraph, text: t));
        }
        return;
      }
      if (el.children.isEmpty) {
        final t = el.text.replaceAll(RegExp(r'\s+'), ' ').trim();
        if (t.isNotEmpty) {
          blocks.add(PreviewDocBlock(kind: PreviewDocBlockKind.paragraph, text: t));
        }
        return;
      }
      for (final child in el.children) {
        walk(child);
      }
    }

    for (final child in root.children) {
      walk(child);
    }
    return RichTextPreviewDocument(blocks: blocks);
  }

  static RichTextPreviewDocument _parseDocxArchive(Archive archive) {
    final docFile = archive.findFile('word/document.xml');
    if (docFile == null) {
      return const RichTextPreviewDocument(blocks: []);
    }
    final xmlText = _decodeText(Uint8List.fromList(docFile.content as List<int>));
    final doc = XmlDocument.parse(xmlText);
    final body = doc.descendants
        .whereType<XmlElement>()
        .where((e) => e.localName == 'body')
        .firstOrNull;
    if (body == null) return const RichTextPreviewDocument(blocks: []);

    final blocks = <PreviewDocBlock>[];
    void collectContainer(XmlElement container) {
      for (final child in container.children.whereType<XmlElement>()) {
        if (child.localName == 'p') {
          final block = _parseDocxParagraph(child);
          if (block != null) blocks.add(block);
        } else if (child.localName == 'tbl') {
          final rows = _parseDocxTable(child);
          if (rows.isNotEmpty) blocks.add(PreviewDocBlock.table(rows));
        } else if (child.localName == 'sdt') {
          final content = child.children
              .whereType<XmlElement>()
              .where((e) => e.localName == 'sdtContent')
              .firstOrNull;
          if (content != null) collectContainer(content);
        }
      }
    }

    collectContainer(body);
    return RichTextPreviewDocument(blocks: blocks);
  }

  static PreviewDocBlock? _parseDocxParagraph(XmlElement p) {
    final runs = <PreviewTextRun>[];
    final buffer = StringBuffer();

    bool isToggleOn(XmlElement rPr, String name) {
      final el = rPr.children
          .whereType<XmlElement>()
          .where((e) => e.localName == name)
          .firstOrNull;
      if (el == null) return false;
      final val = el.attributes
          .where((a) => a.localName == 'val')
          .firstOrNull
          ?.value
          .toLowerCase();
      return val != '0' && val != 'false' && val != 'none';
    }

    void collectRuns(XmlElement parent) {
      for (final child in parent.children.whereType<XmlElement>()) {
        if (child.localName == 'r') {
          final rPr = child.children
              .whereType<XmlElement>()
              .where((e) => e.localName == 'rPr')
              .firstOrNull;
          final bold = rPr != null && isToggleOn(rPr, 'b');
          final italic = rPr != null && isToggleOn(rPr, 'i');
          final underline = rPr != null && isToggleOn(rPr, 'u');
          final strike =
              rPr != null && (isToggleOn(rPr, 'strike') || isToggleOn(rPr, 'dstrike'));
          double? fontSizePt;
          if (rPr != null) {
            final szVal = rPr.children
                .whereType<XmlElement>()
                .where((e) => e.localName == 'sz')
                .firstOrNull
                ?.attributes
                .where((a) => a.localName == 'val')
                .firstOrNull
                ?.value;
            final halfPts = szVal != null ? int.tryParse(szVal) : null;
            if (halfPts != null && halfPts >= 10 && halfPts <= 144) {
              fontSizePt = halfPts / 2.0;
            }
          }

          final runBuf = StringBuffer();
          for (final node in child.children.whereType<XmlElement>()) {
            if (node.localName == 't') {
              runBuf.write(node.innerText);
            } else if (node.localName == 'tab') {
              runBuf.write('\t');
            } else if (node.localName == 'br') {
              runBuf.write('\n');
            }
          }
          final runText = runBuf.toString();
          if (runText.isEmpty) continue;
          buffer.write(runText);

          final next = PreviewTextRun(
            text: runText,
            bold: bold,
            italic: italic,
            underline: underline,
            strikethrough: strike,
            fontSizePt: fontSizePt,
          );
          if (runs.isNotEmpty && runs.last.sameStyleAs(next)) {
            final prev = runs.removeLast();
            runs.add(
              PreviewTextRun(
                text: prev.text + runText,
                bold: prev.bold,
                italic: prev.italic,
                underline: prev.underline,
                strikethrough: prev.strikethrough,
                fontSizePt: prev.fontSizePt,
              ),
            );
          } else {
            runs.add(next);
          }
        } else if (child.localName == 'hyperlink' ||
            child.localName == 'smartTag' ||
            child.localName == 'ins' ||
            child.localName == 'sdt') {
          collectRuns(child);
        } else if (child.localName == 'sdtContent') {
          collectRuns(child);
        }
      }
    }

    collectRuns(p);
    final text = buffer.toString().trim();
    if (text.isEmpty) return null;

    var kind = PreviewDocBlockKind.paragraph;
    var alignment = PreviewTextAlign.start;
    final pPr = p.children
        .whereType<XmlElement>()
        .where((e) => e.localName == 'pPr')
        .firstOrNull;
    if (pPr != null) {
      final jcVal = pPr.children
          .whereType<XmlElement>()
          .where((e) => e.localName == 'jc')
          .firstOrNull
          ?.attributes
          .where((a) => a.localName == 'val')
          .firstOrNull
          ?.value
          .toLowerCase();
      alignment = switch (jcVal) {
        'center' => PreviewTextAlign.center,
        'right' || 'end' => PreviewTextAlign.end,
        'both' || 'distribute' => PreviewTextAlign.justify,
        _ => PreviewTextAlign.start,
      };

      final pStyle = pPr.children
          .whereType<XmlElement>()
          .where((e) => e.localName == 'pStyle')
          .firstOrNull;
      final styleVal = pStyle?.attributes
          .where((a) => a.localName == 'val')
          .firstOrNull
          ?.value
          .toLowerCase();
      if (styleVal != null) {
        if (styleVal == 'title' ||
            styleVal == 'heading1' ||
            styleVal == 'heading 1' ||
            styleVal == '标题1' ||
            styleVal == '标题 1' ||
            styleVal == '1') {
          kind = PreviewDocBlockKind.heading1;
        } else if (styleVal == 'subtitle' ||
            styleVal == 'heading2' ||
            styleVal == 'heading 2' ||
            styleVal == '标题2' ||
            styleVal == '标题 2' ||
            styleVal == '2') {
          kind = PreviewDocBlockKind.heading2;
        } else if (styleVal.startsWith('heading') ||
            styleVal.startsWith('标题') ||
            styleVal == '3') {
          kind = PreviewDocBlockKind.heading3;
        } else if (styleVal.contains('list')) {
          kind = PreviewDocBlockKind.listItem;
        }
      }
      if (kind == PreviewDocBlockKind.paragraph) {
        final outlineLvl = pPr.children
            .whereType<XmlElement>()
            .where((e) => e.localName == 'outlineLvl')
            .firstOrNull
            ?.attributes
            .where((a) => a.localName == 'val')
            .firstOrNull
            ?.value;
        final lvl = outlineLvl != null ? int.tryParse(outlineLvl) : null;
        if (lvl != null && lvl <= 2) {
          kind = lvl == 0
              ? PreviewDocBlockKind.heading1
              : (lvl == 1
                    ? PreviewDocBlockKind.heading2
                    : PreviewDocBlockKind.heading3);
        }
      }
      final hasNumPr = pPr.children
          .whereType<XmlElement>()
          .any((e) => e.localName == 'numPr');
      if (hasNumPr && kind == PreviewDocBlockKind.paragraph) {
        kind = PreviewDocBlockKind.listItem;
      }
    }

    return PreviewDocBlock(
      kind: kind,
      text: text,
      runs: runs,
      alignment: alignment,
    );
  }

  static List<List<String>> _parseDocxTable(XmlElement tbl) {
    final rows = <List<String>>[];
    for (final tr in tbl.children.whereType<XmlElement>()) {
      if (tr.localName != 'tr') continue;
      final cells = <String>[];
      for (final tc in tr.children.whereType<XmlElement>()) {
        if (tc.localName != 'tc') continue;
        final parts = <String>[];
        for (final p in tc.descendants.whereType<XmlElement>()) {
          if (p.localName != 'p') continue;
          final t = p.descendants
              .whereType<XmlElement>()
              .where((e) => e.localName == 't')
              .map((e) => e.innerText)
              .join()
              .trim();
          if (t.isNotEmpty) parts.add(t);
        }
        cells.add(parts.join('\n'));
      }
      if (cells.isNotEmpty) rows.add(cells);
    }
    return rows;
  }

  static RichTextPreviewDocument _parseOdtArchive(Archive archive) {
    final file = archive.findFile('content.xml');
    if (file == null) return const RichTextPreviewDocument(blocks: []);
    final doc = XmlDocument.parse(
      _decodeText(Uint8List.fromList(file.content as List<int>)),
    );
    final textBody = doc.descendants
        .whereType<XmlElement>()
        .where((e) => e.localName == 'text')
        .firstOrNull;
    if (textBody == null) return const RichTextPreviewDocument(blocks: []);

    final blocks = <PreviewDocBlock>[];
    for (final el in textBody.children.whereType<XmlElement>()) {
      if (el.localName == 'h') {
        final text = el.innerText.trim();
        if (text.isEmpty) continue;
        final level =
            int.tryParse(
              el.attributes
                      .where((a) => a.localName == 'outline-level')
                      .firstOrNull
                      ?.value ??
                  '1',
            ) ??
            1;
        final kind = level <= 1
            ? PreviewDocBlockKind.heading1
            : (level == 2
                  ? PreviewDocBlockKind.heading2
                  : PreviewDocBlockKind.heading3);
        blocks.add(PreviewDocBlock(kind: kind, text: text));
      } else if (el.localName == 'p') {
        final text = el.innerText.trim();
        if (text.isNotEmpty) {
          blocks.add(
            PreviewDocBlock(kind: PreviewDocBlockKind.paragraph, text: text),
          );
        }
      } else if (el.localName == 'list') {
        for (final item in el.descendants.whereType<XmlElement>()) {
          if (item.localName == 'p') {
            final text = item.innerText.trim();
            if (text.isNotEmpty) {
              blocks.add(
                PreviewDocBlock(kind: PreviewDocBlockKind.listItem, text: text),
              );
            }
          }
        }
      } else if (el.localName == 'table') {
        final rows = <List<String>>[];
        for (final tr in el.children.whereType<XmlElement>()) {
          if (tr.localName != 'table-row') continue;
          final cells = <String>[];
          for (final tc in tr.children.whereType<XmlElement>()) {
            if (tc.localName == 'table-cell') {
              cells.add(tc.innerText.trim());
            }
          }
          if (cells.isNotEmpty) rows.add(cells);
        }
        if (rows.isNotEmpty) blocks.add(PreviewDocBlock.table(rows));
      }
    }
    return RichTextPreviewDocument(blocks: blocks);
  }

  static RichTextPreviewDocument _parseRtf(Uint8List bytes) {
    final raw = _decodeText(bytes);
    // Strip font/color/stylesheet header groups and RTF control words.
    var cleaned = raw
        .replaceAll(RegExp(r'\{\\(?:fonttbl|colortbl|stylesheet|info|pict)[^{}]*\}'), '')
        .replaceAll(RegExp(r'\\par\b\s?'), '\n')
        .replaceAll(RegExp(r'\\line\b\s?'), '\n')
        .replaceAll(RegExp(r'\\tab\b\s?'), '\t')
        .replaceAllMapped(RegExp(r"\\'([0-9a-fA-F]{2})"), (m) {
          final code = int.tryParse(m.group(1)!, radix: 16);
          return code != null ? String.fromCharCode(code) : '';
        })
        .replaceAllMapped(RegExp(r'\\u(-?\d+)\??'), (m) {
          var code = int.tryParse(m.group(1)!) ?? 0;
          if (code < 0) code += 65536;
          return String.fromCharCode(code);
        })
        .replaceAll(RegExp(r'\\[a-zA-Z]+-?\d*\s?'), '')
        .replaceAll('{', '')
        .replaceAll('}', '');

    final paragraphs = cleaned
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    return RichTextPreviewDocument(
      blocks: [
        for (final p in paragraphs)
          PreviewDocBlock(kind: PreviewDocBlockKind.paragraph, text: p),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Presentations (.pptx, .odp, .ppt)
  // ---------------------------------------------------------------------------

  static FilePreviewDocument _parsePresentation(Uint8List bytes, String ext) {
    if (_looksLikeZip(bytes)) {
      final archive = ZipDecoder().decodeBytes(bytes);
      final slideFiles = archive.files
          .where((f) => RegExp(r'^ppt/slides/slide\d+\.xml$').hasMatch(f.name))
          .toList();
      if (slideFiles.isNotEmpty) {
        return _parsePptxArchive(archive, slideFiles);
      }
      if (archive.findFile('content.xml') != null) {
        return _parseOdpArchive(archive);
      }
    }

    final extracted = _extractLegacyOfficeStrings(bytes);
    if (extracted.isEmpty) {
      return const UnsupportedPreviewDocument(
        'Legacy binary .ppt file could not be extracted. Download or open in web preview.',
      );
    }
    return PresentationPreviewDocument(
      slides: [
        PreviewSlide(
          index: 1,
          title: 'Extracted slide text',
          paragraphs: extracted,
        ),
      ],
      note:
          'Legacy .ppt text preview — slide boundaries and visuals may be simplified.',
    );
  }

  static PresentationPreviewDocument _parsePptxArchive(
    Archive archive,
    List<ArchiveFile> slideFiles,
  ) {
    int slideNum(String name) {
      final m = RegExp(r'slide(\d+)\.xml$').firstMatch(name);
      return int.tryParse(m?.group(1) ?? '') ?? 0;
    }

    slideFiles.sort((a, b) => slideNum(a.name).compareTo(slideNum(b.name)));

    final slides = <PreviewSlide>[];
    for (var i = 0; i < slideFiles.length; i++) {
      final file = slideFiles[i];
      final num = slideNum(file.name);
      final xmlText = _decodeText(
        Uint8List.fromList(file.content as List<int>),
      );
      final doc = XmlDocument.parse(xmlText);

      String? title;
      final paragraphs = <String>[];
      final tables = <List<List<String>>>[];

      for (final sp in doc.descendants.whereType<XmlElement>()) {
        if (sp.localName == 'sp') {
          final ph = sp.descendants
              .whereType<XmlElement>()
              .where((e) => e.localName == 'ph')
              .firstOrNull;
          final phType = ph?.attributes
              .where((a) => a.localName == 'type')
              .firstOrNull
              ?.value;
          final isTitleShape = phType == 'title' || phType == 'ctrTitle';

          final shapeParagraphs = <String>[];
          for (final p in sp.descendants.whereType<XmlElement>()) {
            if (p.localName != 'p') continue;
            final text = p.descendants
                .whereType<XmlElement>()
                .where((e) => e.localName == 't')
                .map((e) => e.innerText)
                .join()
                .trim();
            if (text.isNotEmpty) shapeParagraphs.add(text);
          }
          if (shapeParagraphs.isEmpty) continue;
          if (isTitleShape && title == null) {
            title = shapeParagraphs.join(' ');
          } else {
            paragraphs.addAll(shapeParagraphs);
          }
        } else if (sp.localName == 'tbl') {
          final rows = <List<String>>[];
          for (final tr in sp.children.whereType<XmlElement>()) {
            if (tr.localName != 'tr') continue;
            final cells = <String>[];
            for (final tc in tr.children.whereType<XmlElement>()) {
              if (tc.localName != 'tc') continue;
              final text = tc.descendants
                  .whereType<XmlElement>()
                  .where((e) => e.localName == 't')
                  .map((e) => e.innerText)
                  .join()
                  .trim();
              cells.add(text);
            }
            if (cells.isNotEmpty) rows.add(cells);
          }
          if (rows.isNotEmpty) tables.add(rows);
        }
      }

      // Optional speaker notes
      String? notes;
      final notesFile = archive.findFile('ppt/notesSlides/notesSlide$num.xml');
      if (notesFile != null) {
        try {
          final notesDoc = XmlDocument.parse(
            _decodeText(Uint8List.fromList(notesFile.content as List<int>)),
          );
          final noteLines = <String>[];
          for (final p in notesDoc.descendants.whereType<XmlElement>()) {
            if (p.localName != 'p') continue;
            final text = p.descendants
                .whereType<XmlElement>()
                .where((e) => e.localName == 't')
                .map((e) => e.innerText)
                .join()
                .trim();
            if (text.isNotEmpty && text != '$num') noteLines.add(text);
          }
          if (noteLines.isNotEmpty) notes = noteLines.join('\n');
        } catch (_) {
          // Ignore malformed notes slide.
        }
      }

      slides.add(
        PreviewSlide(
          index: i + 1,
          title: title,
          paragraphs: paragraphs,
          tables: tables,
          notes: notes,
        ),
      );
    }

    return PresentationPreviewDocument(slides: slides);
  }

  static PresentationPreviewDocument _parseOdpArchive(Archive archive) {
    final file = archive.findFile('content.xml');
    if (file == null) return const PresentationPreviewDocument(slides: []);
    final doc = XmlDocument.parse(
      _decodeText(Uint8List.fromList(file.content as List<int>)),
    );
    final pages = doc.descendants
        .whereType<XmlElement>()
        .where((e) => e.localName == 'page')
        .toList();

    final slides = <PreviewSlide>[];
    for (var i = 0; i < pages.length; i++) {
      final page = pages[i];
      String? title;
      final paragraphs = <String>[];
      for (final p in page.descendants.whereType<XmlElement>()) {
        if (p.localName != 'p') continue;
        final text = p.innerText.trim();
        if (text.isEmpty) continue;
        if (title == null) {
          title = text;
        } else {
          paragraphs.add(text);
        }
      }
      slides.add(
        PreviewSlide(index: i + 1, title: title, paragraphs: paragraphs),
      );
    }
    return PresentationPreviewDocument(slides: slides);
  }

  // ---------------------------------------------------------------------------
  // Spreadsheets (.xlsx, .ods, .csv, .tsv, .xls)
  // ---------------------------------------------------------------------------

  static FilePreviewDocument _parseSpreadsheet(
    Uint8List bytes,
    String ext,
    String filename,
  ) {
    if (ext == 'csv' || ext == 'tsv') {
      final delimiter = ext == 'tsv' ? '\t' : ',';
      final rows = _parseDelimitedText(_decodeText(bytes), delimiter);
      final truncated = rows.length > maxSpreadsheetRows;
      final limited = truncated ? rows.sublist(0, maxSpreadsheetRows) : rows;
      return SpreadsheetPreviewDocument(
        sheets: [
          PreviewSheet(
            name: filename.isEmpty ? ext.toUpperCase() : filename,
            rows: limited,
            truncated: truncated,
          ),
        ],
      );
    }

    if (_looksLikeZip(bytes)) {
      final archive = ZipDecoder().decodeBytes(bytes);
      if (archive.findFile('xl/workbook.xml') != null ||
          archive.files.any((f) => f.name.startsWith('xl/worksheets/'))) {
        return _parseXlsxArchive(archive);
      }
      if (archive.findFile('content.xml') != null) {
        return _parseOdsArchive(archive);
      }
    }

    // Some .xls exports are actually tab-separated text or XML.
    final textProbe = _decodeText(
      bytes.sublist(0, math.min(bytes.length, 512)),
    );
    if (textProbe.contains('\t') && !_hasManyNullBytes(bytes)) {
      final rows = _parseDelimitedText(_decodeText(bytes), '\t');
      return SpreadsheetPreviewDocument(
        sheets: [PreviewSheet(name: 'Sheet 1', rows: rows)],
      );
    }

    final extracted = _extractLegacyOfficeStrings(bytes);
    if (extracted.isEmpty) {
      return const UnsupportedPreviewDocument(
        'Legacy binary .xls file could not be extracted. Download or open in web preview.',
      );
    }
    return SpreadsheetPreviewDocument(
      sheets: [
        PreviewSheet(
          name: 'Extracted values',
          rows: [
            for (final line in extracted.take(maxSpreadsheetRows)) [line],
          ],
          truncated: extracted.length > maxSpreadsheetRows,
        ),
      ],
      note:
          'Legacy .xls text preview — cell coordinates and formulas may be simplified.',
    );
  }

  static SpreadsheetPreviewDocument _parseXlsxArchive(Archive archive) {
    // 1. Parse shared strings table
    final sharedStrings = <String>[];
    final sstFile = archive.findFile('xl/sharedStrings.xml');
    if (sstFile != null) {
      final sstDoc = XmlDocument.parse(
        _decodeText(Uint8List.fromList(sstFile.content as List<int>)),
      );
      for (final si in sstDoc.descendants.whereType<XmlElement>()) {
        if (si.localName != 'si') continue;
        final text = si.descendants
            .whereType<XmlElement>()
            .where((e) => e.localName == 't')
            .map((e) => e.innerText)
            .join();
        sharedStrings.add(text);
      }
    }

    // 2. Collect sheet names from workbook.xml
    final sheetNames = <String>[];
    final wbFile = archive.findFile('xl/workbook.xml');
    if (wbFile != null) {
      final wbDoc = XmlDocument.parse(
        _decodeText(Uint8List.fromList(wbFile.content as List<int>)),
      );
      for (final s in wbDoc.descendants.whereType<XmlElement>()) {
        if (s.localName != 'sheet') continue;
        final name = s.getAttribute('name');
        if (name != null && name.isNotEmpty) sheetNames.add(name);
      }
    }

    // 3. Parse worksheets in numerical order
    final sheetFiles = archive.files
        .where((f) => RegExp(r'^xl/worksheets/sheet\d+\.xml$').hasMatch(f.name))
        .toList();
    int sheetNum(String name) {
      final m = RegExp(r'sheet(\d+)\.xml$').firstMatch(name);
      return int.tryParse(m?.group(1) ?? '') ?? 0;
    }

    sheetFiles.sort((a, b) => sheetNum(a.name).compareTo(sheetNum(b.name)));

    final sheets = <PreviewSheet>[];
    for (var i = 0; i < sheetFiles.length; i++) {
      final file = sheetFiles[i];
      final doc = XmlDocument.parse(
        _decodeText(Uint8List.fromList(file.content as List<int>)),
      );
      final rows = <List<String>>[];
      var truncated = false;

      for (final rowEl in doc.descendants.whereType<XmlElement>()) {
        if (rowEl.localName != 'row') continue;
        if (rows.length >= maxSpreadsheetRows) {
          truncated = true;
          break;
        }
        final rowCells = <int, String>{};
        var fallbackCol = 0;
        var maxCol = -1;

        for (final c in rowEl.children.whereType<XmlElement>()) {
          if (c.localName != 'c') continue;
          final refAttr = c.getAttribute('r');
          final colIndex = refAttr != null
              ? _columnIndexFromRef(refAttr)
              : fallbackCol;
          fallbackCol = colIndex + 1;
          if (colIndex >= maxSpreadsheetCols) continue;

          final type = c.getAttribute('t');
          String value = '';
          if (type == 'inlineStr') {
            value = c.descendants
                .whereType<XmlElement>()
                .where((e) => e.localName == 't')
                .map((e) => e.innerText)
                .join();
          } else {
            final v = c.children
                .whereType<XmlElement>()
                .where((e) => e.localName == 'v')
                .firstOrNull
                ?.innerText;
            if (v != null) {
              if (type == 's') {
                final idx = int.tryParse(v);
                value = (idx != null && idx >= 0 && idx < sharedStrings.length)
                    ? sharedStrings[idx]
                    : v;
              } else if (type == 'b') {
                value = v == '1' ? 'TRUE' : 'FALSE';
              } else {
                value = v;
              }
            }
          }
          rowCells[colIndex] = value;
          if (colIndex > maxCol) maxCol = colIndex;
        }

        if (maxCol >= 0) {
          rows.add([
            for (var col = 0; col <= maxCol; col++) rowCells[col] ?? '',
          ]);
        }
      }

      final name = i < sheetNames.length ? sheetNames[i] : 'Sheet ${i + 1}';
      sheets.add(PreviewSheet(name: name, rows: rows, truncated: truncated));
    }

    return SpreadsheetPreviewDocument(sheets: sheets);
  }

  static int _columnIndexFromRef(String cellRef) {
    var result = 0;
    for (var i = 0; i < cellRef.length; i++) {
      final code = cellRef.codeUnitAt(i);
      if (code >= 65 && code <= 90) {
        result = result * 26 + (code - 64);
      } else if (code >= 97 && code <= 122) {
        result = result * 26 + (code - 96);
      } else {
        break;
      }
    }
    return math.max(0, result - 1);
  }

  static SpreadsheetPreviewDocument _parseOdsArchive(Archive archive) {
    final file = archive.findFile('content.xml');
    if (file == null) return const SpreadsheetPreviewDocument(sheets: []);
    final doc = XmlDocument.parse(
      _decodeText(Uint8List.fromList(file.content as List<int>)),
    );
    final sheets = <PreviewSheet>[];
    for (final table in doc.descendants.whereType<XmlElement>()) {
      if (table.localName != 'table') continue;
      final name =
          table.attributes
              .where((a) => a.localName == 'name')
              .firstOrNull
              ?.value ??
          'Sheet ${sheets.length + 1}';
      final rows = <List<String>>[];
      var truncated = false;
      for (final tr in table.children.whereType<XmlElement>()) {
        if (tr.localName != 'table-row') continue;
        if (rows.length >= maxSpreadsheetRows) {
          truncated = true;
          break;
        }
        final cells = <String>[];
        for (final tc in tr.children.whereType<XmlElement>()) {
          if (tc.localName != 'table-cell') continue;
          final repeat =
              int.tryParse(
                tc.attributes
                        .where((a) => a.localName == 'number-columns-repeated')
                        .firstOrNull
                        ?.value ??
                    '1',
              ) ??
              1;
          final val = tc.innerText.trim();
          final cappedRepeat = math.min(
            repeat,
            math.max(0, maxSpreadsheetCols - cells.length),
          );
          for (var r = 0; r < cappedRepeat; r++) {
            cells.add(val);
          }
        }
        // Trim trailing empty cells
        while (cells.isNotEmpty && cells.last.isEmpty) {
          cells.removeLast();
        }
        if (cells.isNotEmpty) rows.add(cells);
      }
      sheets.add(PreviewSheet(name: name, rows: rows, truncated: truncated));
    }
    return SpreadsheetPreviewDocument(sheets: sheets);
  }

  static List<List<String>> _parseDelimitedText(String text, String delimiter) {
    final rows = <List<String>>[];
    var currentRow = <String>[];
    final cell = StringBuffer();
    var inQuotes = false;

    for (var i = 0; i < text.length; i++) {
      final ch = text[i];
      if (inQuotes) {
        if (ch == '"') {
          if (i + 1 < text.length && text[i + 1] == '"') {
            cell.write('"');
            i++;
          } else {
            inQuotes = false;
          }
        } else {
          cell.write(ch);
        }
      } else {
        if (ch == '"') {
          inQuotes = true;
        } else if (ch == delimiter) {
          currentRow.add(cell.toString());
          cell.clear();
        } else if (ch == '\r') {
          continue;
        } else if (ch == '\n') {
          currentRow.add(cell.toString());
          cell.clear();
          rows.add(currentRow);
          currentRow = <String>[];
        } else {
          cell.write(ch);
        }
      }
    }
    if (cell.isNotEmpty || currentRow.isNotEmpty) {
      currentRow.add(cell.toString());
      rows.add(currentRow);
    }
    return rows;
  }

  // ---------------------------------------------------------------------------
  // Structured data & Archives
  // ---------------------------------------------------------------------------

  static CodePreviewDocument _parseStructuredData(Uint8List bytes, String ext) {
    final raw = _decodeText(bytes);
    if (ext == 'json') {
      try {
        final decoded = jsonDecode(raw);
        final formatted = const JsonEncoder.withIndent('  ').convert(decoded);
        return CodePreviewDocument(
          content: formatted,
          language: 'JSON',
          prettyPrinted: true,
        );
      } catch (_) {
        // Fall through to raw display if invalid JSON.
      }
    }
    return CodePreviewDocument(
      content: raw,
      language: ext.isEmpty ? 'DATA' : ext.toUpperCase(),
    );
  }

  static FilePreviewDocument _parseArchive(Uint8List bytes, String ext) {
    Archive? archive;
    if (ext == 'tar') {
      archive = TarDecoder().decodeBytes(bytes);
    } else if (ext == 'tgz' || ext == 'gz') {
      final gunzipped = GZipDecoder().decodeBytes(bytes);
      try {
        archive = TarDecoder().decodeBytes(gunzipped);
      } catch (_) {
        // Plain .gz of a single text/binary stream
        return CodePreviewDocument(
          content: _decodeText(Uint8List.fromList(gunzipped)),
          language: 'GZIP',
        );
      }
    } else if (_looksLikeZip(bytes)) {
      archive = ZipDecoder().decodeBytes(bytes);
    }

    if (archive == null) {
      return const UnsupportedPreviewDocument(
        'Archive format could not be unpacked for preview.',
      );
    }

    final entries = <PreviewArchiveEntry>[];
    var totalBytes = 0;
    for (final file in archive.files.take(maxArchiveEntries)) {
      final isDir = !file.isFile || file.name.endsWith('/');
      final size = isDir ? 0 : file.size;
      totalBytes += size;
      entries.add(
        PreviewArchiveEntry(path: file.name, size: size, isDirectory: isDir),
      );
    }
    entries.sort((a, b) {
      if (a.isDirectory != b.isDirectory) return a.isDirectory ? -1 : 1;
      return a.path.toLowerCase().compareTo(b.path.toLowerCase());
    });

    return ArchivePreviewDocument(
      entries: entries,
      totalUncompressedBytes: totalBytes,
    );
  }

  // ---------------------------------------------------------------------------
  // Legacy binary Office (.doc / .ppt / .xls) best-effort string extraction
  // ---------------------------------------------------------------------------

  static bool _hasManyNullBytes(Uint8List bytes) {
    final sample = math.min(bytes.length, 512);
    var nulls = 0;
    for (var i = 0; i < sample; i++) {
      if (bytes[i] == 0) nulls++;
    }
    return nulls > sample * 0.15;
  }

  static List<String> _extractLegacyOfficeStrings(Uint8List bytes) {
    final results = <String>[];
    final seen = <String>{};

    // Pass 1: UTF-16LE runs (used by Word/PowerPoint/Excel binary records).
    final utf16Buf = StringBuffer();
    void flushUtf16() {
      final s = utf16Buf.toString().trim();
      utf16Buf.clear();
      if (s.length >= 4 &&
          !_looksLikeOleNoise(s) &&
          seen.add(s)) {
        results.add(s);
      }
    }

    for (var i = 0; i + 1 < bytes.length; i += 2) {
      final unit = bytes[i] | (bytes[i + 1] << 8);
      final isReadable =
          (unit >= 0x20 && unit <= 0x7E) ||
          (unit >= 0x00A0 && unit <= 0x024F) || // Latin Extended
          (unit >= 0x2000 && unit <= 0x206F) || // General Punctuation (quotes, dashes)
          (unit >= 0x3000 && unit <= 0x303F) || // CJK Symbols & Punctuation
          (unit >= 0x3040 && unit <= 0x30FF) || // Hiragana/Katakana
          (unit >= 0x4E00 && unit <= 0x9FFF) || // CJK Unified Ideographs
          (unit >= 0xAC00 && unit <= 0xD7AF) || // Hangul
          (unit >= 0xFF00 && unit <= 0xFFEF) || // Fullwidth Forms & Punctuation
          unit == 0x09;
      if (isReadable) {
        utf16Buf.writeCharCode(unit);
      } else {
        flushUtf16();
      }
    }
    flushUtf16();

    if (results.length >= 3) return results.take(300).toList();

    // Pass 2: ASCII printable runs fallback.
    final asciiBuf = StringBuffer();
    void flushAscii() {
      final s = asciiBuf.toString().trim();
      asciiBuf.clear();
      if (s.length >= 6 && !_looksLikeOleNoise(s) && seen.add(s)) {
        results.add(s);
      }
    }

    for (final b in bytes) {
      if ((b >= 0x20 && b <= 0x7E) || b == 0x09) {
        asciiBuf.writeCharCode(b);
      } else {
        flushAscii();
      }
    }
    flushAscii();

    return results.take(300).toList();
  }

  static bool _looksLikeOleNoise(String s) {
    const noiseTokens = [
      'Root Entry',
      'WordDocument',
      'SummaryInformation',
      'DocumentSummaryInformation',
      'CompObj',
      '1Table',
      '0Table',
      'Current User',
      'PowerPoint Document',
      'Workbook',
      'MsoDataStore',
      'Microsoft Office',
      'Microsoft Word',
      'KSOTemplateDocerSaveRecord',
      'KSOProductBuildVer',
      'WpsCustomData',
      'Normal',
      'Data',
      'Default Paragraph Font',
      'Times New Roman',
      'Calibri',
      'Cambria',
      'SimSun',
      '宋体',
      '黑体',
    ];
    for (final token in noiseTokens) {
      if (s == token ||
          s.startsWith(token) ||
          s.startsWith('__') ||
          s.startsWith('bjbj')) {
        return true;
      }
    }
    // Filter out base64-encoded metadata payloads or hex GUIDs/hashes.
    if (s.length >= 24 &&
        !s.contains(' ') &&
        (RegExp(r'^[A-Za-z0-9+/=]{24,}$').hasMatch(s) ||
            RegExp(r'^[0-9A-Fa-f_-]{20,}$').hasMatch(s))) {
      return true;
    }
    // Filter out WPS/Office build version stamps like "2052-12.1.0.29690".
    if (RegExp(r'^\d{3,4}-\d+\.\d+\.\d+\.\d+$').hasMatch(s)) {
      return true;
    }
    return false;
  }
}
