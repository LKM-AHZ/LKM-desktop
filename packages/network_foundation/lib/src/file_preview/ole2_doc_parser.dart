import 'dart:math' as math;
import 'dart:typed_data';

import 'file_preview_types.dart';

/// Pure-Dart OLE2 Compound Binary File (MS-CFB) + Word 97-2003 Binary Format
/// (MS-DOC) piece-table (`Clx` / `PlcPcd`) + FKP formatting (`ChpxFkp`,
/// `PapxFkp`) extractor.
///
/// Extracts the logical main document text stream in document order, decoding
/// both compressed Windows-1252 runs and uncompressed UTF-16LE runs, applying
/// character styles (bold, italic, underline, strikethrough, font size) and
/// paragraph styles (alignment, heading levels, lists), stripping Word field
/// instructions (e.g. `HYPERLINK`), and reconstructing tables (`0x07` markers).
class Ole2DocParser {
  static const _cfbMagic = <int>[0xD0, 0xCF, 0x11, 0xE0, 0xA1, 0xB1, 0x1A, 0xE1];
  static const _endOfChain = 0xFFFFFFFE;
  static const _freeSect = 0xFFFFFFFF;
  static const _maxRegSect = 0xFFFFFFFA;

  static const _cp1252High = <int>[
    0x20AC, 0x0081, 0x201A, 0x0192, 0x201E, 0x2026, 0x2020, 0x2021, // 80-87
    0x02C6, 0x2030, 0x0160, 0x2039, 0x0152, 0x008D, 0x017D, 0x008F, // 88-8F
    0x0090, 0x2018, 0x2019, 0x201C, 0x201D, 0x2022, 0x2013, 0x2014, // 90-97
    0x02DC, 0x2122, 0x0161, 0x203A, 0x0153, 0x009D, 0x017E, 0x0178, // 98-9F
  ];

  /// Returns true if [bytes] begins with the 8-byte OLE2 CFBF signature.
  static bool isOle2CompoundFile(Uint8List bytes) {
    if (bytes.length < 512) return false;
    for (var i = 0; i < _cfbMagic.length; i++) {
      if (bytes[i] != _cfbMagic[i]) return false;
    }
    return true;
  }

  /// Attempts to parse a binary `.doc` file using the OLE2/MS-DOC piece table
  /// and CHPX/PAPX formatting pages.
  ///
  /// Returns `null` if [bytes] is not a valid OLE2 Word document (so the caller
  /// can fall back to heuristic string extraction), or an
  /// [UnsupportedPreviewDocument] if the document is encrypted.
  static FilePreviewDocument? tryParseDoc(Uint8List bytes) {
    if (!isOle2CompoundFile(bytes)) return null;

    final container = _CfbContainer.parse(bytes);
    if (container == null) return null;

    final wordDoc = container.readStreamByName('WordDocument');
    if (wordDoc == null || wordDoc.length < 0x1B0) return null;

    final fib = ByteData.sublistView(wordDoc);
    final wIdent = fib.getUint16(0x00, Endian.little);
    if (wIdent != 0xA5EC && wIdent != 0xA5DC) return null;

    final flags = fib.getUint16(0x0A, Endian.little);
    final isEncrypted = (flags & 0x0100) != 0;
    if (isEncrypted) {
      return const UnsupportedPreviewDocument(
        'This .doc file is password-protected and cannot be previewed.',
      );
    }

    final use1Table = (flags & 0x0200) != 0;
    final tableStream = container.readStreamByName(
      use1Table ? '1Table' : '0Table',
    );
    if (tableStream == null || tableStream.isEmpty) return null;

    // Walk FIB variable sections to locate FibRgLw.ccpText and FibRgFcLcb.
    final csw = fib.getUint16(0x20, Endian.little);
    final cslwOffset = 0x22 + csw * 2;
    if (cslwOffset + 2 > wordDoc.length) return null;
    final cslw = fib.getUint16(cslwOffset, Endian.little);
    final fibRgLwOffset = cslwOffset + 2;
    if (fibRgLwOffset + 16 > wordDoc.length) return null;
    final ccpText = fib.getInt32(fibRgLwOffset + 12, Endian.little);
    if (ccpText <= 0) return null;

    final cbRgFcLcbOffset = fibRgLwOffset + cslw * 4;
    if (cbRgFcLcbOffset + 2 > wordDoc.length) return null;
    final fibRgFcLcbOffset = cbRgFcLcbOffset + 2;

    // Pair index 12: PlcfBteChpx (0x00FA), index 13: PlcfBtePapx (0x0102),
    // index 33: Clx (0x01A2).
    final clxPairOffset = fibRgFcLcbOffset + 33 * 8;
    if (clxPairOffset + 8 > wordDoc.length) return null;

    final fcClx = fib.getUint32(clxPairOffset, Endian.little);
    final lcbClx = fib.getUint32(clxPairOffset + 4, Endian.little);
    if (lcbClx == 0 || fcClx + lcbClx > tableStream.length) return null;

    final chpxPairOffset = fibRgFcLcbOffset + 12 * 8;
    final papxPairOffset = fibRgFcLcbOffset + 13 * 8;
    final chpxRuns = _parseChpxRuns(
      wordDoc: wordDoc,
      tableStream: tableStream,
      fcPlcfBte: fib.getUint32(chpxPairOffset, Endian.little),
      lcbPlcfBte: fib.getUint32(chpxPairOffset + 4, Endian.little),
    );
    final papxRuns = _parsePapxRuns(
      wordDoc: wordDoc,
      tableStream: tableStream,
      fcPlcfBte: fib.getUint32(papxPairOffset, Endian.little),
      lcbPlcfBte: fib.getUint32(papxPairOffset + 4, Endian.little),
    );

    final chars = _extractStyledCharsFromClx(
      wordDoc: wordDoc,
      tableStream: tableStream,
      fcClx: fcClx,
      lcbClx: lcbClx,
      ccpText: ccpText,
    );
    if (chars == null || chars.isEmpty) return null;

    final blocks = _buildBlocksFromStyledChars(chars, chpxRuns, papxRuns);
    if (blocks.isEmpty) return null;

    return RichTextPreviewDocument(
      blocks: blocks,
      note: 'Legacy .doc preview — complex layout and images are simplified.',
    );
  }

  static List<_FcChar>? _extractStyledCharsFromClx({
    required Uint8List wordDoc,
    required Uint8List tableStream,
    required int fcClx,
    required int lcbClx,
    required int ccpText,
  }) {
    final tableData = ByteData.sublistView(tableStream);
    var pos = fcClx;
    final end = fcClx + lcbClx;

    // Skip optional Prc records (clxt == 0x01).
    while (pos < end && tableStream[pos] == 0x01) {
      if (pos + 3 > end) return null;
      final cbGrpprl = tableData.getInt16(pos + 1, Endian.little);
      if (cbGrpprl < 0) return null;
      pos += 3 + cbGrpprl;
    }

    // Expect Pcdt marker (clxt == 0x02) followed by uint32 lcb.
    if (pos + 5 > end || tableStream[pos] != 0x02) return null;
    final pcdtSize = tableData.getUint32(pos + 1, Endian.little);
    final plcOffset = pos + 5;
    if (pcdtSize < 16 || plcOffset + pcdtSize > end) return null;

    final pieceCount = (pcdtSize - 4) ~/ 12;
    if (pieceCount <= 0) return null;
    final pcdBase = plcOffset + (pieceCount + 1) * 4;

    final chars = <_FcChar>[];
    for (var i = 0; i < pieceCount; i++) {
      final cpStart = tableData.getInt32(plcOffset + i * 4, Endian.little);
      final cpEnd = tableData.getInt32(plcOffset + (i + 1) * 4, Endian.little);
      if (cpStart >= ccpText) break;
      final clampedEnd = math.min(cpEnd, ccpText);
      final charCount = clampedEnd - cpStart;
      if (charCount <= 0) continue;

      final pcdOffset = pcdBase + i * 8;
      if (pcdOffset + 8 > tableStream.length) break;
      final fcValue = tableData.getUint32(pcdOffset + 2, Endian.little);
      final isCompressed = (fcValue & 0x40000000) != 0;
      final rawOffset = fcValue & 0x3FFFFFFF;

      if (isCompressed) {
        final byteOffset = rawOffset ~/ 2;
        final available = math.min(charCount, wordDoc.length - byteOffset);
        if (byteOffset < 0 || available <= 0) continue;
        for (var j = 0; j < available; j++) {
          final b = wordDoc[byteOffset + j];
          final codeUnit = (b >= 0x80 && b <= 0x9F) ? _cp1252High[b - 0x80] : b;
          chars.add(_FcChar(byteOffset + j, codeUnit));
        }
      } else {
        final byteOffset = rawOffset;
        final maxChars = (wordDoc.length - byteOffset) ~/ 2;
        final available = math.min(charCount, maxChars);
        if (byteOffset < 0 || available <= 0) continue;
        for (var j = 0; j < available; j++) {
          final off = byteOffset + j * 2;
          final codeUnit = wordDoc[off] | (wordDoc[off + 1] << 8);
          chars.add(_FcChar(off, codeUnit));
        }
      }
    }

    return chars;
  }

  // ---------------------------------------------------------------------------
  // CHPX (character formatting) & PAPX (paragraph formatting) FKP parsing
  // ---------------------------------------------------------------------------

  static List<_ChpxRun> _parseChpxRuns({
    required Uint8List wordDoc,
    required Uint8List tableStream,
    required int fcPlcfBte,
    required int lcbPlcfBte,
  }) {
    if (lcbPlcfBte < 12 || fcPlcfBte + lcbPlcfBte > tableStream.length) {
      return const [];
    }
    final tableView = ByteData.sublistView(tableStream);
    final bteCount = (lcbPlcfBte - 4) ~/ 8;
    final pnBase = fcPlcfBte + (bteCount + 1) * 4;
    final runs = <_ChpxRun>[];

    for (var i = 0; i < bteCount; i++) {
      final pn = tableView.getUint32(pnBase + i * 4, Endian.little) & 0x3FFFFF;
      final pageOffset = pn * 512;
      if (pageOffset + 512 > wordDoc.length) continue;

      final crun = wordDoc[pageOffset + 511];
      if (crun == 0 || (crun + 1) * 4 + crun > 511) continue;
      final pageView = ByteData.sublistView(wordDoc, pageOffset, pageOffset + 512);
      final rgbBase = (crun + 1) * 4;

      for (var r = 0; r < crun; r++) {
        final fcStart = pageView.getUint32(r * 4, Endian.little);
        final fcEnd = pageView.getUint32((r + 1) * 4, Endian.little);
        if (fcEnd <= fcStart) continue;

        final bOffset = wordDoc[pageOffset + rgbBase + r];
        if (bOffset == 0) continue;
        final chpxRel = bOffset * 2;
        if (chpxRel >= 511) continue;
        final cb = wordDoc[pageOffset + chpxRel];
        if (cb == 0 || chpxRel + 1 + cb > 511) continue;

        final style = _parseChpxSprms(
          wordDoc,
          pageOffset + chpxRel + 1,
          cb,
        );
        if (style.hasAnyFormatting) {
          runs.add(_ChpxRun(fcStart, fcEnd, style));
        }
      }
    }

    runs.sort((a, b) => a.fcStart.compareTo(b.fcStart));
    return runs;
  }

  static List<_PapxRun> _parsePapxRuns({
    required Uint8List wordDoc,
    required Uint8List tableStream,
    required int fcPlcfBte,
    required int lcbPlcfBte,
  }) {
    if (lcbPlcfBte < 12 || fcPlcfBte + lcbPlcfBte > tableStream.length) {
      return const [];
    }
    final tableView = ByteData.sublistView(tableStream);
    final bteCount = (lcbPlcfBte - 4) ~/ 8;
    final pnBase = fcPlcfBte + (bteCount + 1) * 4;
    final runs = <_PapxRun>[];

    for (var i = 0; i < bteCount; i++) {
      final pn = tableView.getUint32(pnBase + i * 4, Endian.little) & 0x3FFFFF;
      final pageOffset = pn * 512;
      if (pageOffset + 512 > wordDoc.length) continue;

      final cpara = wordDoc[pageOffset + 511];
      if (cpara == 0 || (cpara + 1) * 4 + cpara * 13 > 511) continue;
      final pageView = ByteData.sublistView(wordDoc, pageOffset, pageOffset + 512);
      final rgbxBase = (cpara + 1) * 4;

      for (var p = 0; p < cpara; p++) {
        final fcStart = pageView.getUint32(p * 4, Endian.little);
        final fcEnd = pageView.getUint32((p + 1) * 4, Endian.little);
        if (fcEnd <= fcStart) continue;

        final bOffset = wordDoc[pageOffset + rgbxBase + p * 13];
        if (bOffset == 0) continue;
        final papxRel = bOffset * 2;
        if (papxRel + 2 > 511) continue;

        final cb = wordDoc[pageOffset + papxRel];
        int grpOffset;
        int grpLen;
        if (cb == 0) {
          final cb2 = wordDoc[pageOffset + papxRel + 1];
          grpOffset = papxRel + 2;
          grpLen = cb2 * 2;
        } else {
          grpOffset = papxRel + 1;
          grpLen = cb * 2 - 1;
        }
        if (grpLen < 2 || grpOffset + grpLen > 511) continue;

        final istd = pageView.getUint16(grpOffset, Endian.little);
        final style = _parsePapxSprms(
          wordDoc,
          pageOffset + grpOffset + 2,
          grpLen - 2,
          istd: istd,
        );
        runs.add(_PapxRun(fcStart, fcEnd, style));
      }
    }

    runs.sort((a, b) => a.fcStart.compareTo(b.fcStart));
    return runs;
  }

  static _CharStyle _parseChpxSprms(Uint8List data, int start, int length) {
    var bold = false;
    var italic = false;
    var underline = false;
    var strikethrough = false;
    double? fontSizePt;

    final end = math.min(data.length, start + length);
    var pos = start;
    while (pos + 2 <= end) {
      final sprm = data[pos] | (data[pos + 1] << 8);
      pos += 2;
      final opLen = _sprmOperandLength(sprm, data, pos, end);
      if (opLen < 0 || pos + opLen > end) break;

      switch (sprm) {
        case 0x0835: // sprmCFBold
          bold = data[pos] == 1;
        case 0x0836: // sprmCFItalic
          italic = data[pos] == 1;
        case 0x0837: // sprmCFStrike
          strikethrough = data[pos] == 1;
        case 0x2A3E: // sprmCKul
          underline = data[pos] != 0;
        case 0x4A43: // sprmCHps (half-points)
          if (opLen >= 2) {
            final hps = data[pos] | (data[pos + 1] << 8);
            if (hps >= 10 && hps <= 144) fontSizePt = hps / 2.0;
          }
        case 0x4A5E: // sprmCHpsBi (fallback)
          if (fontSizePt == null && opLen >= 2) {
            final hps = data[pos] | (data[pos + 1] << 8);
            if (hps >= 10 && hps <= 144) fontSizePt = hps / 2.0;
          }
      }
      pos += opLen;
    }

    return _CharStyle(
      bold: bold,
      italic: italic,
      underline: underline,
      strikethrough: strikethrough,
      fontSizePt: fontSizePt,
    );
  }

  static _ParaStyle _parsePapxSprms(
    Uint8List data,
    int start,
    int length, {
    required int istd,
  }) {
    var alignment = PreviewTextAlign.start;
    int? outlineLevel;
    var isListItem = false;

    // Built-in Word heading styles: istd 1 = Heading 1, 2 = Heading 2, 3 = Heading 3.
    if (istd >= 1 && istd <= 3) {
      outlineLevel = istd - 1;
    }

    final end = math.min(data.length, start + length);
    var pos = start;
    while (pos + 2 <= end) {
      final sprm = data[pos] | (data[pos + 1] << 8);
      pos += 2;
      final opLen = _sprmOperandLength(sprm, data, pos, end);
      if (opLen < 0 || pos + opLen > end) break;

      switch (sprm) {
        case 0x2403: // sprmPJc80
        case 0x2461: // sprmPJc
          alignment = switch (data[pos]) {
            1 => PreviewTextAlign.center,
            2 => PreviewTextAlign.end,
            3 => PreviewTextAlign.justify,
            _ => PreviewTextAlign.start,
          };
        case 0x2640: // sprmPOutLvl
          final lvl = data[pos];
          if (lvl <= 2) outlineLevel = lvl;
        case 0x460B: // sprmPIlfo
          if (opLen >= 2) {
            final ilfo = data[pos] | (data[pos + 1] << 8);
            if (ilfo > 0) isListItem = true;
          }
      }
      pos += opLen;
    }

    return _ParaStyle(
      alignment: alignment,
      outlineLevel: outlineLevel,
      isListItem: isListItem,
    );
  }

  static int _sprmOperandLength(int sprm, Uint8List data, int pos, int end) {
    final spra = (sprm >> 13) & 0x07;
    return switch (spra) {
      0 || 1 => 1,
      2 || 4 || 5 => 2,
      3 => 4,
      7 => 3,
      6 => () {
        if (sprm == 0xD608) {
          // sprmTDefTable: 2-byte size + 1.
          if (pos + 2 > end) return -1;
          return (data[pos] | (data[pos + 1] << 8)) + 1;
        }
        if (pos >= end) return -1;
        final len = data[pos];
        if (sprm == 0xC615 && len == 255) {
          // sprmPChgTabs special variable format.
          if (pos + 2 > end) return -1;
          final itbdDelMax = data[pos + 1];
          final addPos = pos + 2 + itbdDelMax * 4;
          if (addPos >= end) return -1;
          final itbdAddMax = data[addPos];
          return (addPos + 1 + itbdAddMax * 3) - pos;
        }
        return len + 1;
      }(),
      _ => -1,
    };
  }

  static _CharStyle _lookupChpx(List<_ChpxRun> runs, int fc) {
    if (runs.isEmpty) return _CharStyle.plain;
    var lo = 0;
    var hi = runs.length - 1;
    while (lo <= hi) {
      final mid = (lo + hi) >> 1;
      final r = runs[mid];
      if (fc < r.fcStart) {
        hi = mid - 1;
      } else if (fc >= r.fcEnd) {
        lo = mid + 1;
      } else {
        return r.style;
      }
    }
    return _CharStyle.plain;
  }

  static _ParaStyle _lookupPapx(List<_PapxRun> runs, int fc) {
    if (runs.isEmpty) return _ParaStyle.plain;
    var lo = 0;
    var hi = runs.length - 1;
    while (lo <= hi) {
      final mid = (lo + hi) >> 1;
      final r = runs[mid];
      if (fc < r.fcStart) {
        hi = mid - 1;
      } else if (fc >= r.fcEnd) {
        lo = mid + 1;
      } else {
        return r.style;
      }
    }
    return _ParaStyle.plain;
  }

  /// Cleans Word control codes (field instructions, soft breaks, table cells)
  /// and converts the extracted main-body characters + CHPX/PAPX styles into
  /// structured [PreviewDocBlock]s.
  static List<PreviewDocBlock> _buildBlocksFromStyledChars(
    List<_FcChar> chars,
    List<_ChpxRun> chpxRuns,
    List<_PapxRun> papxRuns,
  ) {
    final blocks = <PreviewDocBlock>[];
    final currentRow = <String>[];
    final pendingTableRows = <List<String>>[];
    final cellPlain = StringBuffer();
    final paraRuns = <PreviewTextRun>[];

    var fieldDepth = 0;
    var inFieldInstruction = 0;
    int? currentParaFc;

    void appendStyledChar(int fc, int codeUnit) {
      final style = _lookupChpx(chpxRuns, fc);
      final ch = String.fromCharCode(codeUnit);
      final next = PreviewTextRun(
        text: ch,
        bold: style.bold,
        italic: style.italic,
        underline: style.underline,
        strikethrough: style.strikethrough,
        fontSizePt: style.fontSizePt,
      );
      if (paraRuns.isNotEmpty && paraRuns.last.sameStyleAs(next)) {
        final prev = paraRuns.removeLast();
        paraRuns.add(
          PreviewTextRun(
            text: prev.text + ch,
            bold: prev.bold,
            italic: prev.italic,
            underline: prev.underline,
            strikethrough: prev.strikethrough,
            fontSizePt: prev.fontSizePt,
          ),
        );
      } else {
        paraRuns.add(next);
      }
    }

    void flushTable() {
      if (pendingTableRows.isNotEmpty) {
        blocks.add(
          PreviewDocBlock.table(List<List<String>>.from(pendingTableRows)),
        );
        pendingTableRows.clear();
      }
    }

    void flushParagraph(int? endFc) {
      final normalizedRuns = _trimAndNormalizeRuns(paraRuns);
      paraRuns.clear();
      cellPlain.clear();
      final lookupFc = endFc ?? currentParaFc;
      currentParaFc = null;
      if (normalizedRuns.isEmpty) return;

      flushTable();
      final plainText = normalizedRuns.map((r) => r.text).join();
      final paraStyle = lookupFc != null
          ? _lookupPapx(papxRuns, lookupFc)
          : _ParaStyle.plain;

      final kind = switch (paraStyle.outlineLevel) {
        0 => PreviewDocBlockKind.heading1,
        1 => PreviewDocBlockKind.heading2,
        2 => PreviewDocBlockKind.heading3,
        _ => paraStyle.isListItem
            ? PreviewDocBlockKind.listItem
            : PreviewDocBlockKind.paragraph,
      };

      blocks.add(
        PreviewDocBlock(
          kind: kind,
          text: plainText,
          runs: normalizedRuns,
          alignment: paraStyle.alignment,
        ),
      );
    }

    for (final c in chars) {
      final code = c.codeUnit;
      if (code == 0x13) {
        fieldDepth++;
        inFieldInstruction++;
        continue;
      }
      if (code == 0x14) {
        if (inFieldInstruction > 0) inFieldInstruction--;
        continue;
      }
      if (code == 0x15) {
        if (fieldDepth > 0) fieldDepth--;
        if (inFieldInstruction > fieldDepth) inFieldInstruction = fieldDepth;
        continue;
      }
      if (inFieldInstruction > 0) continue;

      if (code == 0x01 ||
          code == 0x02 ||
          code == 0x03 ||
          code == 0x04 ||
          code == 0x05 ||
          code == 0x08 ||
          code == 0x1F) {
        continue;
      }

      if (code == 0x07) {
        final cellText = _normalizeParagraph(cellPlain.toString());
        cellPlain.clear();
        paraRuns.clear();
        currentParaFc = null;
        if (cellText.isEmpty && currentRow.isNotEmpty) {
          pendingTableRows.add(List<String>.from(currentRow));
          currentRow.clear();
        } else {
          currentRow.add(cellText);
        }
        continue;
      }

      if (code == 0x0D || code == 0x0C || code == 0x0E) {
        if (currentRow.isNotEmpty) {
          if (cellPlain.isNotEmpty) cellPlain.write('\n');
        } else {
          flushParagraph(c.fc);
        }
        continue;
      }

      if (code == 0x0B) {
        currentParaFc ??= c.fc;
        cellPlain.write('\n');
        appendStyledChar(c.fc, 0x0A);
        continue;
      }

      if (code < 0x20 && code != 0x09) continue;

      currentParaFc ??= c.fc;
      cellPlain.writeCharCode(code);
      appendStyledChar(c.fc, code == 0x09 ? 0x20 : code);
    }

    if (currentRow.isNotEmpty) {
      final tail = _normalizeParagraph(cellPlain.toString());
      cellPlain.clear();
      if (tail.isNotEmpty) currentRow.add(tail);
      pendingTableRows.add(List<String>.from(currentRow));
      currentRow.clear();
    }
    flushTable();
    flushParagraph(currentParaFc);

    return blocks;
  }

  static List<PreviewTextRun> _trimAndNormalizeRuns(List<PreviewTextRun> runs) {
    if (runs.isEmpty) return const [];
    final normalized = <PreviewTextRun>[];
    for (final run in runs) {
      final collapsed = run.text.replaceAll(RegExp(r'[ \t]+'), ' ');
      if (collapsed.isEmpty) continue;
      normalized.add(
        PreviewTextRun(
          text: collapsed,
          bold: run.bold,
          italic: run.italic,
          underline: run.underline,
          strikethrough: run.strikethrough,
          fontSizePt: run.fontSizePt,
        ),
      );
    }
    while (normalized.isNotEmpty) {
      final first = normalized.first;
      final trimmed = first.text.trimLeft();
      if (trimmed.isEmpty) {
        normalized.removeAt(0);
      } else {
        normalized[0] = PreviewTextRun(
          text: trimmed,
          bold: first.bold,
          italic: first.italic,
          underline: first.underline,
          strikethrough: first.strikethrough,
          fontSizePt: first.fontSizePt,
        );
        break;
      }
    }
    while (normalized.isNotEmpty) {
      final last = normalized.last;
      final trimmed = last.text.trimRight();
      if (trimmed.isEmpty) {
        normalized.removeLast();
      } else {
        normalized[normalized.length - 1] = PreviewTextRun(
          text: trimmed,
          bold: last.bold,
          italic: last.italic,
          underline: last.underline,
          strikethrough: last.strikethrough,
          fontSizePt: last.fontSizePt,
        );
        break;
      }
    }
    return normalized;
  }

  static String _normalizeParagraph(String raw) {
    final lines = raw
        .split('\n')
        .map((line) => line.replaceAll(RegExp(r'[ \t]+'), ' ').trim())
        .where((line) => line.isNotEmpty)
        .toList();
    return lines.join('\n');
  }
}

class _FcChar {
  final int fc;
  final int codeUnit;

  const _FcChar(this.fc, this.codeUnit);
}

class _CharStyle {
  static const plain = _CharStyle();

  final bool bold;
  final bool italic;
  final bool underline;
  final bool strikethrough;
  final double? fontSizePt;

  const _CharStyle({
    this.bold = false,
    this.italic = false,
    this.underline = false,
    this.strikethrough = false,
    this.fontSizePt,
  });

  bool get hasAnyFormatting =>
      bold || italic || underline || strikethrough || fontSizePt != null;
}

class _ChpxRun {
  final int fcStart;
  final int fcEnd;
  final _CharStyle style;

  const _ChpxRun(this.fcStart, this.fcEnd, this.style);
}

class _ParaStyle {
  static const plain = _ParaStyle();

  final PreviewTextAlign alignment;
  final int? outlineLevel;
  final bool isListItem;

  const _ParaStyle({
    this.alignment = PreviewTextAlign.start,
    this.outlineLevel,
    this.isListItem = false,
  });
}

class _PapxRun {
  final int fcStart;
  final int fcEnd;
  final _ParaStyle style;

  const _PapxRun(this.fcStart, this.fcEnd, this.style);
}

class _CfbDirEntry {
  final String name;
  final int type;
  final int startSector;
  final int size;

  const _CfbDirEntry({
    required this.name,
    required this.type,
    required this.startSector,
    required this.size,
  });
}

/// Minimal OLE2 Compound Binary File (MS-CFB) reader supporting v3 (512-byte
/// sectors) and v4 (4096-byte sectors), FAT, MiniFAT, and DIFAT chains.
class _CfbContainer {
  final Uint8List _bytes;
  final int _sectorSize;
  final int _miniSectorSize;
  final int _miniStreamCutoff;
  final List<int> _fat;
  final List<int> _miniFat;
  final Uint8List _miniStream;
  final List<_CfbDirEntry> _entries;

  const _CfbContainer({
    required Uint8List bytes,
    required int sectorSize,
    required int miniSectorSize,
    required int miniStreamCutoff,
    required List<int> fat,
    required List<int> miniFat,
    required Uint8List miniStream,
    required List<_CfbDirEntry> entries,
  }) : _bytes = bytes,
       _sectorSize = sectorSize,
       _miniSectorSize = miniSectorSize,
       _miniStreamCutoff = miniStreamCutoff,
       _fat = fat,
       _miniFat = miniFat,
       _miniStream = miniStream,
       _entries = entries;

  static _CfbContainer? parse(Uint8List bytes) {
    if (bytes.length < 512) return null;
    final header = ByteData.sublistView(bytes, 0, 512);
    final sectorShift = header.getUint16(0x1E, Endian.little);
    final miniSectorShift = header.getUint16(0x20, Endian.little);
    if (sectorShift < 7 ||
        sectorShift > 16 ||
        miniSectorShift < 4 ||
        miniSectorShift > sectorShift) {
      return null;
    }

    final sectorSize = 1 << sectorShift;
    final miniSectorSize = 1 << miniSectorShift;
    final firstDirSector = header.getUint32(0x30, Endian.little);
    final miniStreamCutoff = header.getUint32(0x38, Endian.little);
    final firstMiniFatSector = header.getUint32(0x3C, Endian.little);
    final firstDifatSector = header.getUint32(0x44, Endian.little);
    final numDifatSectors = header.getUint32(0x48, Endian.little);

    // 1. Collect FAT sector indices from header DIFAT + chained DIFAT sectors.
    final fatSectors = <int>[];
    for (var i = 0; i < 109; i++) {
      final sect = header.getUint32(0x4C + i * 4, Endian.little);
      if (sect <= Ole2DocParser._maxRegSect) {
        fatSectors.add(sect);
      }
    }

    var difatSector = firstDifatSector;
    var difatSteps = 0;
    final entriesPerDifat = (sectorSize ~/ 4) - 1;
    while (difatSector <= Ole2DocParser._maxRegSect &&
        difatSteps < numDifatSectors &&
        difatSteps < 1024) {
      difatSteps++;
      final offset = (difatSector + 1) * sectorSize;
      if (offset + sectorSize > bytes.length) break;
      final view = ByteData.sublistView(bytes, offset, offset + sectorSize);
      for (var i = 0; i < entriesPerDifat; i++) {
        final sect = view.getUint32(i * 4, Endian.little);
        if (sect <= Ole2DocParser._maxRegSect) {
          fatSectors.add(sect);
        }
      }
      difatSector = view.getUint32(entriesPerDifat * 4, Endian.little);
    }

    // 2. Build FAT table.
    final fat = <int>[];
    final intsPerSector = sectorSize ~/ 4;
    for (final sect in fatSectors) {
      final offset = (sect + 1) * sectorSize;
      if (offset + sectorSize > bytes.length) continue;
      final view = ByteData.sublistView(bytes, offset, offset + sectorSize);
      for (var i = 0; i < intsPerSector; i++) {
        fat.add(view.getUint32(i * 4, Endian.little));
      }
    }
    if (fat.isEmpty) return null;

    // 3. Read Directory stream.
    final dirBytes = _readFatChain(bytes, sectorSize, fat, firstDirSector, null);
    final entries = <_CfbDirEntry>[];
    for (var off = 0; off + 128 <= dirBytes.length; off += 128) {
      final entryView = ByteData.sublistView(dirBytes, off, off + 128);
      final nameLenBytes = entryView.getUint16(64, Endian.little);
      final type = dirBytes[off + 66];
      if (type == 0) continue;
      final charCount = math.max(0, math.min(31, (nameLenBytes ~/ 2) - 1));
      final nameUnits = <int>[];
      for (var c = 0; c < charCount; c++) {
        nameUnits.add(entryView.getUint16(c * 2, Endian.little));
      }
      final startSector = entryView.getUint32(116, Endian.little);
      final size = entryView.getUint32(120, Endian.little);
      entries.add(
        _CfbDirEntry(
          name: String.fromCharCodes(nameUnits),
          type: type,
          startSector: startSector,
          size: size,
        ),
      );
    }
    if (entries.isEmpty) return null;

    // 4. Build MiniFAT and Root MiniStream.
    final miniFat = <int>[];
    if (firstMiniFatSector <= Ole2DocParser._maxRegSect) {
      final miniFatBytes = _readFatChain(
        bytes,
        sectorSize,
        fat,
        firstMiniFatSector,
        null,
      );
      final mfView = ByteData.sublistView(miniFatBytes);
      for (var i = 0; i + 4 <= miniFatBytes.length; i += 4) {
        miniFat.add(mfView.getUint32(i, Endian.little));
      }
    }

    final root = entries.where((e) => e.type == 5).firstOrNull;
    final miniStream = root != null && root.startSector <= Ole2DocParser._maxRegSect
        ? _readFatChain(bytes, sectorSize, fat, root.startSector, root.size)
        : Uint8List(0);

    return _CfbContainer(
      bytes: bytes,
      sectorSize: sectorSize,
      miniSectorSize: miniSectorSize,
      miniStreamCutoff: miniStreamCutoff,
      fat: fat,
      miniFat: miniFat,
      miniStream: miniStream,
      entries: entries,
    );
  }

  Uint8List? readStreamByName(String name) {
    final target = name.toLowerCase();
    for (final entry in _entries) {
      if (entry.type == 2 && entry.name.toLowerCase() == target) {
        if (entry.size == 0) return Uint8List(0);
        if (entry.size < _miniStreamCutoff && _miniStream.isNotEmpty) {
          return _readMiniChain(entry.startSector, entry.size);
        }
        return _readFatChain(
          _bytes,
          _sectorSize,
          _fat,
          entry.startSector,
          entry.size,
        );
      }
    }
    return null;
  }

  Uint8List _readMiniChain(int startSector, int size) {
    final out = BytesBuilder(copy: false);
    var sector = startSector;
    var remaining = size;
    final visited = <int>{};

    while (remaining > 0 &&
        sector <= Ole2DocParser._maxRegSect &&
        visited.add(sector)) {
      final offset = sector * _miniSectorSize;
      if (offset >= _miniStream.length) break;
      final take = math.min(
        remaining,
        math.min(_miniSectorSize, _miniStream.length - offset),
      );
      out.add(_miniStream.sublist(offset, offset + take));
      remaining -= take;
      if (sector >= _miniFat.length) break;
      sector = _miniFat[sector];
    }

    return out.toBytes();
  }

  static Uint8List _readFatChain(
    Uint8List bytes,
    int sectorSize,
    List<int> fat,
    int startSector,
    int? maxLength,
  ) {
    final out = BytesBuilder(copy: false);
    var sector = startSector;
    var remaining = maxLength;
    final visited = <int>{};

    while (sector <= Ole2DocParser._maxRegSect &&
        sector != Ole2DocParser._endOfChain &&
        sector != Ole2DocParser._freeSect &&
        visited.add(sector)) {
      final offset = (sector + 1) * sectorSize;
      if (offset >= bytes.length) break;
      final available = math.min(sectorSize, bytes.length - offset);
      final take = remaining != null ? math.min(remaining, available) : available;
      out.add(bytes.sublist(offset, offset + take));
      if (remaining != null) {
        remaining -= take;
        if (remaining <= 0) break;
      }
      if (sector >= fat.length) break;
      sector = fat[sector];
    }

    return out.toBytes();
  }
}
