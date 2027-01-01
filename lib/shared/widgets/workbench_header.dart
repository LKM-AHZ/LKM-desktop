import 'package:easy_localization/easy_localization.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/discovery/models/search_scope.dart';
import 'package:island/discovery/pods/search_pods.dart';
import 'package:island/core/theme/workbench_theme.dart';
import 'package:island/core/api/content_api.dart';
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
    this.searchScope = SearchScope.all,
    this.onSearchQuery,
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
  final SearchScope searchScope;
  final ValueChanged<String>? onSearchQuery;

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
                    if (onSearchQuery != null)
                      _ContextSearchField(
                        width: searchWidth,
                        showKeycaps: showKeycaps,
                        searchScope: searchScope,
                        onTap: onSearch,
                        onSearchQuery: onSearchQuery!,
                      )
                    else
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

class _ContextSearchField extends ConsumerStatefulWidget {
  const _ContextSearchField({
    required this.width,
    required this.showKeycaps,
    required this.searchScope,
    required this.onTap,
    required this.onSearchQuery,
  });

  final double width;
  final bool showKeycaps;
  final SearchScope searchScope;
  final VoidCallback onTap;
  final ValueChanged<String> onSearchQuery;

  @override
  ConsumerState<_ContextSearchField> createState() =>
      _ContextSearchFieldState();
}

class _ContextSearchFieldState extends ConsumerState<_ContextSearchField> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final LayerLink _link = LayerLink();
  OverlayEntry? _overlay;
  bool _open = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _removeOverlay();
    _focusNode.removeListener(_onFocusChanged);
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    if (_focusNode.hasFocus) {
      _showOverlay();
    }
  }

  void _removeOverlay() {
    _overlay?.remove();
    _overlay = null;
    _open = false;
  }

  void _showOverlay() {
    if (_open || !mounted) return;
    _open = true;
    _overlay = OverlayEntry(
      builder: (overlayContext) {
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: _closeOverlay,
              ),
            ),
            CompositedTransformFollower(
              link: _link,
              showWhenUnlinked: false,
              targetAnchor: Alignment.bottomLeft,
              followerAnchor: Alignment.topLeft,
              offset: const Offset(0, 8),
              child: _SearchSuggestionPanel(
                searchScope: widget.searchScope,
                onPick: _submit,
              ),
            ),
          ],
        );
      },
    );
    Overlay.of(context, rootOverlay: true).insert(_overlay!);
  }

  void _closeOverlay() {
    if (!_open) return;
    _removeOverlay();
    _focusNode.unfocus();
  }

  void _submit(String raw) {
    final query = raw.trim();
    if (query.isEmpty) {
      _showOverlay();
      _focusNode.requestFocus();
      return;
    }
    ref.read(searchHistoryProvider.notifier).add(query);
    _controller.value = TextEditingValue(
      text: query,
      selection: TextSelection.collapsed(offset: query.length),
    );
    _removeOverlay();
    _focusNode.unfocus();
    widget.onSearchQuery(query);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = WorkbenchPalette.of(context);
    return CompositedTransformTarget(
      link: _link,
      child: SizedBox(
        width: widget.width,
        height: 38,
        child: Material(
          color: colors.panel.withValues(alpha: .82),
          shape: StadiumBorder(
            side: BorderSide(
              color: _open ? colors.ink.withValues(alpha: .42) : colors.line,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Row(
            children: [
              const SizedBox(width: 11),
              Icon(Symbols.search, size: 17, color: colors.muted),
              const SizedBox(width: 6),
              Text(
                widget.searchScope.label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.ink,
                  fontSize: 11.8,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Container(
                width: 1,
                height: 17,
                margin: const EdgeInsets.symmetric(horizontal: 7),
                color: colors.line,
              ),
              Expanded(
                child: TextField(
                  key: const ValueKey('workbench-context-search-input'),
                  controller: _controller,
                  focusNode: _focusNode,
                  maxLines: 1,
                  textInputAction: TextInputAction.search,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.ink,
                    fontSize: 12,
                  ),
                  decoration: InputDecoration(
                    isCollapsed: true,
                    border: InputBorder.none,
                    hintText: 'workbench.commandHint'.tr(),
                    hintStyle: theme.textTheme.bodySmall?.copyWith(
                      color: colors.muted,
                      fontSize: 12,
                    ),
                  ),
                  onTap: _showOverlay,
                  onSubmitted: _submit,
                ),
              ),
              if (widget.showKeycaps) ...[
                const SizedBox(width: 6),
                const _Keycap(label: 'Ctrl'),
                const SizedBox(width: 3),
                const _Keycap(label: 'K'),
              ],
              const SizedBox(width: 8),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchSuggestionPanel extends ConsumerWidget {
  const _SearchSuggestionPanel({
    required this.searchScope,
    required this.onPick,
  });

  final SearchScope searchScope;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = WorkbenchPalette.of(context);
    final theme = Theme.of(context);
    final history = ref.watch(searchHistoryProvider);
    final hotAsync = ref.watch(searchHotTopicsProvider);

    Widget sectionTitle(String label, {Widget? trailing}) => Padding(
      padding: const EdgeInsets.fromLTRB(8, 6, 4, 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.ink,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );

    Widget hotRow(LkmContentItem item, int index) {
      return InkWell(
        key: ValueKey('context-search-hot-${item.id}'),
        borderRadius: BorderRadius.circular(10),
        onTap: () => onPick(item.title),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            children: [
              SizedBox(
                width: 28,
                child: Text(
                  (index + 1).toString().padLeft(2, '0'),
                  style: const TextStyle(
                    color: Color(0xFFAD512F),
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colors.ink,
                        fontSize: 12.2,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${_hotTypeLabel(item.contentType)} · ${item.likeCount} 赞 · ${item.commentCount} 条讨论',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: colors.muted, fontSize: 10.1),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Material(
      color: Colors.transparent,
      child: Container(
        width: 430,
        constraints: const BoxConstraints(maxHeight: 560),
        decoration: BoxDecoration(
          color: colors.panel,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colors.line),
          boxShadow: const [
            BoxShadow(
              color: Color(0x2E0F2B21),
              blurRadius: 48,
              offset: Offset(0, 18),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              sectionTitle(
                '本周热议',
                trailing: Text(
                  'TOP 5',
                  style: TextStyle(
                    color: colors.muted,
                    fontSize: 9.4,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
              ),
              hotAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(12),
                  child: Center(
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                ),
                error: (_, _) => Padding(
                  padding: const EdgeInsets.fromLTRB(8, 5, 8, 8),
                  child: Text(
                    '热议内容暂时无法加载',
                    style: TextStyle(color: colors.muted, fontSize: 11.5),
                  ),
                ),
                data: (items) {
                  final top = items.take(5).toList(growable: false);
                  if (top.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(8, 5, 8, 8),
                      child: Text(
                        '暂时没有热议内容',
                        style: TextStyle(color: colors.muted, fontSize: 11.5),
                      ),
                    );
                  }
                  return Column(
                    children: [
                      for (var i = 0; i < top.length; i++) hotRow(top[i], i),
                    ],
                  );
                },
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Divider(height: 1, color: colors.line),
              ),
              sectionTitle(
                '搜索历史',
                trailing: history.isEmpty
                    ? null
                    : TextButton(
                        onPressed: () =>
                            ref.read(searchHistoryProvider.notifier).clear(),
                        style: TextButton.styleFrom(
                          foregroundColor: colors.muted,
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          minimumSize: const Size(0, 26),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          '清空',
                          style: TextStyle(fontSize: 10.5),
                        ),
                      ),
              ),
              if (history.isEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 8, 10),
                  child: Text(
                    '暂无搜索历史',
                    style: TextStyle(color: colors.muted, fontSize: 11.5),
                  ),
                )
              else
                for (final item in history)
                  InkWell(
                    key: ValueKey('context-search-history-$item'),
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => onPick(item),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 8,
                      ),
                      child: Row(
                        children: [
                          Icon(Symbols.history, size: 14, color: colors.muted),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              item,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: colors.ink,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

String _hotTypeLabel(String contentType) => switch (contentType) {
  'discussion' => '帖子',
  'article' => '文章',
  'column_post' => '专栏',
  'blog_post' => '文章',
  'qa' => '问答',
  _ => '内容',
};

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
                      'LKM',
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
                      'SOLAR NETWORK',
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
