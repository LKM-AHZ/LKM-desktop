import 'dart:async';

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
    _doc.addListener(_changed);
    _composer.selectionNotifier.addListener(_selection);
  }

  void _selection() => selectionChanged.value++;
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
    _release();
    _load(markdown);
    _session.value++;
    contentChanged.value++;
    _selection();
  }

  @override
  void dispose() {
    _disposed = true;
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

  Future<void> _paste() async {
    final current = _editor;
    if (!await paste() && !_disposed && current == _editor) _ops.paste();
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
