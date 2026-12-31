import 'package:flutter/material.dart';

/// Typography shared by post editors, previews and published Markdown.
class ContentStyle {
  const ContentStyle(this.colors);

  final ColorScheme colors;
  static const paragraphGap = 8.0;

  static TextStyle body(ThemeData theme, [TextStyle? overrides]) =>
      (theme.textTheme.bodyLarge ?? const TextStyle(fontSize: 16))
          .copyWith(height: 1.5, color: theme.colorScheme.onSurface)
          .merge(overrides);

  TextStyle mention(TextStyle base) =>
      base.copyWith(color: colors.primary, fontWeight: FontWeight.w600);

  TextStyle highlight(TextStyle base) => base.copyWith(
    backgroundColor: colors.tertiaryContainer,
    color: colors.onTertiaryContainer,
  );

  TextStyle spoiler(TextStyle base, {required bool revealed}) => base.copyWith(
    backgroundColor: colors.inverseSurface,
    color: revealed ? colors.onInverseSurface : Colors.transparent,
  );

  TextStyle sticker(TextStyle base) => base.copyWith(
    backgroundColor: colors.secondaryContainer,
    color: colors.onSecondaryContainer,
  );
}
