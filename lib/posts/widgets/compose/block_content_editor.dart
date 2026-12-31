import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/discovery/services/discovery_service.dart';
import 'package:island/posts/widgets/compose/block_mention_autocomplete.dart';
import 'package:island/posts/widgets/compose/compose_shared.dart';

class BlockContentEditor extends ConsumerStatefulWidget {
  const BlockContentEditor({
    super.key,
    required this.state,
    required this.enabled,
    this.padding = const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
    this.shrinkWrap = true,
    this.textStyle,
  });

  final ComposeState state;
  final bool enabled;
  final EdgeInsetsGeometry padding;

  /// Render inside the host scrollable (compose cards). Article pages that
  /// want editor-internal scrolling can pass false.
  final bool shrinkWrap;

  /// Optional base text style for the editor body and placeholder.
  final TextStyle? textStyle;

  @override
  ConsumerState<BlockContentEditor> createState() => _BlockContentEditorState();
}

/// Editor height cap inside host scrollables: tall enough for roughly a
/// dozen paragraph blocks, past which the editor scrolls internally instead
/// of pushing the whole compose form.
const double _maxEditorHeight = 320;

class _BlockContentEditorState extends ConsumerState<BlockContentEditor> {
  BlockMentionAutocomplete? _autocomplete;
  StreamSubscription? _transactionSub;
  Listenable? _selectionNotifier;

  @override
  void initState() {
    super.initState();
    widget.state.editorLoaded.addListener(_onEditorLoaded);
    // The composer may have built its editor before this widget mounted.
    _onEditorLoaded();
  }

  void _onSelectionChanged() {
    _autocomplete?.onSelectionChanged();
  }

  void _onEditorLoaded() {
    if (!mounted) return;
    final controller = widget.state.editorController;
    if (controller == null || _autocomplete != null) return;
    _autocomplete = BlockMentionAutocomplete(
      context,
      controller,
      onFetchSuggestions: (query) =>
          ref.read(autocompleteServiceProvider).getGeneralSuggestions(query),
      isEnabled: () => widget.enabled,
    );
    _transactionSub = controller.edits.listen(
      (_) => _autocomplete?.onTransaction(),
    );
    _selectionNotifier = controller.selectionChanged;
    _selectionNotifier?.addListener(_onSelectionChanged);
  }

  void _releaseAutocomplete() {
    _selectionNotifier?.removeListener(_onSelectionChanged);
    _selectionNotifier = null;
    _transactionSub?.cancel();
    _transactionSub = null;
    _autocomplete?.dispose();
    _autocomplete = null;
  }

  @override
  void didUpdateWidget(BlockContentEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A composer can hand over a different state (a new request reusing this
    // element). Follow its editor instead of the one it replaced.
    if (oldWidget.state != widget.state) {
      oldWidget.state.editorLoaded.removeListener(_onEditorLoaded);
      widget.state.editorLoaded.addListener(_onEditorLoaded);
      _releaseAutocomplete();
      _onEditorLoaded();
    }
  }

  @override
  void dispose() {
    widget.state.editorLoaded.removeListener(_onEditorLoaded);
    _releaseAutocomplete();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Host flows (paste upload) need provider access; keep the state's
    // reference current on every build.
    widget.state.editorRef = ref;
    // Host flows (the cloud image picker sheet) need a context; keep the
    // state's reference current on every build.
    widget.state.editorContext = context;

    // The composer creates its editor from a hook effect, so this field can
    // build before the controller exists. Rebuilding on [editorLoaded] swaps
    // the placeholder for the editable surface as soon as it appears.
    return ValueListenableBuilder<bool>(
      valueListenable: widget.state.editorLoaded,
      builder: (context, _, _) {
        final controller = widget.state.editorController;
        if (controller == null) {
          return const SizedBox(height: 48);
        }

        final editor = controller.buildEditor(
          editable: widget.enabled,
          shrinkWrap: widget.shrinkWrap,
          textStyle: widget.textStyle,
          // Route keys through the mention popup first: while it is open,
          // arrows/enter/escape navigate it instead of the document.
          onKeyEvent: (event) => _autocomplete?.handleKey(event),
        );

        return Padding(
          padding: widget.padding,
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.hasBoundedHeight) {
                return editor;
              }
              // The editor hosts an internal Overlay that requires finite
              // constraints. Inside a host scrollable (compose form/card) the
              // height is unbounded, so cap the editor with a ConstrainedBox:
              // the shrink-wrapped viewport measures its own content and stops
              // growing at [_maxEditorHeight], scrolling internally past that.
              // Never ask a viewport for intrinsic height: IntrinsicHeight
              // cannot measure a nested scroll view and throws during layout.
              return ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: 56,
                  maxHeight: _maxEditorHeight,
                ),
                child: editor,
              );
            },
          ),
        );
      },
    );
  }
}
