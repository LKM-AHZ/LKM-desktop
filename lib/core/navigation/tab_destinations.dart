import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/accounts/pods/account_pod.dart';
import 'package:island/chat/pods/chat_summary.dart';
import 'package:island/core/config.dart';
import 'package:island/core/theme.dart';
import 'package:island/shared/widgets/content/cloud_files.dart';
import 'package:island/notifications/pods/notification.dart';
import 'package:island/shared/widgets/layouts/sheet_scaffold.dart';
import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A root tab the shell can place in the rail, the bottom bar or the drawer.
class TabDestination {
  final String id;
  final int routeIndex;
  final String routePath;
  final String label;
  final IconData navigationIcon;
  final Widget Function(bool selected) iconBuilder;

  const TabDestination({
    required this.id,
    required this.routeIndex,
    required this.routePath,
    required this.label,
    required this.navigationIcon,
    required this.iconBuilder,
  });
}

/// Every root tab, in default navigation order.
/// Route indices follow the shell stack and stay independent of visual order.
///
/// Labels and badge counts are resolved when the shell builds, so this is a
/// getter rather than a const list.
List<TabDestination> get allTabDestinations => [
  TabDestination(
    id: 'dashboard',
    routeIndex: 0,
    routePath: '/',
    label: 'dashboard'.tr(),
    navigationIcon: Symbols.dashboard_rounded,
    iconBuilder: (selected) =>
        Icon(Symbols.dashboard_rounded, fill: selected ? 1 : null),
  ),
  TabDestination(
    id: 'explore',
    routeIndex: 1,
    routePath: '/explore',
    label: 'explore'.tr(),
    navigationIcon: Symbols.explore_rounded,
    iconBuilder: (selected) =>
        Icon(Symbols.explore_rounded, fill: selected ? 1 : null),
  ),
  TabDestination(
    id: 'search',
    routeIndex: 2,
    routePath: '/search',
    label: 'search'.tr(),
    navigationIcon: Symbols.search,
    iconBuilder: (selected) => Icon(Symbols.search, fill: selected ? 1 : null),
  ),
  TabDestination(
    id: 'chat',
    routeIndex: 3,
    routePath: '/chat',
    label: 'chat'.tr(),
    navigationIcon: Symbols.forum_rounded,
    iconBuilder: (_) => Consumer(
      builder: (context, ref, _) {
        final chatUnreadCount = ref.watch(chatUnreadCountProvider);
        return Badge.count(
          count: chatUnreadCount.value ?? 0,
          isLabelVisible: (chatUnreadCount.value ?? 0) > 0,
          child: const Icon(Symbols.forum_rounded),
        );
      },
    ),
  ),
  TabDestination(
    id: 'library',
    routeIndex: 6,
    routePath: '/library/files',
    label: 'library.title'.tr(),
    navigationIcon: Symbols.folder_open_rounded,
    iconBuilder: (selected) =>
        Icon(Symbols.folder_open_rounded, fill: selected ? 1 : null),
  ),
  TabDestination(
    id: 'mini-apps',
    routeIndex: 7,
    routePath: '/mini-apps',
    label: 'miniApps.title'.tr(),
    navigationIcon: Symbols.apps_rounded,
    iconBuilder: (selected) =>
        Icon(Symbols.apps_rounded, fill: selected ? 1 : null),
  ),
  TabDestination(
    id: 'creators',
    routeIndex: 5,
    routePath: '/creators',
    label: 'creatorHub'.tr(),
    navigationIcon: Symbols.design_services_rounded,
    iconBuilder: (selected) =>
        Icon(Symbols.design_services_rounded, fill: selected ? 1 : null),
  ),
  TabDestination(
    id: 'account',
    routeIndex: 4,
    routePath: '/account',
    label: 'account'.tr(),
    navigationIcon: Symbols.account_circle_rounded,
    iconBuilder: (_) => Consumer(
      builder: (context, ref, _) {
        final notificationUnreadCount = ref.watch(
          notificationUnreadCountProvider,
        );
        final userInfo = ref.watch(userInfoProvider);
        return Badge.count(
          count: notificationUnreadCount.value ?? 0,
          isLabelVisible: (notificationUnreadCount.value ?? 0) > 0,
          child: userInfo.value != null
              ? ProfilePictureWidget(
                  file: userInfo.value!.profile.picture,
                  fallbackName: userInfo.value!.nick,
                  radius: 12,
                )
              : const Icon(Symbols.account_circle_rounded),
        );
      },
    ),
  ),
];

/// The reachable destinations: a disabled dashboard is not one.
List<TabDestination> reachableTabDestinations(bool dashboardEnabled) =>
    allTabDestinations
        .where((d) => dashboardEnabled || d.id != 'dashboard')
        .toList();

const kDefaultBottomNavIds = ['dashboard', 'explore', 'chat', 'account'];

const _kBottomNavLayoutsKey = 'app_bottom_nav_layouts';
const _kRailNavLayoutsKey = 'app_rail_nav_layouts';

/// The shell's persisted per-bar destination layouts.
final navCustomizationProvider =
    NotifierProvider<NavCustomizationNotifier, NavCustomizationState>(
      NavCustomizationNotifier.new,
    );

class NavCustomizationState {
  final List<String> bottomIds;
  final List<String> railIds;
  final bool hasBottomOverride;
  final bool hasRailOverride;

  const NavCustomizationState({
    required this.bottomIds,
    required this.railIds,
    required this.hasBottomOverride,
    required this.hasRailOverride,
  });
}

class NavCustomizationNotifier extends Notifier<NavCustomizationState> {
  late SharedPreferences _prefs;

  @override
  NavCustomizationState build() {
    _prefs = ref.watch(sharedPreferencesProvider);
    return NavCustomizationState(
      bottomIds: _loadIds(_prefs.getString(_kBottomNavLayoutsKey)),
      railIds: _loadIds(_prefs.getString(_kRailNavLayoutsKey)),
      hasBottomOverride: _prefs.containsKey(_kBottomNavLayoutsKey),
      hasRailOverride: _prefs.containsKey(_kRailNavLayoutsKey),
    );
  }

  static List<String> _loadIds(String? raw) {
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.whereType<String>().toList();
      }
    } catch (_) {
      // Ignore malformed persisted values.
    }
    return const [];
  }

  void setLayouts({
    required List<String> bottomIds,
    required List<String> railIds,
  }) {
    _prefs.setString(_kBottomNavLayoutsKey, jsonEncode(bottomIds));
    _prefs.setString(_kRailNavLayoutsKey, jsonEncode(railIds));
    state = NavCustomizationState(
      bottomIds: bottomIds,
      railIds: railIds,
      hasBottomOverride: true,
      hasRailOverride: true,
    );
  }

  void restoreDefaults() {
    _prefs.remove(_kBottomNavLayoutsKey);
    _prefs.remove(_kRailNavLayoutsKey);
    state = const NavCustomizationState(
      bottomIds: [],
      railIds: [],
      hasBottomOverride: false,
      hasRailOverride: false,
    );
  }
}

/// Picks which destinations the bottom bar and the rail carry, and in what
/// order. Reached from Settings → Navigation; the navigation surfaces
/// themselves never offer it.
class NavigationCustomizationSheet extends StatefulWidget {
  const NavigationCustomizationSheet({super.key});

  @override
  State<NavigationCustomizationSheet> createState() =>
      _NavigationCustomizationSheetState();
}

class _NavigationCustomizationSheetState
    extends State<NavigationCustomizationSheet> {
  late List<String> _bottomIds;
  late List<String> _railIds;
  late final List<TabDestination> _allDestinations;
  late final bool _hasBottomOverride;
  late final bool _hasRailOverride;

  @override
  void initState() {
    super.initState();
    final container = ProviderScope.containerOf(context, listen: false);
    final dashboardEnabled = container.read(
      appSettingsProvider.select((settings) => settings.dashboardEnabled),
    );
    final customization = container.read(navCustomizationProvider);
    _allDestinations = reachableTabDestinations(dashboardEnabled);
    _hasBottomOverride = customization.hasBottomOverride;
    _hasRailOverride = customization.hasRailOverride;

    final allIds = _allDestinations.map((e) => e.id).toList();
    // Defaults are sanitized too: a disabled dashboard is not a destination.
    _bottomIds =
        (_hasBottomOverride ? customization.bottomIds : kDefaultBottomNavIds)
            .where(allIds.contains)
            .toSet()
            .toList();

    final sanitizedRail = customization.railIds
        .where(allIds.contains)
        .toSet()
        .toList();
    _railIds = _hasRailOverride ? sanitizedRail : allIds;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final notifier = ProviderScope.containerOf(
      context,
      listen: false,
    ).read(navCustomizationProvider.notifier);

    return Material(
      color: colors.surfaceContainerLow,
      borderRadius: SolRadius.sheetRadius,
      clipBehavior: Clip.antiAlias,
      child: SheetScaffold(
        heightFactor: 0.9,
        titleText: 'customizeNavigation'.tr(),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                key: const ValueKey('navigation-editor-scroll'),
                padding: const EdgeInsets.all(SolSpace.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'navigationEditor.hint'.tr(),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: SolSpace.lg),
                    _NavigationLayoutSection(
                      id: 'bottom',
                      title: 'bottomNavigation'.tr(),
                      icon: Symbols.bottom_navigation,
                      destinations: _allDestinations,
                      selectedIds: _bottomIds,
                      onChanged: (ids) => setState(() => _bottomIds = ids),
                    ),
                    const SizedBox(height: SolSpace.lg),
                    _NavigationLayoutSection(
                      id: 'rail',
                      title: 'railNavigation'.tr(),
                      icon: Symbols.side_navigation,
                      destinations: _allDestinations,
                      selectedIds: _railIds,
                      onChanged: (ids) => setState(() => _railIds = ids),
                    ),
                  ],
                ),
              ),
            ),
            DecoratedBox(
              key: const ValueKey('navigation-editor-footer'),
              decoration: BoxDecoration(
                color: colors.surfaceContainerLow,
                border: Border(
                  top: BorderSide(
                    color: colors.outlineVariant.withValues(alpha: 0.5),
                  ),
                ),
              ),
              child: SafeArea(
                top: false,
                minimum: const EdgeInsets.all(SolSpace.lg),
                child: Row(
                  children: [
                    Expanded(
                      child: TextButton.icon(
                        onPressed: () {
                          notifier.restoreDefaults();
                          Navigator.of(context).pop();
                        },
                        icon: const Icon(Symbols.refresh_rounded, size: 20),
                        label: Text(
                          'restoreDefaults'.tr(),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    const SizedBox(width: SolSpace.sm),
                    Expanded(
                      child: FilledButton.icon(
                        key: const ValueKey('navigation-editor-save'),
                        onPressed: () {
                          notifier.setLayouts(
                            bottomIds: _bottomIds,
                            railIds: _railIds,
                          );
                          Navigator.of(context).pop();
                        },
                        icon: const Icon(Symbols.check_rounded, size: 20),
                        label: Text('save'.tr()),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavigationLayoutSection extends StatelessWidget {
  const _NavigationLayoutSection({
    required this.id,
    required this.title,
    required this.icon,
    required this.destinations,
    required this.selectedIds,
    required this.onChanged,
  });

  final String id;
  final String title;
  final IconData icon;
  final List<TabDestination> destinations;
  final List<String> selectedIds;
  final ValueChanged<List<String>> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final byId = {
      for (final destination in destinations) destination.id: destination,
    };
    final available = destinations
        .where((destination) => !selectedIds.contains(destination.id))
        .toList();
    return Material(
      color: colors.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: SolRadius.cardRadius,
        side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.5)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(SolSpace.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(SolSpace.sm),
                  decoration: BoxDecoration(
                    color: colors.secondaryContainer,
                    borderRadius: const BorderRadius.all(
                      Radius.circular(SolRadius.sm),
                    ),
                  ),
                  child: Icon(
                    icon,
                    size: 20,
                    color: colors.onSecondaryContainer,
                  ),
                ),
                const SizedBox(width: SolSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'navigationEditor.selectedCount'.tr(
                          namedArgs: {'count': '${selectedIds.length}'},
                        ),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: SolSpace.md),
            if (selectedIds.isEmpty)
              Padding(
                padding: const EdgeInsets.all(SolSpace.md),
                child: Text(
                  'navigationEditor.empty'.tr(),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              )
            else
              ReorderableListView.builder(
                shrinkWrap: true,
                primary: false,
                physics: const NeverScrollableScrollPhysics(),
                buildDefaultDragHandles: false,
                itemCount: selectedIds.length,
                onReorder: (oldIndex, newIndex) {
                  final ids = [...selectedIds];
                  if (newIndex > oldIndex) newIndex -= 1;
                  ids.insert(newIndex, ids.removeAt(oldIndex));
                  onChanged(ids);
                },
                itemBuilder: (context, index) {
                  final destination = byId[selectedIds[index]]!;
                  return Padding(
                    key: ValueKey('${id}_${destination.id}'),
                    padding: const EdgeInsets.only(bottom: SolSpace.xs),
                    child: Material(
                      color: colors.surfaceContainerLow,
                      borderRadius: SolRadius.menuRadius,
                      child: ListTile(
                        contentPadding: const EdgeInsets.only(
                          left: SolSpace.md,
                          right: SolSpace.xs,
                        ),
                        minLeadingWidth: 24,
                        horizontalTitleGap: SolSpace.sm,
                        leading: Icon(
                          destination.navigationIcon,
                          size: 22,
                          color: colors.onSurfaceVariant,
                        ),
                        title: Text(
                          destination.label,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium,
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              key: ValueKey('hide_${id}_${destination.id}'),
                              tooltip: 'navigationEditor.hide'.tr(
                                namedArgs: {'page': destination.label},
                              ),
                              onPressed: () => onChanged(
                                [...selectedIds]..remove(destination.id),
                              ),
                              icon: const Icon(
                                Symbols.remove_circle_outline_rounded,
                                size: 20,
                              ),
                            ),
                            ReorderableDragStartListener(
                              key: ValueKey('drag_${id}_${destination.id}'),
                              index: index,
                              child: MouseRegion(
                                cursor: SystemMouseCursors.grab,
                                child: Tooltip(
                                  message: 'navigationEditor.reorder'.tr(),
                                  child: const SizedBox.square(
                                    dimension: SolSpace.control,
                                    child: Icon(
                                      Symbols.drag_handle_rounded,
                                      size: 22,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            if (available.isNotEmpty) ...[
              const SizedBox(height: SolSpace.sm),
              Text(
                'navigationEditor.available'.tr(),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: SolSpace.sm),
              Wrap(
                spacing: SolSpace.sm,
                runSpacing: SolSpace.sm,
                children: [
                  for (final destination in available)
                    ActionChip(
                      key: ValueKey('add_${id}_${destination.id}'),
                      avatar: const Icon(Symbols.add_rounded, size: 18),
                      label: Text(destination.label),
                      onPressed: () =>
                          onChanged([...selectedIds, destination.id]),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
