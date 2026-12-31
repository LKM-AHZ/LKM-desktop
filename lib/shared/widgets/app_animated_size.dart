import 'package:material_ui/material_ui.dart';

/// An [AnimatedSize] that steps aside when motion is reduced.
///
/// Besides honoring the accessibility preference, skipping the render object
/// avoids [RenderAnimatedSize] re-dirtying itself from inside its own layout
/// pass when its child changes size while animations are turned off.
class AppAnimatedSize extends StatelessWidget {
  const AppAnimatedSize({
    super.key,
    required this.child,
    required this.duration,
    this.curve = Curves.linear,
    this.alignment = Alignment.center,
    this.onEnd,
  });

  final Widget child;
  final Duration duration;
  final Curve curve;
  final AlignmentGeometry alignment;
  final VoidCallback? onEnd;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context) || duration == Duration.zero) {
      return child;
    }
    return AnimatedSize(
      duration: duration,
      curve: curve,
      alignment: alignment,
      onEnd: onEnd,
      child: child,
    );
  }
}
