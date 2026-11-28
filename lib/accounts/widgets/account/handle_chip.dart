import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';

/// A reusable widget for displaying user handles with Material Design 3 styling.
///
/// Example usage:
/// ```dart
/// HandleChip(handle: 'john_doe')
/// HandleChip(handle: 'john_doe', allowCopy: true)
/// ```
class HandleChip extends StatelessWidget {
  /// The username/handle (without the @ prefix)
  final String handle;

  /// Whether to show a copy button
  final bool allowCopy;

  /// Text copied by the copy button. Defaults to `@handle`; set it when the
  /// chip shows less than what should reach the clipboard.
  final String? copyText;

  /// Custom padding
  final EdgeInsetsGeometry? padding;

  /// Custom border radius
  final double? borderRadius;

  /// Callback when the chip is tapped
  final VoidCallback? onTap;

  /// Maximum lines for the handle text
  final int maxLines;

  /// Custom text style
  final TextStyle? textStyle;

  /// Custom background color
  final Color? backgroundColor;

  /// Custom foreground color
  final Color? foregroundColor;

  const HandleChip({
    super.key,
    required this.handle,
    this.allowCopy = false,
    this.copyText,
    this.padding,
    this.borderRadius,
    this.onTap,
    this.maxLines = 1,
    this.textStyle,
    this.backgroundColor,
    this.foregroundColor,
  });

  String get _fullHandle => '@$handle';

  String get _copyValue => copyText ?? _fullHandle;

  Future<void> _copyToClipboard(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: _copyValue));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Copied $_copyValue'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Widget _buildHandleText(BuildContext context, Color fgColor) {
    final theme = Theme.of(context);
    final baseStyle =
        textStyle ??
        theme.textTheme.bodySmall?.copyWith(
          color: fgColor,
          fontWeight: FontWeight.w500,
        );

    return Text(
      '@$handle',
      style: baseStyle,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final bgColor =
        backgroundColor ??
        theme.colorScheme.surfaceContainerHighest.withOpacity(0.7);
    final fgColor = foregroundColor ?? theme.colorScheme.onSurfaceVariant;

    final chipContent = Container(
      padding:
          padding ?? const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(borderRadius ?? 12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: _buildHandleText(context, fgColor)),
          if (allowCopy) ...[
            const SizedBox(width: 4),
            InkWell(
              onTap: () => _copyToClipboard(context),
              borderRadius: BorderRadius.circular(8),
              child: Icon(
                Symbols.content_copy,
                size: 12,
                color: fgColor.withOpacity(0.7),
              ),
            ),
          ],
        ],
      ),
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius ?? 12),
        child: chipContent,
      );
    }

    return chipContent;
  }
}
