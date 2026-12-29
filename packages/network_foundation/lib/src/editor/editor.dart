/// The LKM editor, built on [island_editor].
///
/// This module owns everything editor-related so every LKM client
/// (lkm, SolWatt, …) renders and serializes the same way:
///
/// - [editorDocumentToMarkdown] / [markdownToEditorDocument]: the markdown
///   bridge, including LKM's own inline syntaxes (`@mention`,
///   `==highlight==`, `=!spoiler!=`, `:sticker:`).
/// - [BlockEditor]: the configured editor widget (standard blocks,
///   LKM text styles, `/` menu, floating toolbar).
/// - [EditorConfig]: the extension point for host-specific custom
///   blocks, slash-menu items, the image-insert handler and the trigger
///   character.
/// - [Document] ⇄ mail HTML through [htmlToEditorDocument] /
///   [editorDocumentToHTML]: `<br>` kept as a soft break, lists, quotes,
///   headings and inline code round-tripped, `<pre>` kept as text.
library;

// Re-exported so hosts can register the editor's localization delegate.
export 'package:island_editor/island_editor.dart'
    show
        IslandEditorLocalizations,
        Delta,
        Document,
        EditorState,
        Node,
        Position,
        Selection;

export 'block_editor.dart';
export 'context_menu.dart';
export 'paste_command.dart';
export 'html_codec.dart';
export 'markdown_codec.dart';
export 'blocks/highlight_spoiler_syntaxes.dart';
export 'blocks/code_highlighter.dart';
export 'blocks/code_block.dart';
export 'blocks/image_block.dart';
