import 'package:flutter/material.dart';

enum EditorScene { post, article, series }

typedef ContentEditorFactory =
    ContentEditorController Function({
      required String initialMarkdown,
      required ValueChanged<String> onChange,
      required String placeholder,
      required Future<String?> Function()? onPickImage,
      required Future<bool> Function() onPaste,
      required Widget? Function(BuildContext, String) imageUrlResolver,
    });

abstract interface class ContentEditorController {
  Listenable get contentChanged;
  Listenable get selectionChanged;
  Stream<void> get edits;
  int get characterCount;

  /// Text in the current block and UTF-16 offset, only for a collapsed selection.
  ({String text, int offset})? get caret;
  Rect? get globalCaretRect;
  void replaceInCurrentBlock(int start, int end, String text);

  /// Deliver any buffered Markdown before a draft or submission is captured.
  void flushPendingChanges();
  void setMarkdown(String markdown);
  void insertText(String text);

  /// Undo/redo affordances, exposed by the toolbars both editors show.
  bool get canUndo;
  bool get canRedo;
  void undo();
  void redo();

  void dispose();

  Widget buildEditor({
    required bool editable,
    required bool shrinkWrap,
    required TextStyle? textStyle,
    required KeyEventResult? Function(KeyEvent) onKeyEvent,
  });
}
