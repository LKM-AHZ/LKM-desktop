import 'dart:typed_data';

/// File types supported by the [FilePreviewEngine].
enum FilePreviewKind {
  pdf,
  markdown,
  wordDocument,
  presentation,
  spreadsheet,
  structuredData,
  html,
  archive,
  code,
  plainText,
  unsupported,
}

const _markdownExtensions = {'md', 'markdown', 'mdx', 'mkd'};
const _wordExtensions = {'docx', 'doc', 'odt', 'rtf'};
const _presentationExtensions = {'pptx', 'ppt', 'odp'};
const _spreadsheetExtensions = {'xlsx', 'xls', 'ods', 'csv', 'tsv'};
const _structuredExtensions = {'json', 'jsonl', 'xml', 'yaml', 'yml', 'toml'};
const _htmlExtensions = {'html', 'htm', 'xhtml'};
const _archiveExtensions = {'zip', 'tar', 'gz', 'tgz', 'jar', 'epub'};
const _codeExtensions = {
  'dart',
  'js',
  'mjs',
  'cjs',
  'ts',
  'tsx',
  'jsx',
  'py',
  'go',
  'rs',
  'java',
  'kt',
  'kts',
  'swift',
  'c',
  'h',
  'cpp',
  'cc',
  'hpp',
  'cs',
  'sh',
  'bash',
  'zsh',
  'fish',
  'ps1',
  'rb',
  'php',
  'css',
  'scss',
  'less',
  'sql',
  'lua',
  'r',
  'scala',
  'ex',
  'exs',
  'vue',
  'svelte',
  'gradle',
  'cmake',
  'dockerfile',
  'makefile',
};
const _plainTextExtensions = {
  'txt',
  'log',
  'ini',
  'env',
  'conf',
  'cfg',
  'properties',
  'gitignore',
  'editorconfig',
  'license',
  'readme',
};

/// Extracts the lowercase extension (without dot) from [filename].
String normalizedFileExtension(String filename) {
  final trimmed = filename.trim();
  if (trimmed.isEmpty) return '';
  final slash = trimmed.lastIndexOf('/');
  final base = slash == -1 ? trimmed : trimmed.substring(slash + 1);
  final dot = base.lastIndexOf('.');
  if (dot <= 0 || dot == base.length - 1) {
    return base.toLowerCase();
  }
  return base.substring(dot + 1).toLowerCase();
}

/// Detects the [FilePreviewKind] from [filename] and [mimeType].
FilePreviewKind detectFilePreviewKind({
  required String filename,
  required String mimeType,
}) {
  final ext = normalizedFileExtension(filename);
  final mime = mimeType.toLowerCase().split(';').first.trim();

  if (ext == 'pdf' || mime == 'application/pdf') {
    return FilePreviewKind.pdf;
  }
  if (_markdownExtensions.contains(ext) ||
      mime == 'text/markdown' ||
      mime == 'text/x-markdown') {
    return FilePreviewKind.markdown;
  }
  if (_wordExtensions.contains(ext) ||
      mime ==
          'application/vnd.openxmlformats-officedocument.wordprocessingml.document' ||
      mime == 'application/msword' ||
      mime == 'application/vnd.oasis.opendocument.text' ||
      mime == 'application/rtf' ||
      mime == 'text/rtf') {
    return FilePreviewKind.wordDocument;
  }
  if (_presentationExtensions.contains(ext) ||
      mime ==
          'application/vnd.openxmlformats-officedocument.presentationml.presentation' ||
      mime == 'application/vnd.ms-powerpoint' ||
      mime == 'application/vnd.oasis.opendocument.presentation') {
    return FilePreviewKind.presentation;
  }
  if (_spreadsheetExtensions.contains(ext) ||
      mime ==
          'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet' ||
      mime == 'application/vnd.ms-excel' ||
      mime == 'application/vnd.oasis.opendocument.spreadsheet' ||
      mime == 'text/csv' ||
      mime == 'text/tab-separated-values') {
    return FilePreviewKind.spreadsheet;
  }
  if (_structuredExtensions.contains(ext) ||
      mime == 'application/json' ||
      mime == 'application/xml' ||
      mime == 'text/xml' ||
      mime == 'application/x-yaml' ||
      mime == 'text/yaml') {
    return FilePreviewKind.structuredData;
  }
  if (_htmlExtensions.contains(ext) || mime == 'text/html') {
    return FilePreviewKind.html;
  }
  if (_archiveExtensions.contains(ext) ||
      mime == 'application/zip' ||
      mime == 'application/x-zip-compressed' ||
      mime == 'application/x-tar' ||
      mime == 'application/gzip' ||
      mime == 'application/x-gzip') {
    return FilePreviewKind.archive;
  }
  if (_codeExtensions.contains(ext) ||
      mime == 'application/javascript' ||
      mime == 'text/javascript' ||
      mime == 'text/css' ||
      mime == 'application/x-sh') {
    return FilePreviewKind.code;
  }
  if (_plainTextExtensions.contains(ext) || mime.startsWith('text/')) {
    return FilePreviewKind.plainText;
  }
  return FilePreviewKind.unsupported;
}

/// True when [FilePreviewEngine] can render an in-app preview for this file.
bool supportsFilePreview({
  required String filename,
  required String mimeType,
}) {
  return detectFilePreviewKind(filename: filename, mimeType: mimeType) !=
      FilePreviewKind.unsupported;
}

/// Sealed result produced by [FilePreviewEngine.parseBytes].
sealed class FilePreviewDocument {
  const FilePreviewDocument();
}

/// PDF document preview rendered via `pdfrx`.
class PdfPreviewDocument extends FilePreviewDocument {
  final Uint8List bytes;
  final String sourceName;

  const PdfPreviewDocument({required this.bytes, required this.sourceName});
}

/// Rendered + raw markdown preview.
class MarkdownPreviewDocument extends FilePreviewDocument {
  final String source;

  const MarkdownPreviewDocument(this.source);
}

/// Block kind inside a [RichTextPreviewDocument] (`.docx`, `.doc`, `.odt`, `.rtf`).
enum PreviewDocBlockKind { heading1, heading2, heading3, paragraph, listItem, table }

/// Horizontal alignment for a [PreviewDocBlock].
enum PreviewTextAlign { start, center, end, justify }

/// Styled text span inside a [PreviewDocBlock].
class PreviewTextRun {
  final String text;
  final bool bold;
  final bool italic;
  final bool underline;
  final bool strikethrough;
  final double? fontSizePt;

  const PreviewTextRun({
    required this.text,
    this.bold = false,
    this.italic = false,
    this.underline = false,
    this.strikethrough = false,
    this.fontSizePt,
  });

  bool sameStyleAs(PreviewTextRun other) =>
      bold == other.bold &&
      italic == other.italic &&
      underline == other.underline &&
      strikethrough == other.strikethrough &&
      fontSizePt == other.fontSizePt;
}

class PreviewDocBlock {
  final PreviewDocBlockKind kind;
  final String text;
  final List<PreviewTextRun> runs;
  final PreviewTextAlign alignment;
  final List<List<String>> rows;

  const PreviewDocBlock({
    required this.kind,
    this.text = '',
    this.runs = const [],
    this.alignment = PreviewTextAlign.start,
    this.rows = const [],
  });

  const PreviewDocBlock.table(this.rows)
    : kind = PreviewDocBlockKind.table,
      text = '',
      runs = const [],
      alignment = PreviewTextAlign.start;
}

/// Structured rich text document (Word, OpenDocument Text, RTF).
class RichTextPreviewDocument extends FilePreviewDocument {
  final List<PreviewDocBlock> blocks;
  final String? note;

  const RichTextPreviewDocument({required this.blocks, this.note});

  String toPlainText() {
    final buffer = StringBuffer();
    for (final block in blocks) {
      if (block.kind == PreviewDocBlockKind.table) {
        for (final row in block.rows) {
          buffer.writeln(row.join('\t'));
        }
      } else {
        buffer.writeln(block.text);
      }
      buffer.writeln();
    }
    return buffer.toString().trimRight();
  }
}

/// A single slide inside a [PresentationPreviewDocument].
class PreviewSlide {
  final int index;
  final String? title;
  final List<String> paragraphs;
  final List<List<List<String>>> tables;
  final String? notes;

  const PreviewSlide({
    required this.index,
    this.title,
    this.paragraphs = const [],
    this.tables = const [],
    this.notes,
  });

  bool get isEmpty =>
      (title == null || title!.isEmpty) &&
      paragraphs.isEmpty &&
      tables.isEmpty;
}

/// Slide deck preview (`.pptx`, `.ppt`, `.odp`).
class PresentationPreviewDocument extends FilePreviewDocument {
  final List<PreviewSlide> slides;
  final String? note;

  const PresentationPreviewDocument({required this.slides, this.note});
}

/// A single worksheet inside a [SpreadsheetPreviewDocument].
class PreviewSheet {
  final String name;
  final List<List<String>> rows;
  final bool truncated;

  const PreviewSheet({
    required this.name,
    required this.rows,
    this.truncated = false,
  });

  int get columnCount {
    var maxCols = 0;
    for (final row in rows) {
      if (row.length > maxCols) maxCols = row.length;
    }
    return maxCols;
  }
}

/// Multi-sheet tabular preview (`.xlsx`, `.xls`, `.ods`, `.csv`, `.tsv`).
class SpreadsheetPreviewDocument extends FilePreviewDocument {
  final List<PreviewSheet> sheets;
  final String? note;

  const SpreadsheetPreviewDocument({required this.sheets, this.note});
}

/// Entry inside an [ArchivePreviewDocument].
class PreviewArchiveEntry {
  final String path;
  final int size;
  final bool isDirectory;

  const PreviewArchiveEntry({
    required this.path,
    required this.size,
    required this.isDirectory,
  });
}

/// Directory listing of an archive (`.zip`, `.tar`, `.gz`, `.tgz`).
class ArchivePreviewDocument extends FilePreviewDocument {
  final List<PreviewArchiveEntry> entries;
  final int totalUncompressedBytes;

  const ArchivePreviewDocument({
    required this.entries,
    required this.totalUncompressedBytes,
  });
}

/// Source code, structured data (JSON/XML/YAML), HTML, or plain text preview.
class CodePreviewDocument extends FilePreviewDocument {
  final String content;
  final String language;
  final bool prettyPrinted;

  const CodePreviewDocument({
    required this.content,
    required this.language,
    this.prettyPrinted = false,
  });
}

/// Fallback when bytes cannot be parsed or the format is unsupported.
class UnsupportedPreviewDocument extends FilePreviewDocument {
  final String reason;

  const UnsupportedPreviewDocument(this.reason);
}
