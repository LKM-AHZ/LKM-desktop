import 'package:island/core/theme.dart';
import 'package:material_ui/material_ui.dart';

/// A bounded image stage that is present on the route's first frame, even
/// while file metadata is loading, so Hero can discover its destination.
class FileDetailPreview extends StatelessWidget {
  const FileDetailPreview({super.key, this.heroTag, this.child});

  final String? heroTag;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final preview = ClipRRect(
      borderRadius: SolRadius.cardRadius,
      child: AspectRatio(
        aspectRatio: 16 / 10,
        child: ColoredBox(
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          child: child ?? const Center(child: CircularProgressIndicator()),
        ),
      ),
    );
    if (heroTag == null) return preview;
    return Hero(
      tag: heroTag!,
      transitionOnUserGestures: true,
      // Keep the source image in flight instead of flying a loading spinner.
      flightShuttleBuilder: (_, _, direction, from, to) =>
          ((direction == HeroFlightDirection.push ? from : to).widget as Hero)
              .child,
      child: preview,
    );
  }
}
