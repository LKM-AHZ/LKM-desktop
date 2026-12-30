import 'dart:math' as math;

import 'package:island/posts/widgets/compose/editor_v9_palette.dart';
import 'package:material_ui/material_ui.dart';

/// Desktop V9 property panel: a flat anchored popover below a property pill.
/// The barrier is transparent (no dimming) and dismisses on an outside click.
Future<T?> showComposeAnchoredPanel<T>({
  required BuildContext anchorContext,
  required double width,
  required double height,
  required WidgetBuilder builder,
}) {
  final anchor = anchorContext.findRenderObject() as RenderBox?;
  final overlayState = Overlay.of(anchorContext, rootOverlay: true);
  final overlay = overlayState.context.findRenderObject() as RenderBox?;
  if (anchor == null || !anchor.hasSize || overlay == null) {
    return Future<T?>.value();
  }

  final anchorTopLeft = anchor.localToGlobal(Offset.zero, ancestor: overlay);
  final anchorBottom = anchor.localToGlobal(
    Offset(0, anchor.size.height),
    ancestor: overlay,
  );
  final screen = overlay.size;
  final panelWidth = math.min(width, screen.width - 24);
  final panelHeight = math.min(height, math.max(220.0, screen.height - 24));
  final left = anchorTopLeft.dx
      .clamp(12.0, math.max(12.0, screen.width - panelWidth - 12))
      .toDouble();
  final top = (anchorBottom.dy + 8)
      .clamp(12.0, math.max(12.0, screen.height - panelHeight - 12))
      .toDouble();

  return showGeneralDialog<T>(
    context: anchorContext,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(
      anchorContext,
    ).modalBarrierDismissLabel,
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 140),
    pageBuilder: (dialogContext, animation, secondaryAnimation) {
      return Stack(
        children: [
          Positioned(
            left: left,
            top: top,
            width: panelWidth,
            height: panelHeight,
            child: Material(
              color: const Color(0xFFFFFEFA),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: const BorderSide(color: EditorV9Palette.line),
              ),
              clipBehavior: Clip.antiAlias,
              child: builder(dialogContext),
            ),
          ),
        ],
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
        child: child,
      );
    },
  );
}
