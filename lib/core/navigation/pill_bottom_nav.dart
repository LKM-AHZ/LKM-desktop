import 'package:material_ui/material_ui.dart';
import 'package:island/core/theme.dart';
import 'package:island/shared/widgets/pill_surface.dart'
    show kPillSideGutter;

/// Vertical gutter below the floating tab bar.
///
/// Same value as the header pills' side gutter, so the two bars read as one
/// family: the capsule is inset from the viewport on all three free sides
/// rather than welded to the bottom edge.
const double kBottomNavGutter = SolSpace.md;

/// Height the tab bar's scaffold slot occupies beyond its own controls.
///
/// A `Scaffold(extendBody: true)` hands the slot's full height to the page as
/// `MediaQuery.padding.bottom`, so a page that has to clear the bar — and any
/// test standing in for the shell — should size the bar as
/// `kBottomNavHeight + kBottomNavPillInset + safeArea`.
///
/// Only the bottom gutter counts: the slot ends at the capsule's top edge, so
/// pages clear the bar itself rather than an empty band above it (matching
/// SolWatt's `MobileBottomNavBar.bottomClearance`).
const double kBottomNavPillInset = kBottomNavGutter;

/// Transparent bottom bar floated over the page.
///
/// Only the destination icons are painted; the slot keeps the same height as
/// the old capsule so `extendBody` still gives pages the same bottom
/// clearance. The home-indicator inset is spent outside the icon row.
class PillBottomNav extends StatelessWidget {
  final Widget child;

  const PillBottomNav({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    // `viewPadding` rather than `padding`: the slot must reserve the device
    // inset even when an ancestor has already folded a bar height into it.
    final safeArea = MediaQuery.viewPaddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        kPillSideGutter,
        0,
        kPillSideGutter,
        kBottomNavGutter + safeArea,
      ),
      child: MediaQuery.removePadding(
        context: context,
        removeBottom: true,
        child: child,
      ),
    );
  }
}

/// One destination in a [PillNavigationBar].
///
/// The selected destination is painted by the bar rather than by the icon, so
/// [iconBuilder] only has to draw the glyph and its badges.
class PillNavigationDestination {
  final String label;
  final Widget Function(bool selected) iconBuilder;

  const PillNavigationDestination({
    required this.label,
    required this.iconBuilder,
  });
}

/// Icon-only destinations for [PillBottomNav].
///
/// Only the glyphs are painted: the selected destination is marked by its
/// filled icon and brand colour, with no capsule or pill background.
class PillNavigationBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<PillNavigationDestination> destinations;
  final double height;

  const PillNavigationBar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.destinations,
    this.height = 56.0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Row(
        children: [
          for (var index = 0; index < destinations.length; index++)
            Expanded(
              child: _PillNavDestination(
                destination: destinations[index],
                selected: index == selectedIndex,
                onTap: () => onDestinationSelected(index),
              ),
            ),
        ],
      ),
    );
  }
}

class _PillNavDestination extends StatelessWidget {
  final PillNavigationDestination destination;
  final bool selected;
  final VoidCallback onTap;

  const _PillNavDestination({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      selected: selected,
      label: destination.label,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 3),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: SolRadius.pillRadius,
            onTap: onTap,
            child: Center(
              child: IconTheme.merge(
                data: IconThemeData(
                  size: 22,
                  fill: selected ? 1 : 0,
                  color: selected ? scheme.primary : scheme.onSurfaceVariant,
                ),
                child: destination.iconBuilder(selected),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
