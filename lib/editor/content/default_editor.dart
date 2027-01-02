import 'package:flutter/material.dart';
import 'package:island_editor/island_editor.dart';
import 'package:network_foundation/network_foundation.dart';

import 'content_editor.dart';
import 'inline_media.dart';
import 'super_editor_adapter.dart';

ContentEditorFactory editorFor(EditorScene scene) => switch (scene) {
  EditorScene.post => createSuperEditor,
  EditorScene.article || EditorScene.series => createIslandEditor,
};

ContentEditorController createIslandEditor({
  required String initialMarkdown,
  required ValueChanged<String> onChange,
  required String placeholder,
  required Future<String?> Function()? onPickImage,
  required Future<bool> Function() onPaste,
  required Widget? Function(BuildContext, String) imageUrlResolver,
}) => _IslandAdapter(
  EditorController(
    initialMarkdown: initialMarkdown,
    config: EditorConfig(
      placeholder: placeholder,
      onPickImage: onPickImage,
      onPaste: onPaste,
      imageUrlResolver: imageUrlResolver,
      inlineMediaBuilder: buildMediaSpan,
    ),
  )..onChange = onChange,
);

class _IslandAdapter implements ContentEditorController {
  _IslandAdapter(this._controller);
  final EditorController _controller;
  EditorState get _editorState => _controller.editorState;

  @override
  Listenable get contentChanged => _controller.contentChanged;
  @override
  Listenable get selectionChanged => _editorState.selectionNotifier;
  @override
  Stream<void> get edits => _editorState.transactionStream
      .where((event) => event.$1 == TransactionTime.after)
      .map<void>((_) {});

  @override
  int get characterCount => _countNodeCharacters(_editorState.document.root);

  static int _countNodeCharacters(Node node) {
    var total = node.delta?.toPlainText().characters.length ?? 0;
    for (final child in node.children) {
      total += _countNodeCharacters(child);
    }
    return total;
  }

  @override
  ({String text, int offset})? get caret {
    final selection = _editorState.selection;
    if (selection == null || !selection.isCollapsed) return null;
    final text = _editorState
        .getNodeAtPath(selection.start.path)
        ?.delta
        ?.toPlainText();
    if (text == null) return null;
    return (text: text, offset: selection.start.offset.clamp(0, text.length));
  }

  @override
  Rect? get globalCaretRect {
    final selection = _editorState.selection;
    if (selection == null) return null;

    Rect? globalRect = _editorState.selectionRects().firstOrNull;
    if (globalRect == null) {
      final node = _editorState.getNodeAtPath(selection.start.path);
      final selectable = node?.selectable;
      final localRect = selectable?.getCursorRectInPosition(
        selection.start,
        shiftWithBaseOffset: true,
      );
      if (selectable != null && localRect != null) {
        globalRect = selectable.transformRectToGlobal(
          localRect,
          shiftWithBaseOffset: true,
        );
      }
    }
    return globalRect;
  }

  @override
  void replaceInCurrentBlock(int start, int end, String text) {
    final selection = _editorState.selection;
    if (selection == null || !selection.isCollapsed) return;
    final node = _editorState.getNodeAtPath(selection.start.path);
    if (node == null || node.delta == null) return;
    final transaction = _editorState.transaction
      ..replaceText(node, start, end - start, text)
      ..afterSelection = Selection.collapsed(
        Position(path: node.path, offset: start + text.length),
      );
    _editorState.apply(transaction);
  }

  @override
  void flushPendingChanges() => _controller.flushPendingChanges();

  @override
  void setMarkdown(String markdown) => _controller.setMarkdown(markdown);
  @override
  void insertText(String text) => _controller.insertText(text);
  @override
  bool get canUndo => !_editorState.undoManager.undoStack.isEmpty;
  @override
  bool get canRedo => !_editorState.undoManager.redoStack.isEmpty;
  @override
  void undo() => _editorState.undoManager.undo();
  @override
  void redo() => _editorState.undoManager.redo();
  @override
  void dispose() => _controller.dispose();

  @override
  Widget buildEditor({
    required bool editable,
    required bool shrinkWrap,
    required TextStyle? textStyle,
    required KeyEventResult? Function(KeyEvent) onKeyEvent,
  }) => BlockEditor(
    controller: _controller,
    editable: editable,
    shrinkWrap: shrinkWrap,
    textStyle: textStyle,
    onKeyEvent: onKeyEvent,
  );
}
