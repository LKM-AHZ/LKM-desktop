import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'block_content_editor.dart';
import 'compose_shared.dart';

/// A Markdown-only submission. Forum uploads are reviewed by the board's
/// attachment pipeline, while comments and quick replies have no upload list.
ComposeState useStandaloneComposer({String? targetId}) {
  final state = useMemoized(() => ComposeLogic.createState(), [targetId]);
  useEffect(
    () =>
        () => ComposeLogic.dispose(state),
    [state],
  );
  return state;
}

class StandaloneEditor extends StatelessWidget {
  const StandaloneEditor({
    super.key,
    required this.state,
    required this.placeholder,
    required this.enabled,
    this.height = 120,
    this.outlined = true,
  });

  final ComposeState state;
  final String placeholder;
  final bool enabled;
  final double height;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    // Wait for the host to resolve the publisher and show the actual field.
    state.ensureEditorLoaded(placeholder: placeholder, allowAttachments: false);
    return Container(
      height: height,
      decoration: outlined
          ? BoxDecoration(
              border: Border.all(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
              borderRadius: BorderRadius.circular(12),
            )
          : null,
      child: BlockContentEditor(
        state: state,
        enabled: enabled,
        shrinkWrap: false,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      ),
    );
  }
}
