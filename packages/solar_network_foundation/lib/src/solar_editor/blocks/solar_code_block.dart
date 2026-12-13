/// Solar's fenced code block: an editable, syntax-highlighted `code` node.
///
/// The generic Island Editor has no code block component (only the markdown
/// encoder), so a fenced block decoded to nothing and saved back empty. This
/// module owns the node, the markdown decoder for `<pre><code>` (and therefore
/// ``` fences), the block component and its keyboard behaviour. Rendering
/// reuses [highlightSolarCode], the same highlighter the read-only post
/// renderer uses, so the editor and the timeline paint code identically.
library;

import 'package:flutter/material.dart';
import 'package:island_editor/island_editor.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:provider/provider.dart';

import 'solar_code_highlighter.dart';

class SolarCodeBlockKeys {
  const SolarCodeBlockKeys._();

  static const String type = 'code';

  /// The fence info string (` ```dart ` stores `dart`). Empty for plain text.
  static const String language = 'language';

  static const String delta = blockComponentDelta;
}

Node solarCodeBlockNode({String? language, Delta? delta}) {
  return Node(
    type: SolarCodeBlockKeys.type,
    attributes: {
      SolarCodeBlockKeys.delta: (delta ?? Delta()).toJson(),
      SolarCodeBlockKeys.language: language ?? '',
    },
  );
}

/// Decodes `<pre><code class="language-x">…</code></pre>` (the AST both fenced
/// and indented code blocks produce) into a code node.
///
/// Runs before the fallback parser, which would otherwise flatten the fence to
/// paragraphs. The trailing newline the markdown package appends is dropped so
/// the document text is exactly what was fenced.
class SolarCodeBlockParser extends CustomMarkdownParser {
  const SolarCodeBlockParser();

  @override
  List<Node> transform(
    md.Node element,
    List<CustomMarkdownParser> parsers, {
    MarkdownListType listType = MarkdownListType.unknown,
    int? startNumber,
  }) {
    if (element is! md.Element || element.tag != 'pre') return const [];
    final children = element.children;
    if (children == null || children.isEmpty) return const [];
    final code = children.first;
    if (code is! md.Element || code.tag != 'code') return const [];

    final className = code.attributes['class'] ?? '';
    final language = className.startsWith('language-')
        ? className.substring('language-'.length)
        : '';
    final text = code.textContent;
    final stripped = text.endsWith('\n')
        ? text.substring(0, text.length - 1)
        : text;
    return [
      solarCodeBlockNode(
        language: language,
        delta: stripped.isEmpty ? Delta() : (Delta()..insert(stripped)),
      ),
    ];
  }
}

/// Enter inside a code block inserts a soft break instead of splitting the
/// block into a paragraph (the standard handler's behaviour).
final CharacterShortcutEvent solarCodeBlockNewLine = CharacterShortcutEvent(
  key: 'insert a new line in a code block',
  character: '\n',
  handler: (editorState) async {
    final selection = editorState.selection?.normalized;
    if (selection == null) return false;
    final node = editorState.getNodeAtPath(selection.end.path);
    if (node == null || node.type != SolarCodeBlockKeys.type) return false;
    if (!selection.isCollapsed) {
      await editorState.deleteSelection(selection);
    }
    await editorState.insertTextAtCurrentSelection('\n');
    return true;
  },
);

/// `/` menu entry: insert a code block after the caret.
void insertSolarCodeBlockAfterSelection(EditorState editorState) {
  insertNodeAfterSelection(editorState, solarCodeBlockNode());
}

class SolarCodeBlockComponentBuilder extends BlockComponentBuilder {
  SolarCodeBlockComponentBuilder({super.configuration});

  @override
  BlockComponentWidget build(BlockComponentContext blockComponentContext) {
    final node = blockComponentContext.node;
    return SolarCodeBlockComponentWidget(
      key: node.key,
      node: node,
      configuration: configuration,
      showActions: showActions(node),
      actionBuilder: (context, state) => actionBuilder(
        blockComponentContext,
        state,
      ),
      actionTrailingBuilder: (context, state) => actionTrailingBuilder(
        blockComponentContext,
        state,
      ),
    );
  }

  @override
  BlockComponentValidate get validate => (node) => node.delta != null;
}

class SolarCodeBlockComponentWidget extends BlockComponentStatefulWidget {
  const SolarCodeBlockComponentWidget({
    super.key,
    required super.node,
    super.showActions,
    super.actionBuilder,
    super.actionTrailingBuilder,
    super.configuration = const BlockComponentConfiguration(),
  });

  @override
  State<SolarCodeBlockComponentWidget> createState() =>
      _SolarCodeBlockComponentWidgetState();
}

class _SolarCodeBlockComponentWidgetState
    extends State<SolarCodeBlockComponentWidget>
    with
        SelectableMixin,
        DefaultSelectableMixin,
        BlockComponentConfigurable,
        BlockComponentBackgroundColorMixin,
        BlockComponentTextDirectionMixin,
        BlockComponentAlignMixin {
  @override
  final forwardKey = GlobalKey(debugLabel: 'flowy_rich_text');

  @override
  GlobalKey<State<StatefulWidget>> get containerKey => widget.node.key;

  @override
  GlobalKey<State<StatefulWidget>> blockComponentKey = GlobalKey(
    debugLabel: SolarCodeBlockKeys.type,
  );

  @override
  BlockComponentConfiguration get configuration => widget.configuration;

  @override
  Node get node => widget.node;

  @override
  late final editorState = Provider.of<EditorState>(context, listen: false);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final editorStyle = editorState.editorStyle;
    final codeStyle = editorStyle.textStyleConfiguration.code;
    final baseStyle = codeStyle.copyWith(
      fontFamily: codeStyle.fontFamily ?? 'monospace',
      fontSize: codeStyle.fontSize ?? 14,
      color: scheme.onSurface,
      backgroundColor: Colors.transparent,
      height: 1.5,
    );
    final language =
        node.attributes[SolarCodeBlockKeys.language] as String? ?? '';
    final textDirection = calculateTextDirection(
      layoutDirection: Directionality.maybeOf(context),
    );

    Widget child = Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: const BorderRadius.all(Radius.circular(10)),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: IslandRichText(
        key: forwardKey,
        delegate: this,
        node: node,
        editorState: editorState,
        textAlign: textAlign,
        placeholderText: placeholderText,
        // Re-highlight on every rebuild; the plain text is preserved exactly,
        // so cursor geometry and the IME stay aligned.
        textSpanDecorator: (textSpan) => highlightSolarCode(
          textSpan.toPlainText(),
          language: language,
          baseStyle: baseStyle,
          brightness: theme.brightness,
        ),
        placeholderTextSpanDecorator: (textSpan) => textSpan.updateTextStyle(
          placeholderTextStyleWithTextSpan(textSpan: textSpan),
        ),
        textDirection: textDirection,
        cursorColor: editorStyle.cursorColor,
        selectionColor: editorStyle.selectionColor,
        cursorWidth: editorStyle.cursorWidth,
      ),
    );

    child = Container(
      key: blockComponentKey,
      padding: padding,
      child: child,
    );

    child = BlockSelectionContainer(
      node: node,
      delegate: this,
      listenable: editorState.selectionNotifier,
      remoteSelection: editorState.remoteSelections,
      blockColor: editorState.editorStyle.selectionColor,
      supportTypes: const [
        BlockSelectionType.block,
      ],
      child: child,
    );

    if (widget.showActions && widget.actionBuilder != null) {
      child = BlockComponentActionWrapper(
        node: node,
        actionBuilder: widget.actionBuilder!,
        actionTrailingBuilder: widget.actionTrailingBuilder,
        child: child,
      );
    }

    return child;
  }
}
