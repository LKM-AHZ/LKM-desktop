import 'package:material_ui/material_ui.dart';

class StartupProgressBar extends StatelessWidget {
  final double progress;
  final bool isErrored;
  final ColorScheme colorScheme;

  const StartupProgressBar({
    super.key,
    required this.progress,
    required this.isErrored,
    required this.colorScheme,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: progress.clamp(0.0, 1.0)),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) => LinearProgressIndicator(
        value: value,
        minHeight: 4,
        borderRadius: BorderRadius.circular(4),
        stopIndicatorRadius: 0,
        backgroundColor: colorScheme.primary.withValues(alpha: 0.1),
        valueColor: AlwaysStoppedAnimation(
          isErrored ? colorScheme.error : colorScheme.primary,
        ),
      ),
    );
  }
}
