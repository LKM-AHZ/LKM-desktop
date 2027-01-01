import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:island/posts/widgets/compose/block_content_editor.dart';
import 'package:island/posts/widgets/compose/compose_shared.dart';
import 'package:island/posts/widgets/compose/editor_v9_palette.dart';
import 'package:material_ui/material_ui.dart';

KeyEventResult _preserveComposeFieldFocus(FocusNode node, KeyEvent event) {
  final isArrowKey =
      event.logicalKey == LogicalKeyboardKey.arrowUp ||
      event.logicalKey == LogicalKeyboardKey.arrowDown ||
      event.logicalKey == LogicalKeyboardKey.arrowLeft ||
      event.logicalKey == LogicalKeyboardKey.arrowRight;
  final isEnterKey = event.logicalKey == LogicalKeyboardKey.enter;
  final hasModifier =
      HardwareKeyboard.instance.isControlPressed ||
      HardwareKeyboard.instance.isMetaPressed ||
      HardwareKeyboard.instance.isAltPressed;
  final isKeyDownEvent = event is KeyDownEvent || event is KeyRepeatEvent;

  if (isKeyDownEvent && isArrowKey && !hasModifier) {
    return KeyEventResult.ignored;
  }
  if (isKeyDownEvent && isEnterKey && !hasModifier) {
    return KeyEventResult.ignored;
  }
  return KeyEventResult.ignored;
}

/// Article writing surface in the V9 style: a large paper-like title, an
/// optional excerpt and the rich block editor, all on one borderless column.
class ComposeFormFields extends StatelessWidget {
  final ComposeState state;
  final bool enabled;

  /// When true, the content editor expands to fill all remaining vertical
  /// space and scrolls internally instead of shrinking to a fixed cap.
  final bool expandContent;

  const ComposeFormFields({
    super.key,
    required this.state,
    this.enabled = true,
    this.expandContent = true,
  });

  @override
  Widget build(BuildContext context) {
    final fieldsEnabled = enabled && state.currentPublisher.value != null;
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 640;
        final titleSize = compact ? 29.0 : 37.0;
        final titleStyle = TextStyle(
          color: EditorV9Palette.ink,
          fontSize: titleSize,
          fontWeight: FontWeight.w800,
          height: 1.34,
          letterSpacing: compact ? -0.6 : -1.0,
        );

        final editor = BlockContentEditor(
          padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 4),
          state: state,
          enabled: fieldsEnabled,
          shrinkWrap: !expandContent,
          textStyle: const TextStyle(
            color: EditorV9Palette.ink2,
            fontSize: 16.8,
            height: 1.9,
            letterSpacing: 0.005,
          ),
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Focus(
              onKeyEvent: _preserveComposeFieldFocus,
              child: TextField(
                controller: state.titleController,
                enabled: fieldsEnabled,
                maxLines: null,
                textInputAction: TextInputAction.newline,
                decoration: InputDecoration(
                  hintText: 'articleTitleHint'.tr(),
                  hintStyle: titleStyle.copyWith(
                    color: const Color(0xFFA5AFA8),
                    fontWeight: FontWeight.w700,
                    letterSpacing: compact ? -0.4 : -0.8,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  filled: false,
                  isCollapsed: true,
                  contentPadding: const EdgeInsets.only(top: 10, bottom: 4),
                ),
                style: titleStyle,
                onTapOutside: (_) =>
                    FocusManager.instance.primaryFocus?.unfocus(),
              ),
            ),
            const SizedBox(height: 6),
            Focus(
              onKeyEvent: _preserveComposeFieldFocus,
              child: TextField(
                controller: state.descriptionController,
                enabled: fieldsEnabled,
                minLines: 1,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'articleExcerptHint'.tr(),
                  hintStyle: const TextStyle(
                    color: Color(0xFF99A69E),
                    fontSize: 16.0,
                    height: 1.7,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  filled: false,
                  isCollapsed: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 3),
                ),
                style: const TextStyle(
                  color: Color(0xFF536A5E),
                  fontSize: 16.0,
                  height: 1.7,
                ),
                onTapOutside: (_) =>
                    FocusManager.instance.primaryFocus?.unfocus(),
              ),
            ),
            const SizedBox(height: 18),
            if (expandContent) Expanded(child: editor) else editor,
          ],
        );
      },
    );
  }
}
