import 'package:easy_localization/easy_localization.dart';
import 'package:island/core/theme/workbench_theme.dart';
import 'package:island/shared/widgets/create_content_menu.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// The desktop workbench's shared top bar.
///
/// The dashboard redesign introduced the command-search entry point, sync
/// status, notification bell and create action. Other wide pages reuse the
/// same chrome so switching tabs never brings back the old header.
class WorkbenchHeader extends StatelessWidget {
  const WorkbenchHeader({
    super.key,
    required this.title,
    required this.onSearch,
    required this.onAccount,
    required this.onSettings,
    this.onCreate,
    this.onCreateKind,
    this.onNotifications,
    this.avatarUrl,
    this.fallbackName,
    this.signedIn = false,
    this.unreadNotifications = 0,
  });

  final String title;
  final String? avatarUrl;
  final String? fallbackName;
  final VoidCallback onSearch;
  final VoidCallback onAccount;
  final VoidCallback onSettings;
  final VoidCallback? onCreate;
  final ValueChanged<CreateContentKind>? onCreateKind;
  final VoidCallback? onNotifications;
  final bool signedIn;
  final int unreadNotifications;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = WorkbenchPalette.of(context);

    return Material(
      color: colors.canvas,
      child: SizedBox(
        height: 68,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final showSync = width >= 1320;
            final searchWidth = width >= 1340
                ? 364.0
                : width >= 1080
                ? 300.0
                : width >= 840
                ? 230.0
                : 0.0;
            final showKeycaps = searchWidth >= 300;
            final horizontal = width >= 1340 ? 36.0 : 28.0;
            final syncTime = DateFormat('HH:mm').format(DateTime.now());

            return Padding(
              padding: EdgeInsets.symmetric(horizontal: horizontal),
              child: Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            'workbench.groupWorkbench'.tr(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.muted,
                              fontSize: 12.5,
                              letterSpacing: .01,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            '/',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.faint,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                        Flexible(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.ink,
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (showSync) ...[
                    Icon(Symbols.cloud_done, size: 17, color: colors.muted),
                    const SizedBox(width: 5),
                    Text(
                      'workbench.syncedAt'.tr(args: [syncTime]),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.muted,
                        fontSize: 11.5,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(width: 18),
                  ],
                  if (searchWidth > 0) ...[
                    _CommandSearchButton(
                      width: searchWidth,
                      showKeycaps: showKeycaps,
                      onTap: onSearch,
                    ),
                    const SizedBox(width: 9),
                  ],
                  _TopBarIconButton(
                    key: const ValueKey('workbench-notifications-button'),
                    icon: Symbols.notifications,
                    tooltip: 'notifications'.tr(),
                    onTap: onNotifications ?? onAccount,
                    showDot: signedIn && unreadNotifications > 0,
                  ),
                  const SizedBox(width: 8),
                  _CreateButton(onTap: onCreate, onCreateKind: onCreateKind),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _CommandSearchButton extends StatelessWidget {
  const _CommandSearchButton({
    required this.width,
    required this.showKeycaps,
    required this.onTap,
  });

  final double width;
  final bool showKeycaps;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = WorkbenchPalette.of(context);
    return SizedBox(
      width: width,
      height: 38,
      child: Material(
        color: colors.panel.withValues(alpha: .8),
        shape: StadiumBorder(side: BorderSide(color: colors.line)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: const ValueKey('workbench-search-button'),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: 12,
              end: showKeycaps ? 8 : 12,
            ),
            child: Row(
              children: [
                Icon(Symbols.search, size: 18, color: colors.muted),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'workbench.commandHint'.tr(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.muted,
                      fontSize: 12,
                    ),
                  ),
                ),
                if (showKeycaps) ...[
                  _Keycap(label: 'Ctrl'),
                  const SizedBox(width: 4),
                  _Keycap(label: 'K'),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Keycap extends StatelessWidget {
  const _Keycap({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = WorkbenchPalette.of(context);
    return Container(
      height: 21,
      constraints: const BoxConstraints(minWidth: 25),
      padding: const EdgeInsets.symmetric(horizontal: 6),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.soft,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: colors.line),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Nunito',
          fontWeight: FontWeight.w700,
          fontSize: 10,
          height: 1,
          color: colors.muted,
        ),
      ),
    );
  }
}

class _TopBarIconButton extends StatelessWidget {
  const _TopBarIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.showDot = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    final colors = WorkbenchPalette.of(context);
    final button = SizedBox(
      width: 36,
      height: 36,
      child: IconButton(
        onPressed: onTap,
        tooltip: tooltip,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(width: 36, height: 36),
        style: IconButton.styleFrom(
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        iconSize: 21,
        color: colors.inkSoft,
        icon: Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(icon, size: 21, color: colors.inkSoft),
            if (showDot)
              Positioned(
                right: -2,
                top: 0,
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: colors.gold,
                    shape: BoxShape.circle,
                    border: Border.all(color: colors.canvas, width: 1.2),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    return button;
  }
}

class _CreateButton extends StatefulWidget {
  const _CreateButton({required this.onTap, this.onCreateKind});
  final VoidCallback? onTap;
  final ValueChanged<CreateContentKind>? onCreateKind;

  @override
  State<_CreateButton> createState() => _CreateButtonState();
}

class _CreateButtonState extends State<_CreateButton> {
  final _anchorKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = WorkbenchPalette.of(context);
    return Material(
      color: Colors.transparent,
      child: Ink(
        key: _anchorKey,
        height: 38,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors.isDark
                ? [colors.accent.withValues(alpha: .88), colors.accent]
                : const [Color(0xFF173D31), Color(0xFF102C23)],
          ),
          borderRadius: BorderRadius.circular(11),
        ),
        child: InkWell(
          key: const ValueKey('workbench-create-button'),
          onTap: () async {
            if (widget.onCreateKind == null) {
              widget.onTap?.call();
              return;
            }
            final kind = await showCreateContentMenu(
              context: context,
              anchorKey: _anchorKey,
            );
            if (kind != null) widget.onCreateKind?.call(kind);
          },
          borderRadius: BorderRadius.circular(11),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 10, end: 13),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Symbols.add,
                  size: 18,
                  color: colors.isDark
                      ? WorkbenchPalette.hero
                      : WorkbenchPalette.mint,
                ),
                const SizedBox(width: 4),
                Text(
                  'workbench.create'.tr(),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.isDark
                        ? WorkbenchPalette.hero
                        : const Color(0xFFF6FBF8),
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class WorkbenchBrand extends StatelessWidget {
  const WorkbenchBrand({super.key, required this.expanded});
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = WorkbenchPalette.of(context);
    return SizedBox(
      width: expanded ? 228 : 80,
      height: 84,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: expanded ? 20 : 22),
        child: Row(
          children: [
            Container(
              width: 43,
              height: 43,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF183B30), Color(0xFF102B23)],
                ),
                borderRadius: BorderRadius.circular(13),
                boxShadow: [
                  BoxShadow(
                    color: WorkbenchPalette.hero.withValues(alpha: .24),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Icon(
                Symbols.wb_sunny,
                size: 25,
                color: WorkbenchPalette.mint,
              ),
            ),
            if (expanded) ...[
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Phientist',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: palette.ink,
                        fontFamily: 'Nunito',
                        fontWeight: FontWeight.w700,
                        fontSize: 20,
                        letterSpacing: .5,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Phientist Community',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontFamily: 'Nunito',
                        fontWeight: FontWeight.w700,
                        fontSize: 6.6,
                        letterSpacing: 1.55,
                        height: 1.25,
                        color: palette.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
