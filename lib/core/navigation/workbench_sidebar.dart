import 'package:easy_localization/easy_localization.dart';
import 'package:island/core/navigation/tab_destinations.dart';
import 'package:island/core/theme/workbench_theme.dart';
import 'package:island/shared/widgets/content/cloud_files.dart';
import 'package:island/shared/widgets/workbench_header.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// The desktop workbench navigation.
///
/// The V2 layout groups destinations into 工作台 and 创造 in an expanded rail.
/// Existing tab destinations still drive selection; projects and columns are
/// direct entries into the hub because they live inside that route rather than
/// being root tabs of their own.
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
    this.handle,
    this.signedIn = false,
    this.unreadChatCount = 0,
    this.online = true,
    this.onOpenProjects,
    this.onOpenColumns,
    this.onSettings,
    this.onAppearance,
    this.onWorkspaceTap,
  });

  static const collapsedWidth = 80.0;
  static const expandedWidth = 228.0;

  final bool expanded;
  final List<TabDestination> destinations;
  final int? selectedIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onAccount;
  final VoidCallback? onToggle;
  final String? avatarUrl, displayName, handle;
  final bool signedIn;
  final int unreadChatCount;
  final bool online;
  final VoidCallback? onOpenProjects;
  final VoidCallback? onOpenColumns;
  final VoidCallback? onSettings;
  final VoidCallback? onAppearance;
  final VoidCallback? onWorkspaceTap;

  @override
  Widget build(BuildContext context) {
    final palette = WorkbenchPalette.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final compactHeight = constraints.maxHeight < 650;
        final activeId =
            selectedIndex != null &&
                selectedIndex! >= 0 &&
                selectedIndex! < destinations.length
            ? destinations[selectedIndex!].id
            : null;
        final byId = {
          for (final destination in destinations) destination.id: destination,
        };

        final entries = <_SidebarEntry>[
          if (byId['dashboard'] != null)
            _entryFor(byId['dashboard']!, activeId),
          if (byId['explore'] != null) _entryFor(byId['explore']!, activeId),
          if (byId['search'] != null) _entryFor(byId['search']!, activeId),
          if (byId['chat'] != null)
            _entryFor(
              byId['chat']!,
              activeId,
              badge: unreadChatCount > 0 ? '$unreadChatCount' : null,
            ),
          if (byId['library'] != null) _entryFor(byId['library']!, activeId),
        ];
        final createEntries = <_SidebarEntry>[
          if (onOpenProjects != null)
            _SidebarEntry(
              id: 'projects',
              label: 'home.projects'.tr(),
              icon: Symbols.folder_open,
              selected: false,
              onTap: onOpenProjects!,
            ),
          if (onOpenColumns != null)
            _SidebarEntry(
              id: 'columns',
              label: 'home.columns'.tr(),
              icon: Symbols.auto_stories,
              selected: false,
              onTap: onOpenColumns!,
            ),
          if (byId['mini-apps'] != null)
            _entryFor(byId['mini-apps']!, activeId),
          if (byId['creators'] != null) _entryFor(byId['creators']!, activeId),
        ];

        return Material(
          color: palette.rail,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: BorderDirectional(
                end: BorderSide(color: palette.line.withValues(alpha: .75)),
              ),
            ),
            child: Column(
              children: [
                WorkbenchBrand(expanded: expanded),
                if (expanded && !compactHeight)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 4),
                    child: _WorkspaceSwitch(onTap: onWorkspaceTap),
                  ),
                Expanded(
                  child: expanded
                      ? ListView(
                          padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
                          children: [
                            _GroupLabel('workbench.groupWorkbench'.tr()),
                            for (final entry in entries) _NavItem(entry: entry),
                            if (createEntries.isNotEmpty) ...[
                              _GroupLabel('workbench.groupCreate'.tr()),
                              for (final entry in createEntries)
                                _NavItem(entry: entry),
                            ],
                          ],
                        )
                      : _CollapsedNav(entries: [...entries, ...createEntries]),
                ),
                expanded
                    ? _ExpandedFooter(
                        palette: palette,
                        compactHeight: compactHeight,
                        onToggle: onToggle,
                        onSettings: onSettings,
                        onAppearance: onAppearance ?? onSettings,
                        onAccount: onAccount,
                        online: online,
                        signedIn: signedIn,
                        displayName: displayName,
                        handle: handle,
                        avatarUrl: avatarUrl,
                      )
                    : _CollapsedFooter(
                        onToggle: onToggle,
                        onAccount: onAccount,
                        displayName: displayName,
                        avatarUrl: avatarUrl,
                      ),
              ],
            ),
          ),
        );
      },
    );
  }

  _SidebarEntry _entryFor(
    TabDestination destination,
    String? activeId, {
    String? badge,
  }) {
    final selected = activeId == destination.id;
    return _SidebarEntry(
      id: destination.id,
      label: destination.label,
      icon: destination.navigationIcon,
      selected: selected,
      onTap: () => onSelect(destinations.indexOf(destination)),
      badge: badge,
    );
  }
}

class _SidebarEntry {
  const _SidebarEntry({
    required this.id,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.badge,
  });

  final String id;
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  final String? badge;
}

class _WorkspaceSwitch extends StatelessWidget {
  const _WorkspaceSwitch({required this.onTap});
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = WorkbenchPalette.of(context);
    return Material(
      color: palette.panel,
      borderRadius: BorderRadius.circular(11),
      child: InkWell(
        key: const ValueKey('workbench-workspace-switch'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: Container(
          height: 37,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            border: Border.all(color: palette.line),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: palette.accentSoft,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Icon(Symbols.layers, size: 15, color: palette.accent),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'workbench.workspace'.tr(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: palette.ink,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
              ),
              Icon(Symbols.expand_more, size: 18, color: palette.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _GroupLabel extends StatelessWidget {
  const _GroupLabel(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = WorkbenchPalette.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 13, 10, 5),
      child: Text(
        label,
        style: TextStyle(
          color: palette.faint,
          fontSize: 10,
          height: 1.4,
          letterSpacing: .5,
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.entry});

  final _SidebarEntry entry;

  @override
  Widget build(BuildContext context) {
    final palette = WorkbenchPalette.of(context);
    final selected = entry.selected;
    final foreground = selected ? WorkbenchPalette.mint : palette.muted;
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          height: 36,
          decoration: BoxDecoration(
            color: selected ? WorkbenchPalette.hero : Colors.transparent,
            gradient: selected
                ? const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF183C31), Color(0xFF112D24)],
                  )
                : null,
            borderRadius: BorderRadius.circular(10),
          ),
          child: InkWell(
            key: ValueKey('workbench-nav-${entry.id}'),
            onTap: entry.onTap,
            hoverColor: palette.accent.withValues(alpha: .08),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                children: [
                  Icon(entry.icon, size: 19, color: foreground),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      entry.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: selected
                            ? WorkbenchPalette.heroText
                            : palette.inkSoft,
                        fontSize: 12.5,
                        height: 1.2,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                  if (entry.badge != null)
                    Container(
                      constraints: const BoxConstraints(minWidth: 18),
                      height: 18,
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: palette.accentSoft,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        entry.badge!,
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontWeight: FontWeight.w700,
                          fontSize: 10,
                          height: 1,
                          color: palette.isDark
                              ? palette.ink
                              : const Color(0xFF0A756D),
                        ),
                      ),
                    ),
                  if (selected) ...[
                    const SizedBox(width: 8),
                    Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: palette.gold,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: palette.gold.withValues(alpha: .22),
                            blurRadius: 0,
                            spreadRadius: 3,
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CollapsedNav extends StatelessWidget {
  const _CollapsedNav({required this.entries});
  final List<_SidebarEntry> entries;

  @override
  Widget build(BuildContext context) {
    final palette = WorkbenchPalette.of(context);
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 4),
      children: [
        for (final entry in entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 3),
            child: Center(
              child: Tooltip(
                message: entry.label,
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                  clipBehavior: Clip.antiAlias,
                  child: Ink(
                    width: 46,
                    height: 44,
                    decoration: BoxDecoration(
                      color: entry.selected
                          ? WorkbenchPalette.hero
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: InkWell(
                      key: ValueKey('workbench-nav-${entry.id}'),
                      onTap: entry.onTap,
                      child: Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.center,
                        children: [
                          Icon(
                            entry.icon,
                            size: 22,
                            color: entry.selected
                                ? WorkbenchPalette.mint
                                : palette.muted,
                          ),
                          if (entry.badge != null)
                            Positioned(
                              right: 5,
                              top: 5,
                              child: Container(
                                width: 15,
                                height: 15,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: palette.accentSoft,
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Text(
                                  entry.badge!,
                                  style: TextStyle(
                                    fontFamily: 'Nunito',
                                    fontWeight: FontWeight.w700,
                                    fontSize: 8,
                                    height: 1,
                                    color: palette.accent,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ExpandedFooter extends StatelessWidget {
  const _ExpandedFooter({
    required this.palette,
    required this.compactHeight,
    required this.onToggle,
    required this.onSettings,
    required this.onAppearance,
    required this.onAccount,
    required this.online,
    required this.signedIn,
    required this.displayName,
    required this.handle,
    required this.avatarUrl,
  });

  final WorkbenchPalette palette;
  final bool compactHeight;
  final VoidCallback? onToggle;
  final VoidCallback? onSettings;
  final VoidCallback? onAppearance;
  final VoidCallback onAccount;
  final bool online;
  final bool signedIn;
  final String? displayName, handle, avatarUrl;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (onToggle != null)
            _SideFooterLink(
              key: const Key('workbench-sidebar-toggle'),
              icon: Symbols.menu_open,
              label: 'workbench.collapseSidebar'.tr(),
              onTap: onToggle!,
            ),
          if (!compactHeight) ...[
            _SideFooterLink(
              icon: Symbols.light_mode,
              label: 'workbench.appearance'.tr(),
              onTap: onAppearance,
            ),
            _SideFooterLink(
              icon: Symbols.settings,
              label: 'settings'.tr(),
              onTap: onSettings,
              trailing: 'Ctrl ,',
            ),
            const SizedBox(height: 8),
            _NetworkMini(online: online),
          ],
          _ProfileRow(
            signedIn: signedIn,
            displayName: displayName,
            handle: handle,
            avatarUrl: avatarUrl,
            onTap: onAccount,
          ),
        ],
      ),
    );
  }
}

class _SideFooterLink extends StatelessWidget {
  const _SideFooterLink({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final palette = WorkbenchPalette.of(context);
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(9),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 33,
          child: Row(
            children: [
              const SizedBox(width: 10),
              Icon(icon, size: 18, color: palette.muted),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: palette.inkSoft,
                    fontSize: 12,
                    height: 1.2,
                  ),
                ),
              ),
              if (trailing != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: palette.panel,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: palette.line),
                  ),
                  child: Text(
                    trailing!,
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontWeight: FontWeight.w700,
                      fontSize: 9.5,
                      height: 1.55,
                      color: palette.muted,
                    ),
                  ),
                ),
              const SizedBox(width: 2),
            ],
          ),
        ),
      ),
    );
  }
}

class _NetworkMini extends StatelessWidget {
  const _NetworkMini({required this.online});
  final bool online;

  @override
  Widget build(BuildContext context) {
    final palette = WorkbenchPalette.of(context);
    final statusColor = online
        ? (palette.isDark ? palette.accent : const Color(0xFF2EB88D))
        : palette.gold;
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.fromLTRB(10, 9, 10, 10),
      decoration: BoxDecoration(
        color: palette.panel.withValues(alpha: .72),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.line.withValues(alpha: .82)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  color: statusColor,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: statusColor.withValues(alpha: .2),
                      spreadRadius: 2.5,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  online
                      ? 'workbench.networkOnline'.tr()
                      : 'workbench.networkOffline'.tr(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: palette.inkSoft,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                ),
              ),
              Text(
                online ? 'LIVE' : 'OFF',
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontWeight: FontWeight.w700,
                  fontSize: 9,
                  letterSpacing: .6,
                  color: palette.muted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              Icon(Symbols.lock, size: 12, color: palette.faint),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  'workbench.e2eeAvailable'.tr(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: palette.muted,
                    fontSize: 9.8,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({
    required this.signedIn,
    required this.displayName,
    required this.handle,
    required this.avatarUrl,
    required this.onTap,
  });

  final bool signedIn;
  final String? displayName, handle, avatarUrl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = WorkbenchPalette.of(context);
    final name = displayName?.trim().isNotEmpty == true
        ? displayName!
        : signedIn
        ? 'account'.tr()
        : 'workbench.guest'.tr();
    final subtitle = signedIn
        ? '@${handle ?? ''}'
        : 'workbench.guestBrowse'.tr();
    final avatar = avatarUrl != null && signedIn
        ? ProfilePictureWidget(
            imageUrl: avatarUrl,
            fallbackName: displayName ?? 'Phientist',
            radius: 16,
          )
        : Container(
            width: 35,
            height: 35,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: signedIn
                  ? const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF286A58), Color(0xFF143E32)],
                    )
                  : null,
              color: signedIn
                  ? null
                  : palette.isDark
                  ? palette.accentSoft
                  : const Color(0xFFD9EBEE),
            ),
            child: Text(
              signedIn ? name.substring(0, 1) : 'LK',
              style: TextStyle(
                fontFamily: 'Nunito',
                fontWeight: FontWeight.w700,
                fontSize: signedIn ? 13 : 11,
                letterSpacing: signedIn ? 0 : .4,
                color: signedIn
                    ? const Color(0xFFF2FAF6)
                    : palette.isDark
                    ? palette.accent
                    : const Color(0xFF23616A),
              ),
            ),
          );

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: const Key('workbench-sidebar-account'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(2, 3, 1, 3),
          child: Row(
            children: [
              avatar,
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: palette.ink,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        color: palette.muted,
                        fontSize: 9.5,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '···',
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontWeight: FontWeight.w700,
                  letterSpacing: .5,
                  color: palette.faint,
                  fontSize: 11,
                ),
              ),
              const SizedBox(width: 2),
            ],
          ),
        ),
      ),
    );
  }
}

class _CollapsedFooter extends StatelessWidget {
  const _CollapsedFooter({
    required this.onToggle,
    required this.onAccount,
    required this.displayName,
    required this.avatarUrl,
  });

  final VoidCallback? onToggle;
  final VoidCallback onAccount;
  final String? displayName, avatarUrl;

  @override
  Widget build(BuildContext context) {
    final palette = WorkbenchPalette.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (onToggle != null)
            Tooltip(
              message: 'workbench.expandSidebar'.tr(),
              child: IconButton(
                key: const Key('workbench-sidebar-toggle'),
                onPressed: onToggle,
                icon: Icon(Symbols.menu_open, size: 20, color: palette.muted),
              ),
            ),
          const SizedBox(height: 4),
          Tooltip(
            message: displayName ?? 'account'.tr(),
            child: InkWell(
              key: const Key('workbench-sidebar-account'),
              onTap: onAccount,
              borderRadius: BorderRadius.circular(20),
              child: avatarUrl != null
                  ? ProfilePictureWidget(
                      imageUrl: avatarUrl,
                      fallbackName: displayName ?? 'Phientist',
                      radius: 16,
                    )
                  : CircleAvatar(
                      radius: 17,
                      backgroundColor: palette.accentSoft,
                      child: Icon(
                        Symbols.account_circle,
                        size: 24,
                        color: palette.accent,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
