import 'package:material_ui/material_ui.dart';

/// Material 3 Expressive segmented list section: outer corners at 16 dp,
/// inner corners at 4 dp, and a 2 dp gap between items.
class SegmentedListSection extends StatelessWidget {
  final List<Widget> children;
  final Color? color;

  const SegmentedListSection({super.key, required this.children, this.color});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardAlpha = theme.cardTheme.color?.a ?? 1.0;
    final baseColor = color ?? theme.colorScheme.surfaceContainerLow;
    final tileColor = baseColor.withValues(alpha: baseColor.a * cardAlpha);
    const outer = Radius.circular(16);
    const inner = Radius.circular(4);

    return Column(
      spacing: 2,
      children: [
        for (var i = 0; i < children.length; i++)
          Builder(
            builder: (context) {
              final borderRadius = BorderRadius.vertical(
                top: i == 0 ? outer : inner,
                bottom: i == children.length - 1 ? outer : inner,
              );
              final shape = RoundedRectangleBorder(borderRadius: borderRadius);

              return Material(
                color: tileColor,
                shape: shape,
                clipBehavior: Clip.antiAlias,
                child: ListTileTheme.merge(
                  shape: shape,
                  dense: true,
                  visualDensity: VisualDensity.compact,
                  minTileHeight: 42,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  child: children[i],
                ),
              );
            },
          ),
      ],
    );
  }
}
