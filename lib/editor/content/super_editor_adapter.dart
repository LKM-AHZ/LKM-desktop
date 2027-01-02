import 'dart:async';
import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:network_foundation/network_foundation.dart' show ContentStyle;
import 'package:super_editor/super_editor.dart' as se;

import 'content_editor.dart';
import 'super_inline_styles.dart';

ContentEditorController createSuperEditor({
  required String initialMarkdown,
  required ValueChanged<String> onChange,
  required String placeholder,
  required Future<String?> Function()? onPickImage,
  required Future<bool> Function() onPaste,
  required Widget? Function(BuildContext, String) imageUrlResolver,
}) => _SuperAdapter(
  initialMarkdown,
  onChange,
  placeholder,
  onPickImage,
  onPaste,
  imageUrlResolver,
);

class _SuperAdapter implements ContentEditorController {
  _SuperAdapter(
    String initial,
    this.onChange,
    this.placeholder,
    this.pickImage,
    this.paste,
    this.resolveImage,
  ) {
    _load(initial);
    _changes.stream.listen((_) {
      if (!_disposed) _slash.onTransaction();
    });
  }

  final ValueChanged<String> onChange;
  final String placeholder;
  final Future<String?> Function()? pickImage;
  final Future<bool> Function() paste;
  final Widget? Function(BuildContext, String) resolveImage;
  final _changes = StreamController<void>.broadcast();
  final _focus = FocusNode();
  final _group = se.Editor.createNodeId();
  final _session = ValueNotifier<int>(0);
  late se.MutableDocument _doc;
  late se.MutableDocumentComposer _composer;
  late se.Editor _editor;
  late se.CommonEditorOperations _ops;
  late GlobalKey _layout;
  bool _disposed = false;

  /// The widget context [buildEditor] last ran with; the slash menu anchors
  /// its overlay from it.
  BuildContext? _overlayContext;
  late final _SlashMenu _slash = _SlashMenu(this);

  @override
  final ValueNotifier<int> contentChanged = ValueNotifier<int>(0);
  @override
  final ValueNotifier<int> selectionChanged = ValueNotifier<int>(0);
  @override
  Stream<void> get edits => _changes.stream;
  @override
  int get characterCount => _doc.whereType<se.TextNode>().fold(
    0,
    (sum, node) => sum + node.text.toPlainText().characters.length,
  );

  void _load(String markdown) {
    final parsed = se.deserializeMarkdownToDocument(
      markdown,
      syntax: se.MarkdownSyntax.normal,
    );
    _doc = parsed.isEmpty ? se.MutableDocument.empty() : parsed;
    _composer = se.MutableDocumentComposer();
    _layout = GlobalKey();
    _editor = se.createDefaultDocumentEditor(
      document: _doc,
      composer: _composer,
      isHistoryEnabled: true,
    );
    _ops = se.CommonEditorOperations(
      document: _doc,
      composer: _composer,
      editor: _editor,
      documentLayoutResolver: () => _layout.currentState as se.DocumentLayout,
    );
    // Markdown paste, matching the article editor's clipboard behaviour.
    _editor.requestHandlers.add(
      (editor, request) => request is _MarkdownPasteRequest
          ? _MarkdownPasteCommand(
              markdown: request.markdown,
              pastePosition: request.pastePosition,
            )
          : null,
    );
    _doc.addListener(_changed);
    _composer.selectionNotifier.addListener(_selection);
  }

  void _selection() {
    _slash.onSelectionChanged();
    selectionChanged.value++;
  }
  void _changed(se.DocumentChangeLog log) {
    contentChanged.value++;
    _changes.add(null);
    onChange(
      se.serializeDocumentToMarkdown(_doc, syntax: se.MarkdownSyntax.normal),
    );
  }

  void _release() {
    _doc.removeListener(_changed);
    _composer.selectionNotifier.removeListener(_selection);
    final old = (_editor, _composer, _doc);
    // Let the previous widget detach its listeners before disposing the model.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      old.$1.dispose();
      old.$2.dispose();
      old.$3.dispose();
    });
  }

  @override
  void flushPendingChanges() {
    // Document changes are emitted synchronously by _changed.
  }

  @override
  void setMarkdown(String markdown) {
    _slash.close();
    _release();
    _load(markdown);
    _session.value++;
    contentChanged.value++;
    _selection();
  }

  @override
  void dispose() {
    _disposed = true;
    _slash.dispose();
    _release();
    _changes.close();
    _focus.dispose();
    _session.dispose();
    contentChanged.dispose();
    selectionChanged.dispose();
  }

  @override
  ({String text, int offset})? get caret {
    final selection = _composer.selection;
    if (selection == null || !selection.isCollapsed) return null;
    final node = _doc.getNodeById(selection.extent.nodeId);
    final position = selection.extent.nodePosition;
    if (node is! se.TextNode || position is! se.TextNodePosition) return null;
    return (text: node.text.toPlainText(), offset: position.offset);
  }

  @override
  Rect? get globalCaretRect {
    final position = _composer.selection?.extent;
    final layout = _layout.currentState as se.DocumentLayout?;
    if (position == null || layout == null) return null;
    final rect = layout.getRectForPosition(position);
    if (rect == null) return null;
    return layout.getGlobalOffsetFromDocumentOffset(rect.topLeft) & rect.size;
  }

  @override
  void replaceInCurrentBlock(int start, int end, String text) {
    if (caret == null) return;
    final id = _composer.selection!.extent.nodeId;
    se.DocumentPosition at(int offset) => se.DocumentPosition(
      nodeId: id,
      nodePosition: se.TextNodePosition(offset: offset),
    );
    _ops.selectRegion(
      baseDocumentPosition: at(start),
      extentDocumentPosition: at(end),
    );
    _ops.insertCharacter(text);
  }

  void _ensureCaret() {
    if (_composer.selection != null) return;
    final last = _doc.last;
    final end = se.DocumentPosition(
      nodeId: last.id,
      nodePosition: last.endPosition,
    );
    _ops.selectRegion(baseDocumentPosition: end, extentDocumentPosition: end);
  }

  @override
  void insertText(String text) {
    _ensureCaret();
    _ops.insertCharacter(text);
  }

  @override
  bool get canUndo => _editor.history.isNotEmpty;
  @override
  bool get canRedo => _editor.future.isNotEmpty;
  @override
  void undo() {
    _focus.requestFocus();
    _editor.undo();
  }

  @override
  void redo() {
    _focus.requestFocus();
    _editor.redo();
  }

  void _insertDivider() {
    _focus.requestFocus();
    _ensureCaret();
    _ops.insertHorizontalRule();
  }

  void _convertToBlockquote() {
    _focus.requestFocus();
    final current = caret;
    if (current != null) {
      _ops.convertToBlockquote(se.AttributedText(current.text));
    }
  }

  void _convertToListItem(se.ListItemType type) {
    _focus.requestFocus();
    final current = caret;
    if (current != null) {
      _ops.convertToListItem(type, se.AttributedText(current.text));
    }
  }

  Future<void> _paste() async {
    final current = _editor;
    if (!await paste() && !_disposed && current == _editor) {
      await _pasteMarkdown();
    }
  }

  /// Markdown-aware paste, matching the article editor's clipboard path: the
  /// clipboard text is parsed into document nodes instead of pasted
  /// literally, so `# Heading`, `**bold**` and fenced code keep their meaning.
  ///
  /// Non-text targets (caret on an image or a divider) and code blocks keep
  /// the stock paste, which splits lines into same-styled paragraphs — the
  /// closest available behaviour there.
  Future<void> _pasteMarkdown() async {
    final current = _editor;
    final text = (await Clipboard.getData('text/plain'))?.text ?? '';
    if (text.isEmpty || _disposed || current != _editor) return;
    final range = _composer.selection?.normalize(_doc);
    if (range == null) return;
    final target = _doc.getNodeById(range.end.nodeId);
    final blockType = target?.metadata[se.NodeMetadata.blockType];
    if (target is! se.TextNode || blockType == se.codeAttribution) {
      _ops.paste();
      return;
    }

    // Mirror the stock paste: drop the selected content first, then let the
    // command insert at the deletion point.
    se.DocumentPosition? pastePosition = range.end;
    _editor.startTransaction();
    if (!range.isCollapsed) {
      pastePosition = se
          .CommonEditorOperations.getDocumentPositionAfterExpandedDeletion(
        document: _doc,
        selection: _composer.selection!,
      );
      if (pastePosition != null) {
        _editor.execute([
          se.DeleteContentRequest(documentRange: range),
          se.ChangeSelectionRequest(
            se.DocumentSelection.collapsed(position: pastePosition),
            se.SelectionChangeType.deleteContent,
            se.SelectionReason.userInteraction,
          ),
        ]);
      }
    }
    if (pastePosition != null) {
      _editor.execute([
        _MarkdownPasteRequest(markdown: text, pastePosition: pastePosition),
      ]);
    }
    _editor.endTransaction();
  }

  Future<void> _image() async {
    final current = _editor;
    final url = await pickImage?.call();
    if (url == null || _disposed || current != _editor) return;
    _ensureCaret();
    if (!_ops.insertImage(url)) insertText('![]($url)');
  }

  void _format(se.Attribution attribute) {
    _focus.requestFocus();
    _ensureCaret();
    if (_composer.selection!.isCollapsed) {
      _ops.toggleComposerAttributions({attribute});
    } else {
      _ops.toggleAttributionsOnSelection({attribute});
    }
  }

  // Insert both delimiters in one undo step without rewriting the selected
  // text. Keep its selection so the same button can remove the delimiters.
  void _mark(String left, String right) {
    _focus.requestFocus();
    _ensureCaret();
    final range = _composer.selection!.normalize(_doc);
    final node = _doc.getNodeById(range.start.nodeId);
    if (node is! se.TextNode || range.start.nodeId != range.end.nodeId) return;
    final start = (range.start.nodePosition as se.TextNodePosition).offset;
    final end = (range.end.nodePosition as se.TextNodePosition).offset;
    final text = node.text.toPlainText();
    final remove =
        text.substring(0, start).endsWith(left) && text.startsWith(right, end);
    se.DocumentPosition at(int i) => se.DocumentPosition(
      nodeId: node.id,
      nodePosition: se.TextNodePosition(offset: i),
    );
    se.EditRequest marker(int i, String value) => remove
        ? se.DeleteContentRequest(
            documentRange: se.DocumentRange(
              start: at(i),
              end: at(i + value.length),
            ),
          )
        : se.InsertTextRequest(
            documentPosition: at(i),
            textToInsert: value,
            attributions: {},
          );
    final shift = remove ? -left.length : left.length;
    _editor.execute([
      marker(end, right),
      marker(remove ? start - left.length : start, left),
      se.ChangeSelectionRequest(
        se.DocumentSelection(base: at(start + shift), extent: at(end + shift)),
        se.SelectionChangeType.expandSelection,
        se.SelectionReason.userInteraction,
      ),
    ]);
  }

  Widget _toolbar() => ListenableBuilder(
    listenable: Listenable.merge([
      selectionChanged,
      contentChanged,
      _composer.preferences,
    ]),
    builder: (context, _) {
      final selection = _composer.selection;
      final inline =
          selection == null ||
          (selection.base.nodeId == selection.extent.nodeId &&
              selection.base.nodePosition is se.TextNodePosition);
      final active = _composer.preferences.currentAttributions;
      Widget tool(
        String label,
        IconData icon,
        VoidCallback? action, {
        bool selected = false,
      }) => IconButton(
        tooltip: label.tr(),
        icon: Icon(icon),
        iconSize: 19,
        visualDensity: VisualDensity.compact,
        isSelected: selected,
        style: selected
            ? IconButton.styleFrom(
                backgroundColor: Theme.of(
                  context,
                ).colorScheme.secondaryContainer,
                foregroundColor: Theme.of(
                  context,
                ).colorScheme.onSecondaryContainer,
              )
            : null,
        onPressed: action,
      );
      return TapRegion(
        groupId: _group,
        child: Focus(
          canRequestFocus: false,
          descendantsAreFocusable: false,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                tool(
                  'editorBold',
                  Icons.format_bold,
                  () => _format(se.boldAttribution),
                  selected: active.contains(se.boldAttribution),
                ),
                tool(
                  'editorItalic',
                  Icons.format_italic,
                  () => _format(se.italicsAttribution),
                  selected: active.contains(se.italicsAttribution),
                ),
                tool(
                  'highlightText',
                  Icons.border_color_outlined,
                  inline ? () => _mark('==', '==') : null,
                ),
                tool(
                  'spoilerText',
                  Icons.visibility_off_outlined,
                  inline ? () => _mark('=!', '!=') : null,
                ),
                if (pickImage != null)
                  tool(
                    'editorImage',
                    Icons.add_photo_alternate_outlined,
                    _image,
                  ),
                const SizedBox(height: 18, child: VerticalDivider(width: 16)),
                tool(
                  'editorUndo',
                  Icons.undo,
                  _editor.history.isEmpty ? null : _editor.undo,
                ),
                tool(
                  'editorRedo',
                  Icons.redo,
                  _editor.future.isEmpty ? null : _editor.redo,
                ),
              ],
            ),
          ),
        ),
      );
    },
  );

  @override
  Widget buildEditor({
    required bool editable,
    required bool shrinkWrap,
    required TextStyle? textStyle,
    required KeyEventResult? Function(KeyEvent) onKeyEvent,
  }) => ValueListenableBuilder<int>(
    valueListenable: _session,
    builder: (context, _, _) {
      _overlayContext = context;
      final theme = Theme.of(context);
      final style = se.defaultStylesheet.copyWith(
        documentPadding: EdgeInsets.zero,
        addRulesAfter: [
          se.StyleRule(
            se.BlockSelector.all,
            (_, _) => {
              se.Styles.textStyle: TextStyle(
                color: theme.colorScheme.onSurface,
              ).merge(textStyle),
              se.Styles.padding: const se.CascadingPadding.only(
                left: 0,
                right: 0,
                bottom: 0,
              ),
            },
          ),
          se.StyleRule(
            const se.BlockSelector('paragraph'),
            (doc, node) => {
              se.Styles.textStyle: ContentStyle.body(theme, textStyle),
              se.Styles.padding: se.CascadingPadding.only(
                top: doc.first.id == node.id ? 0 : ContentStyle.paragraphGap,
              ),
            },
          ),
        ],
      );
      final builders = [
        _Images(resolveImage),
        if (editable)
          se.HintComponentBuilder(
            placeholder,
            (context) => TextStyle(color: Theme.of(context).hintColor),
          ),
        ...se.defaultComponentBuilders,
        se.TaskComponentBuilder(_editor),
      ];
      // Super Editor returns a sliver inside a vertical scrollable. The
      // bounded field and its toolbar need their own viewport in a ListView.
      Widget viewport(Widget child) {
        final direction = Scrollable.maybeOf(context)?.axisDirection;
        if (direction != AxisDirection.up && direction != AxisDirection.down) {
          return child;
        }
        return CustomScrollView(
          primary: false,
          shrinkWrap: shrinkWrap,
          slivers: [child],
        );
      }

      if (!editable) {
        return viewport(
          se.SuperReader(
            customStylePhases: [
              InlineStyles(theme.colorScheme, editable: false),
            ],
            key: ObjectKey(_editor),
            editor: _editor,
            stylesheet: style,
            componentBuilders: builders,
            shrinkWrap: shrinkWrap,
          ),
        );
      }
      final field = se.SuperEditor(
        focusNode: _focus,
        tapRegionGroupId: _group,
        customStylePhases: [InlineStyles(theme.colorScheme, editable: true)],
        key: ObjectKey(_editor),
        editor: _editor,
        documentLayoutKey: _layout,
        stylesheet: style,
        componentBuilders: builders,
        shrinkWrap: shrinkWrap,
        keyboardActions: [
          ({required editContext, required keyEvent}) {
            if (onKeyEvent(keyEvent) == KeyEventResult.handled) {
              return se.ExecutionInstruction.haltExecution;
            }
            // The "/" insert menu, mirroring the article editor's slash menu.
            if (keyEvent is KeyDownEvent && _slash.handleKey(keyEvent)) {
              return se.ExecutionInstruction.haltExecution;
            }
            final keys = HardwareKeyboard.instance;
            if (keyEvent is KeyDownEvent &&
                (keys.isControlPressed || keys.isMetaPressed)) {
              if (keyEvent.logicalKey == LogicalKeyboardKey.keyV &&
                  !keys.isShiftPressed) {
                unawaited(_paste());
                return se.ExecutionInstruction.haltExecution;
              }
              if (pickImage != null &&
                  keyEvent.logicalKey == LogicalKeyboardKey.keyI &&
                  keys.isShiftPressed) {
                unawaited(_image());
                return se.ExecutionInstruction.haltExecution;
              }
            }
            return se.ExecutionInstruction.continueExecution;
          },
          ...se.defaultImeKeyboardActions,
        ],
      );
      Widget surface(bool showTools) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(child: viewport(field)),
          if (showTools) _toolbar(),
        ],
      );
      // In a short dock, keep a usable line of text when the keyboard opens.
      if (shrinkWrap) return surface(true);
      return LayoutBuilder(
        builder: (_, bounds) => surface(bounds.maxHeight >= 72),
      );
    },
  );
}

class _MarkdownPasteRequest implements se.EditRequest {
  _MarkdownPasteRequest({required this.markdown, required this.pastePosition});

  final String markdown;
  final se.DocumentPosition pastePosition;
}

/// Parses clipboard markdown into nodes and inserts them at [pastePosition],
/// mirroring the stock [se.PasteEditorCommand] so undo and caret behaviour
/// match a normal paste, with the article editor's block rules on top:
/// a lone special block (image, divider, heading, list) becomes its own
/// block instead of being flattened into the paragraph.
class _MarkdownPasteCommand extends se.EditCommand {
  _MarkdownPasteCommand({required this.markdown, required this.pastePosition});

  final String markdown;
  final se.DocumentPosition pastePosition;

  // Parsed once and cached so an undo re-runs the exact same insertion.
  List<se.DocumentNode>? _parsed;

  @override
  se.HistoryBehavior get historyBehavior => se.HistoryBehavior.undoable;

  @override
  void execute(se.EditContext context, se.CommandExecutor executor) {
    _parsed ??= _parse();
    final parsed = _parsed!.toList();
    if (parsed.isEmpty) return;

    final document = context.document;
    final target = document.getNodeById(pastePosition.nodeId);
    if (target == null) return;
    final targetIsText = target is se.TextNode;
    final targetIsEmptyParagraph =
        targetIsText && _isPlainParagraph(target) && target.text.isEmpty;

    se.DocumentNode previous;
    if (parsed.length == 1 &&
        !_isPlainParagraph(parsed.first) &&
        !targetIsEmptyParagraph) {
      document.insertNodeAfter(existingNodeId: target.id, newNode: parsed.first);
      executor.logChanges([
        se.DocumentEdit(
          se.NodeInsertedEvent(
            parsed.first.id,
            document.getNodeIndexById(parsed.first.id),
          ),
        ),
      ]);
      previous = parsed.first;
    } else {
      if (parsed.length > 1 && targetIsText) {
        final offset =
            (pastePosition.nodePosition as TextPosition).offset;
        if (offset < target.endPosition.offset) {
          executor.executeCommand(
            se.SplitParagraphCommand(
              nodeId: target.id,
              splitPosition: TextPosition(offset: offset),
              newNodeId: se.Editor.createNodeId(),
              replicateExistingMetadata: true,
            ),
          );
        }
      }
      if (parsed.first is se.TextNode && targetIsText) {
        executor.executeCommand(
          se.InsertAttributedTextCommand(
            documentPosition: pastePosition,
            textToInsert: (parsed.first as se.TextNode).text,
          ),
        );
        previous = target;
      } else {
        document.insertNodeAfter(
          existingNodeId: target.id,
          newNode: parsed.first,
        );
        executor.logChanges([
          se.DocumentEdit(
            se.NodeInsertedEvent(
              parsed.first.id,
              document.getNodeIndexById(parsed.first.id),
            ),
          ),
        ]);
        previous = parsed.first;
      }
      for (final pasted in parsed.sublist(1)) {
        document.insertNodeAfter(existingNodeId: previous.id, newNode: pasted);
        executor.logChanges([
          se.DocumentEdit(
            se.NodeInsertedEvent(
              pasted.id,
              document.getNodeIndexById(pasted.id),
            ),
          ),
        ]);
        previous = pasted;
      }
    }

    executor.executeCommand(
      se.ChangeSelectionCommand(
        se.DocumentSelection.collapsed(
          position: se.DocumentPosition(
            nodeId: previous.id,
            nodePosition: previous.endPosition,
          ),
        ),
        se.SelectionChangeType.insertContent,
        se.SelectionReason.userInteraction,
      ),
    );
  }

  List<se.DocumentNode> _parse() {
    final parsed = se.deserializeMarkdownToDocument(
      markdown,
      syntax: se.MarkdownSyntax.normal,
    );
    final nodes = parsed.toList();
    while (nodes.isNotEmpty &&
        nodes.first is se.TextNode &&
        (nodes.first as se.TextNode).text.isEmpty) {
      nodes.removeAt(0);
    }
    while (nodes.isNotEmpty &&
        nodes.last is se.TextNode &&
        (nodes.last as se.TextNode).text.isEmpty) {
      nodes.removeLast();
    }
    return nodes;
  }

  static bool _isPlainParagraph(se.DocumentNode node) {
    final blockType = node.metadata[se.NodeMetadata.blockType];
    return node is se.TextNode &&
        (blockType == null || blockType == se.paragraphAttribution);
  }
}

class _Images extends se.ImageComponentBuilder {
  const _Images(this.resolve);
  final Widget? Function(BuildContext, String) resolve;
  @override
  Widget? createComponent(
    se.SingleColumnDocumentComponentContext context,
    se.SingleColumnLayoutComponentViewModel model,
  ) {
    if (model is! se.ImageComponentViewModel ||
        !model.imageUrl.startsWith('lkm://files/')) {
      return null;
    }
    return se.ImageComponent(
      componentKey: context.componentKey,
      imageUrl: model.imageUrl,
      selection:
          model.selection?.nodeSelection as se.UpstreamDownstreamNodeSelection?,
      selectionColor: model.selectionColor,
      imageBuilder: (context, url) =>
          resolve(context, url) ?? const Icon(Icons.broken_image),
    );
  }
}

/// The `/` insert menu for the post editor, mirroring the article editor's
/// slash menu: type `/` at the start of a word to open it, keep typing to
/// filter, pick an entry with click or Enter. Items are the insertions the
/// paragraph-based editor can fulfil; the placeholder text advertises it.
class _SlashMenu {
  _SlashMenu(this._adapter);

  final _SuperAdapter _adapter;
  OverlayEntry? _entry;
  Rect _caretRect = Rect.zero;
  String _query = '';
  List<_SlashItem> _visible = const [];
  int _highlighted = 0;

  bool get _isOpen => _entry != null;

  List<_SlashItem> _allItems() => [
    if (_adapter.pickImage != null)
      _SlashItem(
        Icons.add_photo_alternate_outlined,
        'editorImage',
        ['image', 'photo', 'picture', 'upload'],
        () => unawaited(_adapter._image()),
      ),
    _SlashItem(
      Icons.remove,
      'editorDivider',
      ['divider', 'rule', 'hr', 'line'],
      _adapter._insertDivider,
    ),
    _SlashItem(
      Icons.format_quote_outlined,
      'editorQuote',
      ['quote', 'blockquote'],
      _adapter._convertToBlockquote,
    ),
    _SlashItem(
      Icons.format_list_bulleted,
      'editorBulletedList',
      ['bullet', 'unordered', 'list'],
      () => _adapter._convertToListItem(se.ListItemType.unordered),
    ),
    _SlashItem(
      Icons.format_list_numbered,
      'editorNumberedList',
      ['number', 'ordered', 'list'],
      () => _adapter._convertToListItem(se.ListItemType.ordered),
    ),
  ];

  /// The `/query` token under the caret, or null when no trigger is active:
  /// the nearest `/` before the caret with no whitespace in between,
  /// preceded by start-of-line or whitespace.
  ({int index, String token})? _triggerAtCaret() {
    final cursor = _adapter.caret;
    if (cursor == null) return null;
    final before = cursor.text.substring(0, cursor.offset);
    final slash = before.lastIndexOf('/');
    if (slash == -1) return null;
    if (slash > 0 && !RegExp(r'\s').hasMatch(before[slash - 1])) return null;
    final token = before.substring(slash);
    if (RegExp(r'\s').hasMatch(token) || token.length > 24) return null;
    return (index: slash, token: token);
  }

  /// Call on every document transaction.
  void onTransaction() {
    final context = _adapter._overlayContext;
    if (!_adapter._focus.hasFocus || context == null || !context.mounted) {
      close();
      return;
    }
    final trigger = _triggerAtCaret();
    if (trigger == null) {
      close();
      return;
    }
    final query = trigger.token.substring(1).toLowerCase();
    if (query != _query) {
      _query = query;
      _highlighted = 0;
    }
    final visible = [
      for (final item in _allItems())
        if (query.isEmpty || item.keywords.any((k) => k.contains(query)))
          item,
    ];
    if (visible.isEmpty) {
      close();
      return;
    }
    _show(visible);
  }

  /// Call when the editor selection changes so the popup closes cleanly
  /// when the caret leaves the active token.
  void onSelectionChanged() {
    if (!_isOpen) return;
    if (_triggerAtCaret() == null) close();
  }

  void _show(List<_SlashItem> items) {
    final globalRect = _adapter.globalCaretRect;
    final context = _adapter._overlayContext;
    if (globalRect == null || context == null || !context.mounted) return;
    _caretRect = globalRect;
    if (_highlighted >= items.length) _highlighted = 0;
    _visible = items;
    if (_entry == null) {
      _entry = OverlayEntry(builder: _buildPopup);
      Overlay.of(context, rootOverlay: true).insert(_entry!);
    } else {
      _entry!.markNeedsBuild();
    }
  }

  Widget _buildPopup(BuildContext overlayContext) {
    final media = MediaQuery.of(overlayContext);
    final theme = Theme.of(overlayContext);
    const maxWidth = 280.0;
    const maxHeight = 260.0;
    const gap = 8.0;

    final width = math.min(maxWidth, media.size.width);
    final left = (_caretRect.left - 12)
        .clamp(0.0, math.max(0.0, media.size.width - width))
        .toDouble();
    final maxBottom = media.size.height - media.viewInsets.bottom;
    final belowSpace = maxBottom - _caretRect.bottom - gap;
    final top = belowSpace >= maxHeight
        ? _caretRect.bottom + gap
        : math.max(0.0, _caretRect.top - gap - maxHeight);

    return Positioned(
      left: left,
      top: top,
      width: width,
      child: Material(
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        clipBehavior: Clip.antiAlias,
        color: theme.colorScheme.surfaceContainerHigh,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: maxHeight),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.symmetric(vertical: 4),
            children: [
              for (var i = 0; i < _visible.length; i++)
                _SlashTile(
                  item: _visible[i],
                  selected: i == _highlighted,
                  onTap: () => _execute(_visible[i]),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Arrow / enter / escape navigation while the menu is open. Returns
  /// whether the key was consumed.
  bool handleKey(KeyEvent event) {
    if (!_isOpen || _visible.isEmpty) return false;
    if (event is! KeyDownEvent) return false;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowDown) {
      _highlighted = (_highlighted + 1) % _visible.length;
      _entry!.markNeedsBuild();
      return true;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      _highlighted = (_highlighted - 1 + _visible.length) % _visible.length;
      _entry!.markNeedsBuild();
      return true;
    }
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter) {
      _execute(_visible[_highlighted.clamp(0, _visible.length - 1)]);
      return true;
    }
    if (key == LogicalKeyboardKey.escape) {
      close();
      return true;
    }
    return false;
  }

  /// Drops the active token, then runs the item's insertion so the result
  /// lands exactly at the caret.
  void _execute(_SlashItem item) {
    final trigger = _triggerAtCaret();
    close();
    if (trigger != null) {
      _adapter.replaceInCurrentBlock(
        trigger.index,
        trigger.index + trigger.token.length,
        '',
      );
    }
    item.run();
  }

  void close() {
    _entry?.remove();
    _entry = null;
    _visible = const [];
  }

  void dispose() {
    close();
  }
}

class _SlashItem {
  const _SlashItem(this.icon, this.labelKey, this.keywords, this.run);

  final IconData icon;
  final String labelKey;
  final List<String> keywords;
  final VoidCallback run;
}

class _SlashTile extends StatelessWidget {
  const _SlashTile({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _SlashItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(item.icon, size: 20),
      title: Text(item.labelKey.tr()),
      dense: true,
      selected: selected,
      onTap: onTap,
    );
  }
}
