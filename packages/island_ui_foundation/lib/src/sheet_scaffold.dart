import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';

class SheetScaffold extends StatefulWidget {
  final Widget? title;
  final String? titleText;
  final Widget? leading;
  final List<Widget> actions;
  final Widget child;
  final double heightFactor;
  final double? height;
  final VoidCallback? onClose;
  final bool showHeader;
  final bool showDragHandle;

  const SheetScaffold({
    super.key,
    required this.child,
    this.title,
    this.titleText,
    this.leading,
    this.actions = const [],
    this.heightFactor = 0.8,
    this.height,
    this.onClose,
    this.showHeader = true,
    this.showDragHandle = true,
  });

  @override
  State<SheetScaffold> createState() => _SheetScaffoldState();
}

class _SheetScaffoldState extends State<SheetScaffold> {
  bool _isScrolled = false;

  Widget _buildDragHandle(BuildContext context) {
    final theme = Theme.of(context);
    final bottomSheetTheme = theme.bottomSheetTheme;
    final handleSize = bottomSheetTheme.dragHandleSize ?? const Size(32, 4);
    final handleColor =
        bottomSheetTheme.dragHandleColor ??
        theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.4);

    return ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 6),
        child: Center(
          child: Container(
            width: handleSize.width,
            height: handleSize.height,
            decoration: ShapeDecoration(
              color: handleColor,
              shape: const StadiumBorder(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final titleStyle = theme.textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w500,
      color: colorScheme.onSurface,
    );

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: _isScrolled
            ? colorScheme.surfaceContainerHigh
            : Colors.transparent,
        border: Border(
          bottom: BorderSide(
            color: _isScrolled
                ? colorScheme.outlineVariant.withValues(alpha: 0.5)
                : Colors.transparent,
            width: 0.5,
          ),
        ),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.showDragHandle) _buildDragHandle(context),
          Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              widget.showDragHandle ? 0 : 8,
              12,
              6,
            ),
            child: Row(
              children: [
                if (widget.leading != null) ...[
                  widget.leading!,
                  const SizedBox(width: 8),
                ],
                if (widget.title != null || widget.titleText != null)
                  Expanded(
                    child: widget.title != null
                        ? DefaultTextStyle.merge(
                            style: titleStyle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            child: widget.title!,
                          )
                        : Text(
                            widget.titleText!,
                            style: titleStyle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                  )
                else
                  const Spacer(),
                ...widget.actions,
                IconButton(
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  icon: Icon(Symbols.close, color: colorScheme.onSurface),
                  onPressed: () => widget.onClose != null
                      ? widget.onClose?.call()
                      : Navigator.pop(context),
                  style: IconButton.styleFrom(
                    minimumSize: const Size(32, 32),
                    padding: const EdgeInsets.all(6),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final mediaQuery = MediaQuery.of(context);
        final keyboardInset = mediaQuery.viewInsets.bottom;
        // Use the height the sheet is actually laid out into: on web the
        // MediaQuery height can disagree with the viewport, and multiplying
        // the wrong one by the factor pushed every sheet past the bottom edge.
        final viewportHeight = constraints.hasBoundedHeight
            ? constraints.maxHeight
            : mediaQuery.size.height;
        final maxHeight = widget.height ?? viewportHeight * widget.heightFactor;
        // The keyboard steals room from the bottom of the screen. Clamp the
        // sheet content to the part that stays visible instead of subtracting
        // the inset from the sheet height: the latter squeezes the content
        // into `heightFactor * screen - keyboard`, which collapses a form to
        // a sliver (and overflows) as soon as a field is focused.
        final contentHeight = (viewportHeight - keyboardInset).clamp(
          0.0,
          maxHeight,
        );

        return AnimatedPadding(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          padding: EdgeInsets.only(bottom: keyboardInset),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: contentHeight),
            child: Column(
              children: [
                if (widget.showHeader) _buildHeader(context),
                Expanded(
                  child: NotificationListener<ScrollNotification>(
                    onNotification: (notification) {
                      if (notification.metrics.axis != Axis.vertical) {
                        return false;
                      }
                      final isScrolled = notification.metrics.pixels > 0;
                      if (isScrolled != _isScrolled) {
                        setState(() {
                          _isScrolled = isScrolled;
                        });
                      }
                      return false;
                    },
                    child: widget.child,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
