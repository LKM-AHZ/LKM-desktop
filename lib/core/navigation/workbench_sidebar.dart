import 'package:easy_localization/easy_localization.dart';
import 'package:island/core/navigation/tab_destinations.dart';
import 'package:island/core/theme.dart';
import 'package:island/core/theme/workbench_theme.dart';
import 'package:island/shared/widgets/content/cloud_files.dart';
import 'package:island/shared/widgets/workbench_header.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// The shell owns destination order and navigation; this widget only presents it.
class WorkbenchSidebar extends StatelessWidget {
  const WorkbenchSidebar({
    super.key,
    required this.expanded,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelect,
    required this.onAccount,
    this.onToggle,
    this.avatarUrl,
    this.displayName,
  });

  static const collapsedWidth = 80.0;
  static const expandedWidth = 228.0;

  final bool expanded;
  final List<TabDestination> destinations;
  final int? selectedIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onAccount;
  final VoidCallback? onToggle;
  final String? avatarUrl, displayName;

  @override
  Widget build(BuildContext context) {
    final palette = WorkbenchPalette.of(context);
    final text = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final showWorkspace = expanded && constraints.maxHeight >= 520;
        return Material(
          color: palette.rail,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: BorderDirectional(end: BorderSide(color: palette.line)),
            ),
            child: Column(
              children: [
                WorkbenchBrand(expanded: expanded),
                if (showWorkspace)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      SolSpace.lg,
                      0,
                      SolSpace.lg,
                      SolSpace.lg,
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(SolSpace.md),
                      decoration: BoxDecoration(
                        color: palette.panel,
                        borderRadius: BorderRadius.circular(SolRadius.sm),
                        border: Border.all(color: palette.line),
                      ),
                      child: Row(
                        children: [
                          Icon(Symbols.layers, size: 18, color: palette.accent),
                          const SizedBox(width: SolSpace.sm),
                          Expanded(
                            child: Text(
                              'workbench.workspace'.tr(),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: text.labelLarge?.copyWith(
                                color: palette.ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: SolSpace.md,
                      vertical: SolSpace.xs,
                    ),
                    itemCount: destinations.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: SolSpace.xs),
                    itemBuilder: (context, index) {
                      final destination = destinations[index];
                      final selected = selectedIndex == index;
                      final foreground = selected
                          ? WorkbenchPalette.mint
                          : palette.muted;
                      final tile = Semantics(
                        selected: selected,
                        button: true,
                        label: expanded ? null : destination.label,
                        child: Material(
                          color: selected
                              ? WorkbenchPalette.hero
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(SolRadius.sm),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            key: ValueKey('workbench-nav-${destination.id}'),
                            onTap: () => onSelect(index),
                            hoverColor: palette.accent.withValues(alpha: .08),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: SolSpace.md,
                                vertical: SolSpace.md,
                              ),
                              child: Row(
                                mainAxisAlignment: expanded
                                    ? MainAxisAlignment.start
                                    : MainAxisAlignment.center,
                                children: [
                                  IconTheme(
                                    data: IconThemeData(
                                      color: foreground,
                                      size: 21,
                                    ),
                                    child: destination.iconBuilder(selected),
                                  ),
                                  if (expanded) ...[
                                    const SizedBox(width: SolSpace.md),
                                    Expanded(
                                      child: Text(
                                        destination.label,
                                        style: text.bodyMedium?.copyWith(
                                          color: selected
                                              ? WorkbenchPalette.heroText
                                              : palette.ink,
                                          fontWeight: selected
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    if (selected)
                                      const Padding(
                                        padding: EdgeInsetsDirectional.only(
                                          start: SolSpace.xs,
                                        ),
                                        child: Icon(
                                          Symbols.circle,
                                          size: 5,
                                          color: WorkbenchPalette.amber,
                                        ),
                                      ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                      return expanded
                          ? tile
                          : Tooltip(message: destination.label, child: tile);
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(SolSpace.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (onToggle != null)
                        _FooterAction(
                          expanded: expanded,
                          label:
                              (expanded
                                      ? 'workbench.collapseSidebar'
                                      : 'workbench.expandSidebar')
                                  .tr(),
                          icon: Symbols.menu_open,
                          onTap: onToggle!,
                        ),
                      Divider(color: palette.line, height: SolSpace.lg),
                      Tooltip(
                        message: displayName ?? 'login'.tr(),
                        child: InkWell(
                          key: const Key('workbench-sidebar-account'),
                          onTap: onAccount,
                          borderRadius: BorderRadius.circular(SolRadius.sm),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: SolSpace.sm,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                ProfilePictureWidget(
                                  imageUrl: avatarUrl,
                                  fallbackName: displayName ?? 'Phientist',
                                  radius: 16,
                                ),
                                if (expanded) ...[
                                  const SizedBox(width: SolSpace.md),
                                  Expanded(
                                    child: Text(
                                      displayName ?? 'login'.tr(),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: text.labelLarge?.copyWith(
                                        color: palette.ink,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    Symbols.more_horiz,
                                    size: 18,
                                    color: palette.muted,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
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

class _FooterAction extends StatelessWidget {
  const _FooterAction({
    required this.expanded,
    required this.label,
    required this.icon,
    required this.onTap,
  });
  final bool expanded;
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final palette = WorkbenchPalette.of(context);
    return Tooltip(
      message: label,
      child: InkWell(
        key: const Key('workbench-sidebar-toggle'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(SolRadius.sm),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: SolSpace.md,
            vertical: SolSpace.md,
          ),
          child: Row(
            mainAxisAlignment: expanded
                ? MainAxisAlignment.start
                : MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: palette.muted),
              if (expanded) ...[
                const SizedBox(width: SolSpace.md),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: palette.muted),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
