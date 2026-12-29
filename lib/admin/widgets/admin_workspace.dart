import 'package:easy_localization/easy_localization.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:island/core/theme.dart';

class AdminDestination {
  const AdminDestination(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// Shared admin navigation: a scrollable sidebar on desktop, tabs on phones.
class AdminWorkspace extends StatelessWidget {
  const AdminWorkspace({
    super.key,
    required this.destinations,
    required this.controller,
    required this.child,
  });

  final List<AdminDestination> destinations;
  final TabController controller;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 900) {
          return Column(
            children: [
              TabBar(
                controller: controller,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                tabs: [
                  for (final item in destinations)
                    Tab(text: item.label, icon: Icon(item.icon, size: 20)),
                ],
              ),
              Expanded(child: child),
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 224,
              decoration: BoxDecoration(
                border: Border(right: BorderSide(color: colors.outlineVariant)),
              ),
              child: Material(
                color: colors.surfaceContainerLow,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(SolSpace.xxl),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(SolSpace.sm),
                            decoration: BoxDecoration(
                              color: colors.primaryContainer,
                              borderRadius: SolRadius.controlRadius,
                            ),
                            child: Icon(
                              Symbols.admin_panel_settings,
                              color: colors.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(width: SolSpace.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Phientist', style: theme.textTheme.titleMedium),
                                Text(
                                  'adminUi.workspace'.tr(),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListenableBuilder(
                        listenable: controller,
                        builder: (context, _) => ListView.separated(
                          padding: const EdgeInsets.symmetric(
                            horizontal: SolSpace.md,
                            vertical: SolSpace.sm,
                          ),
                          itemCount: destinations.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: SolSpace.xs),
                          itemBuilder: (context, index) {
                            final item = destinations[index];
                            final selected = controller.index == index;
                            return ListTile(
                              selected: selected,
                              selectedTileColor: colors.secondaryContainer,
                              selectedColor: colors.onSecondaryContainer,
                              shape: const RoundedRectangleBorder(
                                borderRadius: SolRadius.controlRadius,
                              ),
                              leading: Icon(item.icon, size: 20),
                              title: Text(
                                item.label,
                                style: theme.textTheme.labelLarge,
                              ),
                              onTap: () => controller.animateTo(index),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(child: child),
          ],
        );
      },
    );
  }
}

class AdminStatusBadge extends StatelessWidget {
  const AdminStatusBadge({
    super.key,
    required this.label,
    this.warning = false,
  });
  final String label;
  final bool warning;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: SolSpace.md,
        vertical: SolSpace.xs,
      ),
      decoration: BoxDecoration(
        color: warning ? colors.errorContainer : colors.secondaryContainer,
        borderRadius: SolRadius.pillRadius,
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: warning
              ? colors.onErrorContainer
              : colors.onSecondaryContainer,
        ),
      ),
    );
  }
}

String adminRoleLabel(String role) {
  const keys = {
    'member',
    'columnist',
    'author',
    'incubated_member',
    'org_member',
    'content_reviewer',
    'content_publisher',
    'super_admin',
  };
  final name = role.split(':').last;
  return keys.contains(name) ? 'adminUi.role_$name'.tr() : role;
}
