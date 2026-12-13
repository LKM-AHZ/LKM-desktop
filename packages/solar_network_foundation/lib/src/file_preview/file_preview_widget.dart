import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart' as flutter;
import 'package:flutter/services.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:gap/gap.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';

import '../format.dart';
import 'file_preview_parsers.dart';
import 'file_preview_types.dart';

/// Builder hook allowing host apps to render Markdown with their own
/// app-styled renderer (e.g. custom syntax highlighting, links, or themes).
typedef SolarPreviewMarkdownBuilder =
    Widget Function(BuildContext context, String source);

const _kMonospaceFontFallback = <String>[
  'SF Mono',
  'Menlo',
  'JetBrains Mono',
  'Roboto Mono',
  'Consolas',
  'Courier New',
  'monospace',
];

TextStyle _resolveCodeStyle(
  ThemeData theme, {
  TextStyle? override,
  double fontSize = 13,
  double height = 1.55,
  Color? color,
  Color? backgroundColor,
}) {
  final base =
      override ??
      TextStyle(
        fontFamily: _kMonospaceFontFallback.first,
        fontFamilyFallback: _kMonospaceFontFallback.sublist(1),
      );
  return base.copyWith(
    fontSize: fontSize,
    height: height,
    color: color ?? theme.colorScheme.onSurface,
    backgroundColor: backgroundColor,
  );
}

MarkdownStyleSheet _buildThemedMarkdownStyleSheet(
  BuildContext context,
  ThemeData theme, {
  TextStyle? codeTextStyle,
  bool compact = false,
}) {
  final scheme = theme.colorScheme;
  final isDark = theme.brightness == Brightness.dark;
  final base = MarkdownStyleSheet.fromTheme(flutter.Theme.of(context));
  final body = theme.textTheme.bodyMedium?.copyWith(
    fontSize: compact ? 13 : null,
    height: compact ? 1.55 : 1.65,
    color: scheme.onSurface,
  );
  final inlineCode = _resolveCodeStyle(
    theme,
    override: codeTextStyle,
    fontSize: ((body?.fontSize ?? 14) - 1).clamp(11.5, 15.0).toDouble(),
    height: 1.4,
    color: scheme.primary,
    backgroundColor: scheme.surfaceContainerHighest.withValues(
      alpha: isDark ? 0.9 : 0.75,
    ),
  );
  return base.copyWith(
    p: body,
    a: (body ?? base.a)?.copyWith(
      color: scheme.primary,
      decoration: TextDecoration.underline,
      decorationColor: scheme.primary.withValues(alpha: 0.45),
    ),
    h1: (compact ? theme.textTheme.titleMedium : theme.textTheme.headlineSmall)
        ?.copyWith(fontWeight: FontWeight.w700, color: scheme.onSurface),
    h2: (compact ? theme.textTheme.titleSmall : theme.textTheme.titleLarge)
        ?.copyWith(fontWeight: FontWeight.w700, color: scheme.onSurface),
    h3: (compact ? theme.textTheme.bodyLarge : theme.textTheme.titleMedium)
        ?.copyWith(fontWeight: FontWeight.w600, color: scheme.onSurface),
    h4: theme.textTheme.titleSmall?.copyWith(
      fontWeight: FontWeight.w600,
      color: scheme.onSurface,
    ),
    h5: theme.textTheme.bodyLarge?.copyWith(
      fontWeight: FontWeight.w600,
      color: scheme.onSurface,
    ),
    h6: theme.textTheme.bodyMedium?.copyWith(
      fontWeight: FontWeight.w600,
      color: scheme.onSurfaceVariant,
    ),
    em: body?.copyWith(fontStyle: FontStyle.italic),
    strong: body?.copyWith(fontWeight: FontWeight.w700),
    del: body?.copyWith(
      decoration: TextDecoration.lineThrough,
      color: scheme.onSurfaceVariant,
    ),
    listBullet: body?.copyWith(color: scheme.primary),
    blockquote: body?.copyWith(color: scheme.onSurfaceVariant),
    blockquotePadding: const EdgeInsets.fromLTRB(12, 6, 10, 6),
    blockquoteDecoration: BoxDecoration(
      border: Border(
        left: BorderSide(
          color: scheme.primary.withValues(alpha: 0.6),
          width: 3,
        ),
      ),
      color: scheme.surfaceContainer.withValues(alpha: 0.5),
      borderRadius: const BorderRadius.horizontal(right: Radius.circular(8)),
    ),
    code: inlineCode,
    codeblockPadding: EdgeInsets.fromLTRB(
      compact ? 10 : 14,
      compact ? 8 : 12,
      compact ? 10 : 14,
      compact ? 8 : 12,
    ),
    codeblockDecoration: BoxDecoration(
      color: isDark
          ? scheme.surfaceContainerHigh
          : scheme.surfaceContainerHighest.withValues(alpha: 0.65),
      borderRadius: BorderRadius.circular(compact ? 8 : 12),
      border: Border.all(
        color: scheme.outlineVariant.withValues(alpha: 0.4),
      ),
    ),
    horizontalRuleDecoration: BoxDecoration(
      border: Border(
        bottom: BorderSide(
          color: scheme.outlineVariant.withValues(alpha: 0.55),
          width: 1,
        ),
      ),
    ),
    tableHead: theme.textTheme.bodySmall?.copyWith(
      fontWeight: FontWeight.w600,
      color: scheme.onSurface,
    ),
    tableBody: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurface),
    tableBorder: TableBorder.all(
      color: scheme.outlineVariant.withValues(alpha: 0.4),
      borderRadius: BorderRadius.circular(8),
    ),
    tableCellsPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
    blockSpacing: compact ? 8 : 12,
  );
}

/// Fetches a remote file via [dio], parses it with [FilePreviewEngine], and
/// renders it with [SolarFilePreviewWidget].
class SolarRemoteFilePreview extends StatefulWidget {
  final Dio dio;
  final String uri;
  final String filename;
  final String mimeType;
  final int? fileSize;
  final int maxPreviewBytes;
  final WidgetBuilder? fallbackBuilder;
  final VoidCallback? onCopied;

  /// When true, renders an embedded, chrome-free preview suitable for inline
  /// cards (e.g. chat messages or feed attachments).
  final bool compact;

  /// When false, renders directly on the parent surface without wrapping the
  /// preview in a bordered card container.
  final bool showFrame;

  /// Optional custom Markdown body builder for host-app styling/extensions.
  final SolarPreviewMarkdownBuilder? markdownBuilder;

  /// Optional monospace text style override (e.g. from Google Fonts).
  final TextStyle? codeTextStyle;

  const SolarRemoteFilePreview({
    super.key,
    required this.dio,
    required this.uri,
    required this.filename,
    required this.mimeType,
    this.fileSize,
    this.maxPreviewBytes = 25 * 1024 * 1024,
    this.fallbackBuilder,
    this.onCopied,
    this.compact = false,
    this.showFrame = true,
    this.markdownBuilder,
    this.codeTextStyle,
  });

  @override
  State<SolarRemoteFilePreview> createState() => _SolarRemoteFilePreviewState();
}

class _SolarRemoteFilePreviewState extends State<SolarRemoteFilePreview> {
  late Future<FilePreviewDocument> _future;
  int _receivedBytes = 0;
  int _totalBytes = 0;
  bool _parsing = false;

  @override
  void initState() {
    super.initState();
    _totalBytes = widget.fileSize ?? 0;
    _future = _load();
  }

  @override
  void didUpdateWidget(SolarRemoteFilePreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.uri != widget.uri ||
        oldWidget.filename != widget.filename ||
        oldWidget.mimeType != widget.mimeType) {
      _receivedBytes = 0;
      _totalBytes = widget.fileSize ?? 0;
      _parsing = false;
      _future = _load();
    }
  }

  Future<FilePreviewDocument> _load() async {
    if (widget.fileSize != null && widget.fileSize! > widget.maxPreviewBytes) {
      return UnsupportedPreviewDocument(
        'filePreviewTooLarge'.tr(args: [formatFileSize(widget.fileSize!)]),
      );
    }

    final response = await widget.dio.get<List<int>>(
      widget.uri,
      options: Options(responseType: ResponseType.bytes),
      onReceiveProgress: (received, total) {
        if (!mounted) return;
        final resolvedTotal = total > 0 ? total : (widget.fileSize ?? 0);
        setState(() {
          _receivedBytes = received;
          _totalBytes = resolvedTotal;
        });
      },
    );
    final raw = response.data;
    if (raw == null) {
      return UnsupportedPreviewDocument('filePreviewEmptyResponse'.tr());
    }
    if (mounted) {
      setState(() => _parsing = true);
    }
    final bytes = raw is Uint8List ? raw : Uint8List.fromList(raw);
    return FilePreviewEngine.parseBytes(
      bytes: bytes,
      filename: widget.filename,
      mimeType: widget.mimeType,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return FutureBuilder<FilePreviewDocument>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          final double? progress = !_parsing && _totalBytes > 0 && _receivedBytes > 0
              ? (_receivedBytes / _totalBytes).clamp(0.0, 1.0)
              : null;

          if (widget.compact) {
            return Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 2,
                ),
              ),
            );
          }

          final String statusText;
          if (_parsing) {
            statusText = 'filePreviewPreparing'.tr();
          } else if (progress != null) {
            final pct = (progress * 100).round();
            statusText = 'filePreviewDownloadingProgress'.tr(
              args: [
                '$pct',
                formatFileSize(_receivedBytes),
                formatFileSize(_totalBytes),
              ],
            );
          } else if (_receivedBytes > 0) {
            statusText = 'filePreviewDownloadingBytes'.tr(
              args: [formatFileSize(_receivedBytes)],
            );
          } else {
            statusText = 'filePreviewDownloading'.tr();
          }

          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 220,
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 4,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const Gap(12),
                  Text(
                    statusText,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        if (snapshot.hasError) {
          if (widget.compact) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Symbols.error_outline,
                      size: 24,
                      color: scheme.onSurfaceVariant,
                    ),
                    const Gap(6),
                    Text(
                      'filePreviewLoadError'.tr(),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 380),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Symbols.error_outline,
                      size: 36,
                      color: scheme.onSurfaceVariant,
                    ),
                    const Gap(12),
                    Text(
                      'filePreviewLoadError'.tr(),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Gap(6),
                    Text(
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const Gap(16),
                    FilledButton.tonalIcon(
                      onPressed: () => setState(() {
                        _receivedBytes = 0;
                        _totalBytes = widget.fileSize ?? 0;
                        _parsing = false;
                        _future = _load();
                      }),
                      icon: const Icon(Symbols.refresh, size: 18),
                      label: Text('retry'.tr()),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final doc = snapshot.data;
        if (doc == null) {
          return widget.fallbackBuilder?.call(context) ??
              const SizedBox.shrink();
        }

        return SolarFilePreviewWidget(
          document: doc,
          filename: widget.filename,
          fileSize: widget.fileSize,
          fallbackBuilder: widget.fallbackBuilder,
          onCopied: widget.onCopied,
          compact: widget.compact,
          showFrame: widget.showFrame,
          markdownBuilder: widget.markdownBuilder,
          codeTextStyle: widget.codeTextStyle,
        );
      },
    );
  }
}

/// Renders a parsed [FilePreviewDocument] with a tailored UI per format.
class SolarFilePreviewWidget extends StatelessWidget {
  final FilePreviewDocument document;
  final String filename;
  final int? fileSize;
  final WidgetBuilder? fallbackBuilder;
  final VoidCallback? onCopied;
  final bool compact;
  final bool showFrame;
  final SolarPreviewMarkdownBuilder? markdownBuilder;
  final TextStyle? codeTextStyle;

  const SolarFilePreviewWidget({
    super.key,
    required this.document,
    required this.filename,
    this.fileSize,
    this.fallbackBuilder,
    this.onCopied,
    this.compact = false,
    this.showFrame = true,
    this.markdownBuilder,
    this.codeTextStyle,
  });

  @override
  Widget build(BuildContext context) {
    return switch (document) {
      PdfPreviewDocument() => _PdfPreviewView(
        document: document as PdfPreviewDocument,
        fileSize: fileSize,
        compact: compact,
        showFrame: showFrame,
      ),
      MarkdownPreviewDocument() => _MarkdownPreviewView(
        document: document as MarkdownPreviewDocument,
        fileSize: fileSize,
        onCopied: onCopied,
        compact: compact,
        showFrame: showFrame,
        markdownBuilder: markdownBuilder,
        codeTextStyle: codeTextStyle,
      ),
      RichTextPreviewDocument() => _RichTextPreviewView(
        document: document as RichTextPreviewDocument,
        filename: filename,
        fileSize: fileSize,
        onCopied: onCopied,
        compact: compact,
        showFrame: showFrame,
      ),
      PresentationPreviewDocument() => _PresentationPreviewView(
        document: document as PresentationPreviewDocument,
        fileSize: fileSize,
        compact: compact,
        showFrame: showFrame,
      ),
      SpreadsheetPreviewDocument() => _SpreadsheetPreviewView(
        document: document as SpreadsheetPreviewDocument,
        fileSize: fileSize,
        compact: compact,
        showFrame: showFrame,
      ),
      ArchivePreviewDocument() => _ArchivePreviewView(
        document: document as ArchivePreviewDocument,
        compact: compact,
        showFrame: showFrame,
        codeTextStyle: codeTextStyle,
      ),
      CodePreviewDocument() => _CodePreviewView(
        document: document as CodePreviewDocument,
        fileSize: fileSize,
        onCopied: onCopied,
        compact: compact,
        showFrame: showFrame,
        codeTextStyle: codeTextStyle,
      ),
      UnsupportedPreviewDocument(:final reason) =>
        fallbackBuilder?.call(context) ??
            Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  reason,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
    };
  }
}

// -----------------------------------------------------------------------------
// Shared preview container shell
// -----------------------------------------------------------------------------

class _PreviewFrame extends StatelessWidget {
  final Widget toolbar;
  final Widget child;
  final double maxWidth;
  final bool showFrame;

  const _PreviewFrame({
    required this.toolbar,
    required this.child,
    this.maxWidth = 960,
    this.showFrame = true,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (!showFrame) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: scheme.outlineVariant.withValues(alpha: 0.22),
                ),
              ),
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: toolbar,
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: child,
              ),
            ),
          ),
        ],
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.35),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainer,
                  border: Border(
                    bottom: BorderSide(
                      color: scheme.outlineVariant.withValues(alpha: 0.3),
                    ),
                  ),
                ),
                child: toolbar,
              ),
              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }
}

class _FormatBadge extends StatelessWidget {
  final String label;

  const _FormatBadge(this.label);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: scheme.onPrimaryContainer,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _NoteBanner extends StatelessWidget {
  final String message;

  const _NoteBanner(this.message);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            Symbols.info,
            size: 18,
            color: scheme.onSecondaryContainer,
          ),
          const Gap(10),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSecondaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// 0. PDF preview (pdfrx)
// -----------------------------------------------------------------------------

class _PdfPreviewView extends StatefulWidget {
  final PdfPreviewDocument document;
  final int? fileSize;
  final bool compact;
  final bool showFrame;

  const _PdfPreviewView({
    required this.document,
    this.fileSize,
    this.compact = false,
    this.showFrame = true,
  });

  @override
  State<_PdfPreviewView> createState() => _PdfPreviewViewState();
}

class _PdfPreviewViewState extends State<_PdfPreviewView> {
  final PdfViewerController _controller = PdfViewerController();
  int _pageCount = 0;
  int _currentPage = 1;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final viewer = PdfViewer.data(
      widget.document.bytes,
      sourceName: widget.document.sourceName,
      controller: _controller,
      params: PdfViewerParams(
        backgroundColor: Colors.transparent,
        layoutStrategy: SequentialPagesLayout(
          margin: widget.compact ? 4 : 16,
          spacing: widget.compact ? 6 : 12,
          fitMode: PdfFitMode.fit,
        ),
        onViewerReady: (document, controller) {
          if (!mounted) return;
          setState(() {
            _pageCount = document.pages.length;
            _currentPage = controller.pageNumber ?? 1;
          });
        },
        onPageChanged: (pageNumber) {
          if (!mounted || pageNumber == null) return;
          if (_currentPage != pageNumber) {
            setState(() => _currentPage = pageNumber);
          }
        },
      ),
    );

    if (widget.compact) return viewer;

    return _PreviewFrame(
      maxWidth: double.infinity,
      showFrame: widget.showFrame,
      toolbar: Row(
        children: [
          const _FormatBadge('PDF'),
          const Gap(10),
          Expanded(
            child: Text(
              [
                if (_pageCount > 0)
                  'filePreviewPageProgress'.tr(
                    args: ['$_currentPage', '$_pageCount'],
                  ),
                if (widget.fileSize != null && widget.fileSize! > 0)
                  formatFileSize(widget.fileSize!),
              ].join(' · '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: _pageCount > 0 ? FontWeight.w600 : null,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          if (_pageCount > 1) ...[
            IconButton(
              tooltip: 'filePreviewPreviousPage'.tr(),
              visualDensity: VisualDensity.compact,
              onPressed: _controller.isReady && _currentPage > 1
                  ? () => _controller.goToPage(pageNumber: _currentPage - 1)
                  : null,
              icon: const Icon(Symbols.chevron_left, size: 20),
            ),
            IconButton(
              tooltip: 'filePreviewNextPage'.tr(),
              visualDensity: VisualDensity.compact,
              onPressed: _controller.isReady && _currentPage < _pageCount
                  ? () => _controller.goToPage(pageNumber: _currentPage + 1)
                  : null,
              icon: const Icon(Symbols.chevron_right, size: 20),
            ),
          ],
          IconButton(
            tooltip: 'filePreviewZoomOut'.tr(),
            visualDensity: VisualDensity.compact,
            onPressed: _controller.isReady ? () => _controller.zoomDown() : null,
            icon: const Icon(Symbols.zoom_out, size: 18),
          ),
          IconButton(
            tooltip: 'filePreviewZoomIn'.tr(),
            visualDensity: VisualDensity.compact,
            onPressed: _controller.isReady ? () => _controller.zoomUp() : null,
            icon: const Icon(Symbols.zoom_in, size: 18),
          ),
        ],
      ),
      child: viewer,
    );
  }
}

// -----------------------------------------------------------------------------
// 1. Markdown preview (Rendered / Raw toggle)
// -----------------------------------------------------------------------------

class _MarkdownPreviewView extends StatefulWidget {
  final MarkdownPreviewDocument document;
  final int? fileSize;
  final VoidCallback? onCopied;
  final bool compact;
  final bool showFrame;
  final SolarPreviewMarkdownBuilder? markdownBuilder;
  final TextStyle? codeTextStyle;

  const _MarkdownPreviewView({
    required this.document,
    this.fileSize,
    this.onCopied,
    this.compact = false,
    this.showFrame = true,
    this.markdownBuilder,
    this.codeTextStyle,
  });

  @override
  State<_MarkdownPreviewView> createState() => _MarkdownPreviewViewState();
}

class _MarkdownPreviewViewState extends State<_MarkdownPreviewView> {
  bool _showRaw = false;

  Widget _buildRenderedMarkdown(BuildContext context, ThemeData theme) {
    final custom = widget.markdownBuilder;
    if (custom != null) {
      return custom(context, widget.document.source);
    }
    return MarkdownBody(
      data: widget.document.source,
      selectable: false,
      softLineBreak: true,
      styleSheet: _buildThemedMarkdownStyleSheet(
        context,
        theme,
        codeTextStyle: widget.codeTextStyle,
        compact: widget.compact,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    if (widget.compact) {
      final rendered = _buildRenderedMarkdown(context, theme);
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
        child: SelectionContainer.maybeOf(context) != null
            ? rendered
            : SelectionArea(child: rendered),
      );
    }

    final lineCount = widget.document.source.split('\n').length;
    final rendered = _buildRenderedMarkdown(context, theme);

    return _PreviewFrame(
      maxWidth: 860,
      showFrame: widget.showFrame,
      toolbar: Row(
        children: [
          const _FormatBadge('MARKDOWN'),
          const Gap(10),
          Expanded(
            child: Text(
              [
                (lineCount == 1 ? 'filePreviewLine' : 'filePreviewLines').tr(
                  args: ['$lineCount'],
                ),
                if (widget.fileSize != null && widget.fileSize! > 0)
                  formatFileSize(widget.fileSize!),
              ].join(' · '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const Gap(8),
          Flexible(
            flex: 0,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 260),
              child: SegmentedButton<bool>(
                showSelectedIcon: false,
                style: const ButtonStyle(
                  visualDensity: VisualDensity.compact,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: WidgetStatePropertyAll(
                    EdgeInsets.symmetric(horizontal: 10),
                  ),
                ),
                segments: [
                  ButtonSegment(
                    value: false,
                    label: Text(
                      'filePreviewRendered'.tr(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  ButtonSegment(
                    value: true,
                    label: Text(
                      'filePreviewRaw'.tr(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
                selected: {_showRaw},
                onSelectionChanged: (set) => setState(() => _showRaw = set.first),
              ),
            ),
          ),
          const Gap(6),
          IconButton(
            tooltip: 'filePreviewCopyMarkdown'.tr(),
            visualDensity: VisualDensity.compact,
            onPressed: () {
              Clipboard.setData(ClipboardData(text: widget.document.source));
              widget.onCopied?.call();
            },
            icon: Icon(
              Symbols.content_copy,
              size: 18,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      child: _showRaw
          ? SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: SelectableText(
                widget.document.source,
                style: _resolveCodeStyle(
                  theme,
                  override: widget.codeTextStyle,
                  fontSize: 13,
                  height: 1.55,
                  color: scheme.onSurface,
                ),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: SelectionContainer.maybeOf(context) != null
                  ? rendered
                  : SelectionArea(child: rendered),
            ),
    );
  }
}

// -----------------------------------------------------------------------------
// 2. Word / Rich Text preview (.docx, .doc, .odt, .rtf)
// -----------------------------------------------------------------------------

class _RichTextPreviewView extends StatelessWidget {
  final RichTextPreviewDocument document;
  final String filename;
  final int? fileSize;
  final VoidCallback? onCopied;
  final bool compact;
  final bool showFrame;

  const _RichTextPreviewView({
    required this.document,
    required this.filename,
    this.fileSize,
    this.onCopied,
    this.compact = false,
    this.showFrame = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ext = normalizedFileExtension(filename).toUpperCase();

    final body = document.blocks.isEmpty
        ? Center(
            child: Text(
              'filePreviewNoReadableText'.tr(),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          )
        : SelectionArea(
            child: ListView(
              padding: compact
                  ? const EdgeInsets.fromLTRB(14, 12, 14, 14)
                  : const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
              children: [
                if (!compact && document.note != null)
                  _NoteBanner(document.note!),
                for (final block in compact
                    ? document.blocks.take(24)
                    : document.blocks)
                  _buildBlock(context, block),
              ],
            ),
          );

    if (compact) return body;

    return _PreviewFrame(
      maxWidth: 820,
      showFrame: showFrame,
      toolbar: Row(
        children: [
          _FormatBadge(ext.isEmpty ? 'DOC' : ext),
          const Gap(10),
          Expanded(
            child: Text(
              [
                (document.blocks.length == 1
                        ? 'filePreviewBlock'
                        : 'filePreviewBlocks')
                    .tr(args: ['${document.blocks.length}']),
                if (fileSize != null && fileSize! > 0)
                  formatFileSize(fileSize!),
              ].join(' · '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          IconButton(
            tooltip: 'filePreviewCopyText'.tr(),
            visualDensity: VisualDensity.compact,
            onPressed: () {
              Clipboard.setData(ClipboardData(text: document.toPlainText()));
              onCopied?.call();
            },
            icon: Icon(
              Symbols.content_copy,
              size: 18,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      child: body,
    );
  }

  TextAlign _toTextAlign(PreviewTextAlign align) => switch (align) {
    PreviewTextAlign.center => TextAlign.center,
    PreviewTextAlign.end => TextAlign.end,
    PreviewTextAlign.justify => TextAlign.justify,
    PreviewTextAlign.start => TextAlign.start,
  };

  Widget _buildStyledText(
    PreviewDocBlock block,
    TextStyle? baseStyle, {
    bool allowRunFontSize = true,
  }) {
    final textAlign = _toTextAlign(block.alignment);
    if (block.runs.isEmpty) {
      return Text(block.text, style: baseStyle, textAlign: textAlign);
    }

    final baseSize = baseStyle?.fontSize ?? 14.0;
    return Text.rich(
      TextSpan(
        style: baseStyle,
        children: [
          for (final run in block.runs)
            TextSpan(
              text: run.text,
              style: _runStyle(
                run,
                baseStyle: baseStyle,
                baseSize: baseSize,
                allowFontSize: allowRunFontSize,
              ),
            ),
        ],
      ),
      textAlign: textAlign,
    );
  }

  TextStyle? _runStyle(
    PreviewTextRun run, {
    required TextStyle? baseStyle,
    required double baseSize,
    required bool allowFontSize,
  }) {
    final hasDeco = run.underline || run.strikethrough;
    final hasSize = allowFontSize && run.fontSizePt != null;
    if (!run.bold && !run.italic && !hasDeco && !hasSize) return null;

    TextDecoration? decoration;
    if (run.underline && run.strikethrough) {
      decoration = TextDecoration.combine([
        TextDecoration.underline,
        TextDecoration.lineThrough,
      ]);
    } else if (run.underline) {
      decoration = TextDecoration.underline;
    } else if (run.strikethrough) {
      decoration = TextDecoration.lineThrough;
    }

    double? fontSize;
    if (hasSize) {
      // Word default body is ~10.5-12pt; scale proportionally while clamping
      // to keep headings and footnotes legible in the app's type scale.
      final scaled = (run.fontSizePt! / 11.0) * baseSize;
      if ((scaled - baseSize).abs() >= 1.5) {
        fontSize = scaled.clamp(11.0, 28.0);
      }
    }

    return TextStyle(
      fontWeight: run.bold ? FontWeight.w700 : baseStyle?.fontWeight,
      fontStyle: run.italic ? FontStyle.italic : baseStyle?.fontStyle,
      decoration: decoration,
      fontSize: fontSize,
    );
  }

  Widget _buildBlock(BuildContext context, PreviewDocBlock block) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return switch (block.kind) {
      PreviewDocBlockKind.heading1 => Padding(
        padding: EdgeInsets.only(top: compact ? 8 : 12, bottom: compact ? 4 : 8),
        child: _buildStyledText(
          block,
          (compact
                  ? theme.textTheme.titleMedium
                  : theme.textTheme.headlineSmall)
              ?.copyWith(fontWeight: FontWeight.w700, color: scheme.onSurface),
          allowRunFontSize: false,
        ),
      ),
      PreviewDocBlockKind.heading2 => Padding(
        padding: EdgeInsets.only(top: compact ? 8 : 12, bottom: compact ? 4 : 6),
        child: _buildStyledText(
          block,
          (compact
                  ? theme.textTheme.titleSmall
                  : theme.textTheme.titleLarge)
              ?.copyWith(fontWeight: FontWeight.w700, color: scheme.onSurface),
          allowRunFontSize: false,
        ),
      ),
      PreviewDocBlockKind.heading3 => Padding(
        padding: EdgeInsets.only(top: compact ? 6 : 10, bottom: 4),
        child: _buildStyledText(
          block,
          (compact
                  ? theme.textTheme.bodyLarge
                  : theme.textTheme.titleMedium)
              ?.copyWith(fontWeight: FontWeight.w600, color: scheme.onSurface),
          allowRunFontSize: false,
        ),
      ),
      PreviewDocBlockKind.listItem => Padding(
        padding: const EdgeInsets.only(left: 12, bottom: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 8, right: 10),
              child: Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  color: scheme.primary,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Expanded(
              child: _buildStyledText(
                block,
                theme.textTheme.bodyMedium?.copyWith(
                  fontSize: compact ? 13 : null,
                  height: compact ? 1.5 : 1.6,
                  color: scheme.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
      PreviewDocBlockKind.paragraph => Padding(
        padding: EdgeInsets.only(bottom: compact ? 8 : 10),
        child: _buildStyledText(
          block,
          theme.textTheme.bodyMedium?.copyWith(
            fontSize: compact ? 13 : null,
            height: compact ? 1.55 : 1.65,
            color: scheme.onSurface,
          ),
        ),
      ),
      PreviewDocBlockKind.table => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: _InlineTable(rows: block.rows),
      ),
    };
  }
}

class _InlineTable extends StatelessWidget {
  final List<List<String>> rows;

  const _InlineTable({required this.rows});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final maxCols = rows.fold<int>(0, (m, r) => math.max(m, r.length));
    if (maxCols == 0) return const SizedBox.shrink();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(
            color: scheme.outlineVariant.withValues(alpha: 0.45),
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        clipBehavior: Clip.antiAlias,
        child: Table(
          defaultColumnWidth: const IntrinsicColumnWidth(),
          border: TableBorder.symmetric(
            inside: BorderSide(
              color: scheme.outlineVariant.withValues(alpha: 0.3),
            ),
          ),
          children: [
            for (var r = 0; r < rows.length; r++)
              TableRow(
                decoration: BoxDecoration(
                  color: r == 0
                      ? scheme.surfaceContainerHigh
                      : (r.isEven
                            ? scheme.surfaceContainer.withValues(alpha: 0.4)
                            : null),
                ),
                children: [
                  for (var c = 0; c < maxCols; c++)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 260),
                        child: Text(
                          c < rows[r].length ? rows[r][c] : '',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: r == 0
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// 3. Presentation deck preview (.pptx, .ppt, .odp)
// -----------------------------------------------------------------------------

class _PresentationPreviewView extends StatefulWidget {
  final PresentationPreviewDocument document;
  final int? fileSize;
  final bool compact;
  final bool showFrame;

  const _PresentationPreviewView({
    required this.document,
    this.fileSize,
    this.compact = false,
    this.showFrame = true,
  });

  @override
  State<_PresentationPreviewView> createState() =>
      _PresentationPreviewViewState();
}

class _PresentationPreviewViewState extends State<_PresentationPreviewView> {
  int _index = 0;
  bool _showNotes = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final slides = widget.document.slides;
    if (slides.isEmpty) {
      return Center(
        child: Text(
          'filePreviewNoSlides'.tr(),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      );
    }

    final currentIndex = _index.clamp(0, slides.length - 1);
    final slide = slides[currentIndex];

    if (widget.compact) {
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (slide.title != null && slide.title!.isNotEmpty) ...[
              Text(
                slide.title!,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
              ),
              const Gap(8),
            ],
            for (final p in slide.paragraphs.take(6))
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  '• $p',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurface,
                    height: 1.5,
                  ),
                ),
              ),
          ],
        ),
      );
    }

    return _PreviewFrame(
      maxWidth: 960,
      showFrame: widget.showFrame,
      toolbar: Row(
        children: [
          const _FormatBadge('SLIDES'),
          const Gap(10),
          Expanded(
            child: Text(
              [
                'filePreviewSlideProgress'.tr(
                  args: ['${currentIndex + 1}', '${slides.length}'],
                ),
                if (widget.fileSize != null && widget.fileSize! > 0)
                  formatFileSize(widget.fileSize!),
              ].join(' · '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          if (slide.notes != null && slide.notes!.isNotEmpty)
            TextButton.icon(
              onPressed: () => setState(() => _showNotes = !_showNotes),
              style: const ButtonStyle(visualDensity: VisualDensity.compact),
              icon: Icon(
                Symbols.speaker_notes,
                size: 16,
                color: _showNotes ? scheme.primary : scheme.onSurfaceVariant,
              ),
              label: Text('filePreviewNotes'.tr()),
            ),
          IconButton(
            tooltip: 'filePreviewPreviousSlide'.tr(),
            visualDensity: VisualDensity.compact,
            onPressed: currentIndex > 0
                ? () => setState(() => _index = currentIndex - 1)
                : null,
            icon: const Icon(Symbols.chevron_left, size: 20),
          ),
          IconButton(
            tooltip: 'filePreviewNextSlide'.tr(),
            visualDensity: VisualDensity.compact,
            onPressed: currentIndex < slides.length - 1
                ? () => setState(() => _index = currentIndex + 1)
                : null,
            icon: const Icon(Symbols.chevron_right, size: 20),
          ),
        ],
      ),
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.document.note != null)
                    _NoteBanner(widget.document.note!),
                  // Slide card
                  Container(
                    constraints: const BoxConstraints(minHeight: 320),
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: scheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: scheme.outlineVariant.withValues(alpha: 0.4),
                      ),
                    ),
                    child: SelectionArea(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (slide.title != null &&
                              slide.title!.isNotEmpty) ...[
                            Text(
                              slide.title!,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const Gap(16),
                          ],
                          if (slide.isEmpty)
                            Text(
                              'filePreviewNoSlideText'.tr(),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          for (final p in slide.paragraphs)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      top: 8,
                                      right: 10,
                                    ),
                                    child: Container(
                                      width: 5,
                                      height: 5,
                                      decoration: BoxDecoration(
                                        color: scheme.primary,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      p,
                                      style: theme.textTheme.bodyLarge
                                          ?.copyWith(height: 1.55),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          for (final table in slide.tables)
                            Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: _InlineTable(rows: table),
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (_showNotes &&
                      slide.notes != null &&
                      slide.notes!.isNotEmpty) ...[
                    const Gap(14),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'filePreviewSpeakerNotes'.tr(),
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Gap(6),
                          SelectableText(
                            slide.notes!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              height: 1.55,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          // Slide picker strip
          if (slides.length > 1)
            Container(
              height: 52,
              decoration: BoxDecoration(
                color: scheme.surfaceContainer,
                border: Border(
                  top: BorderSide(
                    color: scheme.outlineVariant.withValues(alpha: 0.3),
                  ),
                ),
              ),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                itemCount: slides.length,
                separatorBuilder: (_, _) => const Gap(6),
                itemBuilder: (context, i) {
                  final selected = i == currentIndex;
                  final label = slides[i].title?.isNotEmpty == true
                      ? '${i + 1}. ${slides[i].title}'
                      : 'filePreviewSlideNumber'.tr(args: ['${i + 1}']);
                  return ChoiceChip(
                    label: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 160),
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    selected: selected,
                    onSelected: (_) => setState(() => _index = i),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// 4. Spreadsheet preview (.xlsx, .xls, .ods, .csv, .tsv)
// -----------------------------------------------------------------------------

class _SpreadsheetPreviewView extends StatefulWidget {
  final SpreadsheetPreviewDocument document;
  final int? fileSize;
  final bool compact;
  final bool showFrame;

  const _SpreadsheetPreviewView({
    required this.document,
    this.fileSize,
    this.compact = false,
    this.showFrame = true,
  });

  @override
  State<_SpreadsheetPreviewView> createState() =>
      _SpreadsheetPreviewViewState();
}

class _SpreadsheetPreviewViewState extends State<_SpreadsheetPreviewView> {
  int _sheetIndex = 0;

  String _columnLabel(int index) {
    var n = index;
    var label = '';
    do {
      label = String.fromCharCode(65 + (n % 26)) + label;
      n = (n ~/ 26) - 1;
    } while (n >= 0);
    return label;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final sheets = widget.document.sheets;
    if (sheets.isEmpty) {
      return Center(
        child: Text(
          'filePreviewNoSheets'.tr(),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      );
    }

    final index = _sheetIndex.clamp(0, sheets.length - 1);
    final sheet = sheets[index];
    final colCount = sheet.columnCount;

    if (widget.compact) {
      final previewRows = sheet.rows.take(10).toList();
      if (previewRows.isEmpty || colCount == 0) {
        return Center(
          child: Text(
            'filePreviewEmptySheet'.tr(),
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        );
      }
      return SingleChildScrollView(
        padding: const EdgeInsets.all(10),
        child: _InlineTable(rows: previewRows),
      );
    }

    return _PreviewFrame(
      maxWidth: 1120,
      showFrame: widget.showFrame,
      toolbar: Row(
        children: [
          const _FormatBadge('SHEET'),
          const Gap(10),
          Text(
            'filePreviewSheetStats'.tr(
              args: [
                '${sheet.rows.length}${sheet.truncated ? '+' : ''}',
                '$colCount',
              ],
            ),
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          if (widget.fileSize != null && widget.fileSize! > 0)
            Text(
              ' · ${formatFileSize(widget.fileSize!)}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.document.note != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: _NoteBanner(widget.document.note!),
            ),
          if (sheets.length > 1)
            Container(
              height: 46,
              decoration: BoxDecoration(
                color: scheme.surfaceContainer.withValues(alpha: 0.6),
                border: Border(
                  bottom: BorderSide(
                    color: scheme.outlineVariant.withValues(alpha: 0.3),
                  ),
                ),
              ),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                itemCount: sheets.length,
                separatorBuilder: (_, _) => const Gap(6),
                itemBuilder: (context, i) => ChoiceChip(
                  label: Text(sheets[i].name),
                  selected: i == index,
                  onSelected: (_) => setState(() => _sheetIndex = i),
                ),
              ),
            ),
          Expanded(
            child: sheet.rows.isEmpty || colCount == 0
                ? Center(
                    child: Text(
                      'filePreviewEmptySheet'.tr(),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  )
                : SingleChildScrollView(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SelectionArea(
                        child: Table(
                          defaultColumnWidth: const IntrinsicColumnWidth(),
                          border: TableBorder.all(
                            color: scheme.outlineVariant.withValues(alpha: 0.3),
                            width: 0.75,
                          ),
                          children: [
                            // Column letter header row
                            TableRow(
                              decoration: BoxDecoration(
                                color: scheme.surfaceContainerHigh,
                              ),
                              children: [
                                const SizedBox(width: 44, height: 32),
                                for (var c = 0; c < colCount; c++)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 7,
                                    ),
                                    child: Text(
                                      _columnLabel(c),
                                      textAlign: TextAlign.center,
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                            color: scheme.onSurfaceVariant,
                                          ),
                                    ),
                                  ),
                              ],
                            ),
                            for (var r = 0; r < sheet.rows.length; r++)
                              TableRow(
                                decoration: BoxDecoration(
                                  color: r == 0
                                      ? scheme.surfaceContainer.withValues(
                                          alpha: 0.7,
                                        )
                                      : (r.isOdd
                                            ? scheme.surface
                                            : scheme.surfaceContainerLow),
                                ),
                                children: [
                                  Container(
                                    color: scheme.surfaceContainerHigh
                                        .withValues(alpha: 0.6),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 8,
                                    ),
                                    alignment: Alignment.centerRight,
                                    child: Text(
                                      '${r + 1}',
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            color: scheme.onSurfaceVariant,
                                            fontFeatures: const [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                    ),
                                  ),
                                  for (var c = 0; c < colCount; c++)
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      child: ConstrainedBox(
                                        constraints: const BoxConstraints(
                                          minWidth: 64,
                                          maxWidth: 280,
                                        ),
                                        child: Text(
                                          c < sheet.rows[r].length
                                              ? sheet.rows[r][c]
                                              : '',
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                                fontWeight: r == 0
                                                    ? FontWeight.w600
                                                    : FontWeight.w400,
                                                fontFeatures: const [
                                                  FontFeature.tabularFigures(),
                                                ],
                                              ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// 5. Archive preview (.zip, .tar, .gz, .tgz)
// -----------------------------------------------------------------------------

class _ArchivePreviewView extends StatelessWidget {
  final ArchivePreviewDocument document;
  final bool compact;
  final bool showFrame;
  final TextStyle? codeTextStyle;

  const _ArchivePreviewView({
    required this.document,
    this.compact = false,
    this.showFrame = true,
    this.codeTextStyle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final fileCount = document.entries.where((e) => !e.isDirectory).length;
    final entryStyle = _resolveCodeStyle(
      theme,
      override: codeTextStyle,
      fontSize: 12.5,
      height: 1.4,
      color: scheme.onSurface,
    );

    final listBody = document.entries.isEmpty
        ? Center(
            child: Text(
              'filePreviewArchiveEmpty'.tr(),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          )
        : ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 6),
            itemCount: compact
                ? math.min(document.entries.length, 20)
                : document.entries.length,
            separatorBuilder: (_, _) => Divider(
              height: 1,
              indent: 52,
              color: scheme.outlineVariant.withValues(alpha: 0.25),
            ),
            itemBuilder: (context, i) {
              final entry = document.entries[i];
              return ListTile(
                dense: true,
                leading: Icon(
                  entry.isDirectory
                      ? Symbols.folder
                      : Symbols.insert_drive_file,
                  size: 20,
                  fill: 1,
                  color: entry.isDirectory
                      ? scheme.primary
                      : scheme.onSurfaceVariant,
                ),
                title: Text(
                  entry.path,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: entryStyle,
                ),
                trailing: entry.isDirectory
                    ? null
                    : Text(
                        formatFileSize(entry.size),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
              );
            },
          );

    if (compact) return listBody;

    return _PreviewFrame(
      maxWidth: 820,
      showFrame: showFrame,
      toolbar: Row(
        children: [
          const _FormatBadge('ARCHIVE'),
          const Gap(10),
          Text(
            (fileCount == 1
                    ? 'filePreviewArchiveStatsSingle'
                    : 'filePreviewArchiveStats')
                .tr(
                  args: [
                    '$fileCount',
                    formatFileSize(document.totalUncompressedBytes),
                  ],
                ),
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
      child: listBody,
    );
  }
}

// -----------------------------------------------------------------------------
// 6. Code / Structured Data / Text preview
// -----------------------------------------------------------------------------

class _CodePreviewView extends StatefulWidget {
  final CodePreviewDocument document;
  final int? fileSize;
  final VoidCallback? onCopied;
  final bool compact;
  final bool showFrame;
  final TextStyle? codeTextStyle;

  const _CodePreviewView({
    required this.document,
    this.fileSize,
    this.onCopied,
    this.compact = false,
    this.showFrame = true,
    this.codeTextStyle,
  });

  @override
  State<_CodePreviewView> createState() => _CodePreviewViewState();
}

class _CodePreviewViewState extends State<_CodePreviewView> {
  bool _wrapLines = true;
  bool _showLineNumbers = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final lines = widget.document.content.split('\n');
    final codeStyle = _resolveCodeStyle(
      theme,
      override: widget.codeTextStyle,
      fontSize: widget.compact ? 12.5 : 13,
      height: 1.55,
      color: scheme.onSurface,
    );

    if (widget.compact) {
      final previewText = lines.length > 24
          ? '${lines.take(24).join('\n')}\n…'
          : widget.document.content;
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
        child: SelectableText(previewText, style: codeStyle),
      );
    }

    final digits = lines.length.toString().length;
    final gutterWidth = math.max(28.0, digits * 9.0 + 12.0);
    final lineNumberStyle = codeStyle.copyWith(
      color: scheme.onSurfaceVariant.withValues(alpha: 0.55),
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    Widget buildLines({required bool wrap}) {
      if (!_showLineNumbers) {
        return SelectableText(widget.document.content, style: codeStyle);
      }
      return SelectionArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < lines.length; i++)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: wrap ? MainAxisSize.max : MainAxisSize.min,
                children: [
                  SelectionContainer.disabled(
                    child: SizedBox(
                      width: gutterWidth,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: Text(
                          '${i + 1}',
                          textAlign: TextAlign.right,
                          style: lineNumberStyle,
                        ),
                      ),
                    ),
                  ),
                  if (wrap)
                    Expanded(
                      child: Text(
                        lines[i].isEmpty ? ' ' : lines[i],
                        style: codeStyle,
                      ),
                    )
                  else
                    Text(
                      lines[i].isEmpty ? ' ' : lines[i],
                      style: codeStyle,
                    ),
                ],
              ),
          ],
        ),
      );
    }

    return _PreviewFrame(
      showFrame: widget.showFrame,
      toolbar: Row(
        children: [
          _FormatBadge(widget.document.language),
          const Gap(10),
          Expanded(
            child: Text(
              [
                (lines.length == 1 ? 'filePreviewLine' : 'filePreviewLines').tr(
                  args: ['${lines.length}'],
                ),
                if (widget.fileSize != null && widget.fileSize! > 0)
                  formatFileSize(widget.fileSize!),
              ].join(' · '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          IconButton(
            tooltip: _showLineNumbers
                ? 'filePreviewHideLineNumbers'.tr()
                : 'filePreviewShowLineNumbers'.tr(),
            visualDensity: VisualDensity.compact,
            onPressed: () =>
                setState(() => _showLineNumbers = !_showLineNumbers),
            icon: Icon(
              Symbols.format_list_numbered,
              size: 18,
              color: _showLineNumbers
                  ? scheme.primary
                  : scheme.onSurfaceVariant,
            ),
          ),
          IconButton(
            tooltip: _wrapLines
                ? 'filePreviewDisableWordWrap'.tr()
                : 'filePreviewEnableWordWrap'.tr(),
            visualDensity: VisualDensity.compact,
            onPressed: () => setState(() => _wrapLines = !_wrapLines),
            icon: Icon(
              Symbols.wrap_text,
              size: 18,
              color: _wrapLines ? scheme.primary : scheme.onSurfaceVariant,
            ),
          ),
          IconButton(
            tooltip: 'filePreviewCopyAll'.tr(),
            visualDensity: VisualDensity.compact,
            onPressed: () {
              Clipboard.setData(ClipboardData(text: widget.document.content));
              widget.onCopied?.call();
            },
            icon: Icon(
              Symbols.content_copy,
              size: 18,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: _wrapLines
            ? buildLines(wrap: true)
            : SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: buildLines(wrap: false),
              ),
      ),
    );
  }
}
