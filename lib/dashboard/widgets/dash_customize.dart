import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:island/shared/hooks/material_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:island/shared/widgets/layouts/sheet_scaffold.dart';
import 'package:island/core/config.dart';
import 'package:island/core/theme/workbench_theme.dart';
import 'package:island/dashboard/models/dashboard_layout.dart';
import 'package:island/dashboard/models/mobile_dashboard_layout.dart';
import 'package:island/dashboard/pods/mobile_dashboard_layout.dart';
import 'package:island/shared/widgets/alert.dart';
import 'package:styled_widget/styled_widget.dart';

class DashboardCustomizationSheet extends HookConsumerWidget {
  const DashboardCustomizationSheet({super.key});

  static Map<String, Map<String, dynamic>> _getCardMetadata(
    BuildContext context,
  ) {
    final metadata = <String, Map<String, dynamic>>{
      for (final card in [
        ('questions', Symbols.help_center),
        ('projects', Symbols.rocket_launch),
        ('columns', Symbols.auto_stories),
        ('competitions', Symbols.emoji_events),
      ])
        card.$1: {'name': 'home.${card.$1}'.tr(), 'icon': card.$2},
    };
    return metadata;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tabController = useMaterialTabController(initialLength: 2);
    final appSettings = ref.watch(appSettingsProvider);

    // Phone layout is its own ordered module list. The four community cards
    // stay in a separate group so their existing mobile order is preserved.
    final mobileConfig = ref.watch(mobileDashboardConfigProvider);
    final mobileFixedModules = useState<List<MobileDashboardModuleConfig>>([
      for (final module in mobileConfig.modules)
        if (MobileDashboardModules.fixedIds.contains(module.id)) module,
    ]);
    final mobileCommunityModules = useState<List<MobileDashboardModuleConfig>>([
      for (final module in mobileConfig.modules)
        if (MobileDashboardModules.isCommunity(module.id)) module,
    ]);

    // Desktop (wide): waterfall / masonry of the same section cards
    final desktopLayouts = useState<List<String>>(
      DashboardLayout.resolveCardLayouts(
        appSettings.dashboardConfig?.horizontalLayouts,
      ),
    );

    void saveConfig() {
      final combinedMobileModules = [
        ...mobileFixedModules.value,
        ...mobileCommunityModules.value,
      ];
      final mobileCommunityOrder = [
        for (final module in mobileCommunityModules.value)
          if (module.visible) module.id,
      ];
      final config = DashboardConfig(
        // Stored field names kept for prefs compatibility:
        // verticalLayouts = mobile, horizontalLayouts = desktop.
        // The legacy mobile list only knows community cards; it is kept in
        // sync for older clients while this build reads app_mobile_dashboard_layout.
        verticalLayouts: mobileCommunityOrder,
        horizontalLayouts: desktopLayouts.value,
        showSearchBar: appSettings.dashboardConfig?.showSearchBar ?? false,
        showClockAndCountdown:
            appSettings.dashboardConfig?.showClockAndCountdown ?? true,
      );

      ref
          .read(mobileDashboardConfigProvider.notifier)
          .save(MobileDashboardConfig(modules: combinedMobileModules));
      ref.read(appSettingsProvider.notifier).setDashboardConfig(config);
      Navigator.of(context).pop();
    }

    return SheetScaffold(
      titleText: 'dashboardCustomizeTitle'.tr(),
      actions: [
        IconButton(
          key: const ValueKey('dashboard-customize-save'),
          onPressed: saveConfig,
          icon: Icon(Symbols.save),
        ),
      ],
      child: DefaultTabController(
        length: 2,
        child: Column(
          children: [
            TabBar(
              controller: tabController,
              tabs: [
                Tab(text: 'dashboardTabMobile'.tr()),
                Tab(text: 'dashboardTabDesktop'.tr()),
              ],
            ),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverFillRemaining(
                    child: TabBarView(
                      controller: tabController,
                      children: [
                        _buildMobileModuleEditor(
                          context,
                          ref,
                          mobileFixedModules,
                          mobileCommunityModules,
                        ),
                        _buildSliverLayoutEditor(
                          context,
                          ref,
                          'dashboardLayoutDesktop'.tr(),
                          desktopLayouts,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  ({IconData icon, String title, String hint}) _mobileModuleMeta(String id) {
    return switch (id) {
      MobileDashboardModules.hero => (
        icon: Symbols.rocket_launch,
        title: 'dashboardMobileHero'.tr(),
        hint: 'dashboardMobileHeroHint'.tr(),
      ),
      MobileDashboardModules.nextUp => (
        icon: Symbols.calendar_month,
        title: 'dashboardMobileNextUp'.tr(),
        hint: 'dashboardMobileNextUpHint'.tr(),
      ),
      MobileDashboardModules.miniApps => (
        icon: Symbols.apps,
        title: 'dashboardMobileMiniApps'.tr(),
        hint: 'dashboardMobileMiniAppsHint'.tr(),
      ),
      MobileDashboardModules.overview => (
        icon: Symbols.monitoring,
        title: 'dashboardMobileOverview'.tr(),
        hint: 'dashboardMobileOverviewHint'.tr(),
      ),
      MobileDashboardModules.spotlight => (
        icon: Symbols.auto_stories,
        title: 'dashboardMobileSpotlight'.tr(),
        hint: 'dashboardMobileSpotlightHint'.tr(),
      ),
      'questions' => (
        icon: Symbols.help_center,
        title: 'dashboardMobileQuestions'.tr(),
        hint: 'dashboardMobileQuestionsHint'.tr(),
      ),
      'projects' => (
        icon: Symbols.rocket_launch,
        title: 'dashboardMobileProjects'.tr(),
        hint: 'dashboardMobileProjectsHint'.tr(),
      ),
      'columns' => (
        icon: Symbols.auto_stories,
        title: 'dashboardMobileColumns'.tr(),
        hint: 'dashboardMobileColumnsHint'.tr(),
      ),
      _ => (
        icon: Symbols.emoji_events,
        title: 'dashboardMobileCompetitions'.tr(),
        hint: 'dashboardMobileCompetitionsHint'.tr(),
      ),
    };
  }

  Widget _buildMobileModuleRow({
    required BuildContext context,
    required MobileDashboardModuleConfig module,
    required int index,
    required ValueNotifier<List<MobileDashboardModuleConfig>> notifier,
  }) {
    final palette = WorkbenchPalette.of(context);
    final meta = _mobileModuleMeta(module.id);
    final warm =
        module.id == MobileDashboardModules.overview ||
        module.id == 'competitions';
    final neutral =
        module.id == MobileDashboardModules.miniApps || module.id == 'columns';
    final iconBackground = warm
        ? palette.amberSoft
        : neutral
        ? palette.soft
        : palette.accentSoft;
    final iconColor = warm
        ? (palette.isDark ? palette.gold : const Color(0xFFB37429))
        : neutral
        ? palette.muted
        : palette.accent;

    void toggle(bool visible) {
      notifier.value = [
        for (final item in notifier.value)
          if (item.id == module.id) item.copyWith(visible: visible) else item,
      ];
    }

    return Padding(
      key: ValueKey('mobile-module-${module.id}'),
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: palette.panel,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(13),
          side: BorderSide(color: palette.line),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(11, 8, 3, 8),
          child: Row(
            children: [
              Opacity(
                opacity: module.visible ? 1 : .55,
                child: Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: iconBackground,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(meta.icon, size: 17, color: iconColor),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Opacity(
                  opacity: module.visible ? 1 : .55,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        meta.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: palette.ink,
                          fontSize: 12.3,
                          fontWeight: FontWeight.w700,
                          height: 1.45,
                        ),
                      ),
                      Text(
                        meta.hint,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: palette.muted,
                          fontSize: 9.1,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 6),
              ReorderableDragStartListener(
                index: index,
                child: Padding(
                  padding: const EdgeInsets.all(5),
                  child: Icon(
                    Symbols.drag_handle,
                    size: 20,
                    color: palette.faint,
                  ),
                ),
              ),
              Transform.scale(
                scale: .8,
                child: Switch(value: module.visible, onChanged: toggle),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionLabel(BuildContext context, String title, String hint) {
    final palette = WorkbenchPalette.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 7),
      child: Row(
        children: [
          Text(
            title,
            style: TextStyle(
              color: palette.inkSoft,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: .4,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              hint,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: palette.faint, fontSize: 9),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileModuleEditor(
    BuildContext context,
    WidgetRef ref,
    ValueNotifier<List<MobileDashboardModuleConfig>> fixedModules,
    ValueNotifier<List<MobileDashboardModuleConfig>> communityModules,
  ) {
    final palette = WorkbenchPalette.of(context);

    void reorder(
      ValueNotifier<List<MobileDashboardModuleConfig>> notifier,
      int oldIndex,
      int newIndex,
    ) {
      if (newIndex > oldIndex) newIndex -= 1;
      final next = List<MobileDashboardModuleConfig>.of(notifier.value);
      final item = next.removeAt(oldIndex);
      next.insert(newIndex, item);
      notifier.value = next;
    }

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: _buildSectionLabel(
            context,
            'dashboardMobileSectionModules'.tr(),
            'dashboardMobileSectionModulesHint'.tr(),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          sliver: SliverReorderableList(
            itemCount: fixedModules.value.length,
            itemBuilder: (context, index) {
              final module = fixedModules.value[index];
              return _buildMobileModuleRow(
                context: context,
                module: module,
                index: index,
                notifier: fixedModules,
              );
            },
            onReorder: (oldIndex, newIndex) =>
                reorder(fixedModules, oldIndex, newIndex),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 3),
            child: _buildSectionLabel(
              context,
              'dashboardMobileSectionCommunity'.tr(),
              'dashboardMobileSectionCommunityHint'.tr(),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          sliver: SliverReorderableList(
            itemCount: communityModules.value.length,
            itemBuilder: (context, index) {
              final module = communityModules.value[index];
              return _buildMobileModuleRow(
                context: context,
                module: module,
                index: index,
                notifier: communityModules,
              );
            },
            onReorder: (oldIndex, newIndex) =>
                reorder(communityModules, oldIndex, newIndex),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Symbols.info, size: 12, color: palette.accent),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    'dashboardMobileFooterHint'.tr(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: palette.muted,
                      fontSize: 9,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(child: const Divider()),
        SliverToBoxAdapter(
          child: ListTile(
            dense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 24),
            leading: Icon(Symbols.restore, color: palette.accent),
            title: Text('dashboardResetToDefaults'.tr()),
            subtitle: Text('dashboardResetToDefaultsSubtitle'.tr()),
            trailing: Icon(Symbols.chevron_right, color: palette.muted),
            onTap: () async {
              final confirmed = await showConfirmAlert(
                'dashboardResetConfirmMessage'.tr(),
                'dashboardResetConfirmTitle'.tr(),
                isDanger: true,
              );
              if (confirmed) {
                ref.read(appSettingsProvider.notifier).resetDashboardConfig();
                ref.read(mobileDashboardConfigProvider.notifier).reset();
                if (context.mounted) Navigator.of(context).pop();
              }
            },
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }

  Widget _buildSliverLayoutEditor(
    BuildContext context,
    WidgetRef ref,
    String title,
    ValueNotifier<List<String>> layouts,
  ) {
    final cardMetadata = _getCardMetadata(context);
    // Same section cards for mobile and desktop (no column groups).
    final relevantCards = cardMetadata.keys.toList();

    final availableCards = relevantCards
        .where((cardId) => !layouts.value.contains(cardId))
        .toList();

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ).padding(horizontal: 24, top: 16, bottom: 8),
        ),
        // Reorderable list for cards
        SliverReorderableList(
          itemCount: layouts.value.length,
          itemBuilder: (context, index) {
            final cardId = layouts.value[index];
            final metadata =
                cardMetadata[cardId] ?? {'name': cardId, 'icon': Symbols.help};

            return ReorderableDragStartListener(
              key: ValueKey(cardId),
              index: index,
              child: Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: ListTile(
                  dense: true,
                  leading: Icon(
                    metadata['icon'] as IconData,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  contentPadding: const EdgeInsets.fromLTRB(16, 0, 8, 0),
                  title: Text(metadata['name'] as String),
                  subtitle: metadata.containsKey('description')
                      ? Text(
                          metadata['description'] as String,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                        )
                      : null,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Symbols.drag_handle,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      IconButton(
                        icon: Icon(
                          Symbols.close,
                          size: 20,
                          color: Theme.of(context).colorScheme.error,
                        ),
                        onPressed: () {
                          layouts.value = layouts.value
                              .where((id) => id != cardId)
                              .toList();
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
          onReorder: (oldIndex, newIndex) {
            if (oldIndex < newIndex) {
              newIndex -= 1;
            }
            final item = layouts.value.removeAt(oldIndex);
            layouts.value.insert(newIndex, item);
            layouts.value = List.from(layouts.value);
          },
        ),
        // Available cards to add back
        if (availableCards.isNotEmpty)
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'dashboardAvailableCards'.tr(),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: availableCards.map((cardId) {
                      final metadata =
                          cardMetadata[cardId] ??
                          {'name': cardId, 'icon': Symbols.help};
                      return ActionChip(
                        avatar: Icon(
                          metadata['icon'] as IconData,
                          size: 16,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        label: Text(metadata['name'] as String),
                        onPressed: () {
                          layouts.value = [...layouts.value, cardId];
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
        const SliverToBoxAdapter(child: Divider()),
        SliverToBoxAdapter(
          child: ListTile(
            dense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 24),
            leading: Icon(
              Symbols.restore,
              color: Theme.of(context).colorScheme.primary,
            ),
            title: Text('dashboardResetToDefaults'.tr()),
            subtitle: Text('dashboardResetToDefaultsSubtitle'.tr()),
            trailing: Icon(
              Symbols.chevron_right,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            onTap: () async {
              final confirmed = await showConfirmAlert(
                'dashboardResetConfirmMessage'.tr(),
                'dashboardResetConfirmTitle'.tr(),
                isDanger: true,
              );

              if (confirmed) {
                ref.read(appSettingsProvider.notifier).resetDashboardConfig();
                ref.read(mobileDashboardConfigProvider.notifier).reset();
                if (context.mounted) {
                  Navigator.of(context).pop();
                }
              }
            },
          ),
        ),
      ],
    );
  }
}
