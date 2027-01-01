import 'package:flutter/gestures.dart';
import 'package:island/core/api/content_api.dart';
import 'package:island/discovery/models/explore_taxonomy.dart';
import 'package:island/discovery/widgets/explore_theme.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// Desktop fifth column of the Explore page (V9).
///
/// Exactly five flat, independently scrolling blocks:
/// 热门分类 / 我关注的分类 / 推荐标签 / 本周热议 / 本周活跃成员.
/// Collapsed blocks show the first four rows; expanded blocks show up to ten
/// rows inside their own scroll area. When a module reaches its boundary the
/// wheel continues on the rail, and scrolling over a title or divider moves the
/// rail directly. There are no card shadows or elevated surfaces.
class ExploreRail extends StatefulWidget {
  const ExploreRail({
    super.key,
    required this.items,
    required this.boardTitles,
    required this.selectedCategoryIds,
    required this.followedCategoryIds,
    required this.selectedTags,
    required this.enabledCommonTags,
    required this.enabledSecondaryTags,
    required this.enabledTopicTags,
    required this.customCommonTags,
    required this.onToggleCategory,
    required this.onToggleTag,
    required this.onFollowCategory,
    required this.onClearFilters,
    required this.onOpenItem,
    required this.onOpenTaxonomy,
    this.onCollapse,
  });

  final List<LkmContentItem> items;
  final Map<String, String> boardTitles;
  final Set<String> selectedCategoryIds;
  final Set<String> followedCategoryIds;
  final Set<String> selectedTags;
  final Set<String> enabledCommonTags;
  final Set<String> enabledSecondaryTags;
  final Set<String> enabledTopicTags;
  final Set<String> customCommonTags;
  final ValueChanged<String> onToggleCategory;
  final ValueChanged<String> onToggleTag;
  final ValueChanged<String> onFollowCategory;
  final VoidCallback onClearFilters;
  final ValueChanged<LkmContentItem> onOpenItem;
  final ValueChanged<ExploreTaxonomyTab> onOpenTaxonomy;

  /// 收纳整个右侧栏；为空时不显示收纳按钮。
  final VoidCallback? onCollapse;

  @override
  State<ExploreRail> createState() => _ExploreRailState();
}

class _ExploreRailState extends State<ExploreRail> {
  final _scroll = ScrollController();

  // V9: every module starts collapsed and shows the first four rows.
  final Map<String, bool> _expanded = {
    'hot': false,
    'followed': false,
    'tags': false,
    'weekly': false,
    'members': false,
  };

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _toggle(String key) {
    setState(() => _expanded[key] = !(_expanded[key] ?? false));
  }

  Future<void> _showFollowMenu(
    BuildContext context,
    ExploreCategory category,
    bool followed,
  ) async {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;
    final overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox?;
    if (overlay == null) return;
    final position = RelativeRect.fromRect(
      Rect.fromPoints(
        box.localToGlobal(Offset.zero, ancestor: overlay),
        box.localToGlobal(box.size.bottomRight(Offset.zero), ancestor: overlay),
      ),
      Offset.zero & overlay.size,
    );
    final action = await showMenu<String>(
      context: context,
      position: position,
      elevation: 0,
      items: [
        PopupMenuItem<String>(
          value: followed ? 'unfollow' : 'follow',
          height: 34,
          child: Row(
            children: [
              Icon(
                followed ? Symbols.star_outline : Symbols.star,
                size: 15,
                color: ExplorePalette.brand600,
              ),
              const SizedBox(width: 8),
              Text(followed ? '取消关注' : '添加到我的关注'),
            ],
          ),
        ),
      ],
    );
    if (action != null) widget.onFollowCategory(category.id);
  }

  @override
  Widget build(BuildContext context) {
    final taxonomy = exploreTaxonomy;
    final followed = [
      for (final id in widget.followedCategoryIds)
        if (taxonomy.byId[id] != null) taxonomy.byId[id]!,
    ];
    final hot = taxonomy.railHotCategories;
    final tagGroups = taxonomy.recommendedTagGroups(
      selectedCategoryIds: widget.selectedCategoryIds,
      enabledCommon: widget.enabledCommonTags,
      enabledSecondary: widget.enabledSecondaryTags,
      enabledTopics: widget.enabledTopicTags,
      customCommonTags: widget.customCommonTags,
    );

    final weekAgo = DateTime.now().subtract(const Duration(days: 7));
    final weekly = widget.items
        .where((it) => (it.publishedAt ?? it.createdAt).isAfter(weekAgo))
        .toList();
    final hotItems = [...weekly]..sort((a, b) => _heat(b).compareTo(_heat(a)));
    final activeUsers = _activeUsers(weekly);

    Widget limit<T>(String key, List<T> values) {
      final take = _expanded[key] == true ? 10 : 4;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [for (final value in values.take(take)) value as Widget],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.onCollapse != null)
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(right: 2),
              child: IconButton(
                tooltip: '收纳侧栏',
                onPressed: widget.onCollapse,
                icon: const Icon(Symbols.right_panel_close, size: 18),
                color: ExplorePalette.muted,
                visualDensity: VisualDensity.compact,
              ),
            ),
          ),
        Expanded(
          child: ScrollConfiguration(
            // V7: the rail's outer list never paints a second, right-side scrollbar.
            behavior: ScrollConfiguration.of(
              context,
            ).copyWith(scrollbars: false),
            child: ListView(
              controller: _scroll,
              primary: false,
              padding: const EdgeInsets.fromLTRB(2, 18, 2, 40),
              children: [
                _RailBlock(
                  title: '热门分类',
                  icon: Symbols.grid_view,
                  subtitle: '近 7 天讨论数排序 · 点击直接筛选',
                  expanded: _expanded['hot'] ?? false,
                  onToggle: () => _toggle('hot'),
                  trailing: _AllLink(
                    onTap: () =>
                        widget.onOpenTaxonomy(ExploreTaxonomyTab.categories),
                  ),
                  child: _RailScroller(
                    outer: _scroll,
                    expanded: _expanded['hot'] ?? false,
                    maxHeight: 224,
                    child: limit<Widget>('hot', [
                      for (final category in hot)
                        _CategoryRow(
                          key: ValueKey('rail-hot-${category.id}'),
                          category: category,
                          checked: widget.selectedCategoryIds.contains(
                            category.id,
                          ),
                          meta: category.hotCount > 0
                              ? '${category.hotCount} 条讨论'
                              : '等待讨论',
                          onTap: () => widget.onToggleCategory(category.id),
                          onSecondaryTap: (rowContext) => _showFollowMenu(
                            rowContext,
                            category,
                            widget.followedCategoryIds.contains(category.id),
                          ),
                        ),
                    ]),
                  ),
                ),
                const _RailDivider(),
                _RailBlock(
                  title: '我关注的分类',
                  icon: Symbols.star,
                  subtitle: '勾选后，信息流只展示这些分类',
                  trailing: _CountLabel(
                    '已选 ${widget.selectedCategoryIds.length}',
                  ),
                  expanded: _expanded['followed'] ?? false,
                  onToggle: () => _toggle('followed'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _RailScroller(
                        outer: _scroll,
                        expanded: _expanded['followed'] ?? false,
                        maxHeight: 224,
                        child: followed.isEmpty
                            ? const _EmptyHint(
                                text:
                                    '还没有关注的分类。在「热门分类」里右键任意分类「添加到我的关注」，或点「全部」去全部分类里勾选。',
                              )
                            : limit<Widget>('followed', [
                                for (final category in followed)
                                  _CategoryRow(
                                    key: ValueKey(
                                      'rail-followed-${category.id}',
                                    ),
                                    category: category,
                                    checked: widget.selectedCategoryIds
                                        .contains(category.id),
                                    meta: category.groupKey == 'discipline'
                                        ? category.parent
                                        : category.groupName,
                                    onTap: () =>
                                        widget.onToggleCategory(category.id),
                                    onSecondaryTap: (rowContext) =>
                                        _showFollowMenu(
                                          rowContext,
                                          category,
                                          true,
                                        ),
                                  ),
                              ]),
                      ),
                      const _HintLine('点击筛选，再点取消 · 右键可取消关注'),
                    ],
                  ),
                ),
                const _RailDivider(),
                _RailBlock(
                  title: '推荐标签',
                  icon: Symbols.sell,
                  iconColor: ExplorePalette.violet,
                  subtitle: '随所选分类变化 · 与分类取交集',
                  trailing: _CountLabel('已选 ${widget.selectedTags.length}'),
                  expanded: _expanded['tags'] ?? false,
                  onToggle: () => _toggle('tags'),
                  child: _RailScroller(
                    outer: _scroll,
                    expanded: _expanded['tags'] ?? false,
                    maxHeight: 258,
                    child: tagGroups.isEmpty
                        ? const _EmptyHint(
                            text: '推荐标签为空：到「全部标签」里勾选想在推荐标签中展示的标签，或在常用预设旁点「添加」。',
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (final group in tagGroups)
                                _TagGroupView(
                                  group: group,
                                  limit: _expanded['tags'] == true ? 10 : 4,
                                  selectedTags: widget.selectedTags,
                                  onToggleTag: widget.onToggleTag,
                                ),
                            ],
                          ),
                  ),
                ),
                const _RailDivider(),
                _RailBlock(
                  title: '本周热议',
                  icon: Symbols.trending_up,
                  subtitle: '大家这一周都在聊什么',
                  expanded: _expanded['weekly'] ?? false,
                  onToggle: () => _toggle('weekly'),
                  child: _RailScroller(
                    outer: _scroll,
                    expanded: _expanded['weekly'] ?? false,
                    maxHeight: 256,
                    child: hotItems.isEmpty
                        ? const _EmptyHint(text: '本周还没有讨论，来发起第一个话题吧。')
                        : limit<Widget>('weekly', [
                            for (var i = 0; i < hotItems.length; i++)
                              _HotTopicRow(
                                item: hotItems[i],
                                rank: i + 1,
                                onTap: () => widget.onOpenItem(hotItems[i]),
                              ),
                          ]),
                  ),
                ),
                const _RailDivider(),
                _RailBlock(
                  title: '本周活跃成员',
                  icon: Symbols.local_fire_department,
                  subtitle: '综合发帖、回复与获赞',
                  expanded: _expanded['members'] ?? false,
                  onToggle: () => _toggle('members'),
                  child: _RailScroller(
                    outer: _scroll,
                    expanded: _expanded['members'] ?? false,
                    maxHeight: 242,
                    child: activeUsers.isEmpty
                        ? const _EmptyHint(text: '本周还没有活跃成员数据。')
                        : limit<Widget>('members', [
                            for (var i = 0; i < activeUsers.length; i++)
                              _ActiveMemberRow(
                                user: activeUsers[i],
                                rank: i + 1,
                              ),
                          ]),
                  ),
                ),
                if (widget.selectedCategoryIds.isNotEmpty ||
                    widget.selectedTags.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 6, bottom: 4),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: widget.onClearFilters,
                        style: _linkStyle,
                        child: const Text('清除全部筛选'),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  static double _heat(LkmContentItem item) =>
      item.likeCount * 2 + item.commentCount * 3 + item.viewCount * 0.02;

  static List<_ActiveUserStat> _activeUsers(List<LkmContentItem> items) {
    final byAuthor = <String, _ActiveUserStat>{};
    for (final item in items) {
      final name = item.authorName.trim();
      if (name.isEmpty) continue;
      final key = item.authorId ?? name;
      final current = byAuthor[key] ?? _ActiveUserStat(name: name);
      current.posts += 1;
      current.interactions += item.likeCount + item.commentCount;
      current.score += _heat(item);
      byAuthor[key] = current;
    }
    return byAuthor.values.toList()..sort((a, b) => b.score.compareTo(a.score));
  }
}

final _linkStyle = TextButton.styleFrom(
  foregroundColor: ExplorePalette.brand600,
  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
  minimumSize: const Size(0, 26),
  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
  textStyle: const TextStyle(fontSize: 11.2, fontWeight: FontWeight.w700),
);

class _RailBlock extends StatelessWidget {
  const _RailBlock({
    required this.title,
    required this.icon,
    required this.subtitle,
    required this.expanded,
    required this.onToggle,
    required this.child,
    this.trailing,
    this.iconColor = ExplorePalette.brand600,
  });

  final String title;
  final IconData icon;
  final Color iconColor;
  final String subtitle;
  final bool expanded;
  final VoidCallback onToggle;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 4, 2, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(icon, size: 16, color: iconColor),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: ExplorePalette.ink,
                        fontSize: 13.6,
                        fontWeight: FontWeight.w800,
                        height: 1.25,
                        letterSpacing: -0.15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: ExplorePalette.muted,
                        fontSize: 10.1,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ?trailing,
                  _RailFoldButton(expanded: expanded, onTap: onToggle),
                ],
              ),
            ],
          ),
          const SizedBox(height: 4),
          child,
        ],
      ),
    );
  }
}

class _RailFoldButton extends StatelessWidget {
  const _RailFoldButton({required this.expanded, required this.onTap});

  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: ExplorePalette.faint,
        padding: const EdgeInsets.only(left: 5, right: 3),
        minimumSize: const Size(0, 22),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        textStyle: const TextStyle(fontSize: 10.3, fontWeight: FontWeight.w700),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(expanded ? '收起' : '展开'),
          const SizedBox(width: 1),
          Icon(
            expanded ? Symbols.keyboard_arrow_up : Symbols.keyboard_arrow_down,
            size: 14,
          ),
        ],
      ),
    );
  }
}

class _AllLink extends StatelessWidget {
  const _AllLink({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: _linkStyle,
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [Text('全部'), Icon(Symbols.chevron_right, size: 13)],
      ),
    );
  }
}

class _RailDivider extends StatelessWidget {
  const _RailDivider();

  @override
  Widget build(BuildContext context) =>
      Container(height: 1, color: ExplorePalette.line);
}

class _CountLabel extends StatelessWidget {
  const _CountLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 2),
    child: Text(
      text,
      style: const TextStyle(
        color: ExplorePalette.faint,
        fontSize: 10.3,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

/// A module's private scroll view. It is bounded only while expanded; at the
/// top/bottom boundary the wheel delta is forwarded to the rail's controller,
/// and because the module lives inside the rail's list, a wheel event over its
/// header or the divider scrolls the rail normally.
class _RailScroller extends StatefulWidget {
  const _RailScroller({
    required this.outer,
    required this.expanded,
    required this.maxHeight,
    required this.child,
  });

  final ScrollController outer;
  final bool expanded;
  final double maxHeight;
  final Widget child;

  @override
  State<_RailScroller> createState() => _RailScrollerState();
}

class _RailScrollerState extends State<_RailScroller> {
  final _inner = ScrollController();

  @override
  void dispose() {
    _inner.dispose();
    super.dispose();
  }

  void _onPointerSignal(PointerSignalEvent event) {
    if (!widget.expanded || event is! PointerScrollEvent) return;
    if (!_inner.hasClients || !widget.outer.hasClients) return;
    final position = _inner.position;
    final delta = event.scrollDelta.dy;
    final atTop = position.pixels <= position.minScrollExtent + 0.5;
    final atBottom = position.pixels >= position.maxScrollExtent - 0.5;
    if ((delta > 0 && atBottom) || (delta < 0 && atTop)) {
      final outer = widget.outer.position;
      widget.outer.jumpTo(
        (outer.pixels + delta).clamp(
          outer.minScrollExtent,
          outer.maxScrollExtent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.expanded) return widget.child;
    return Listener(
      onPointerSignal: _onPointerSignal,
      child: SizedBox(
        height: widget.maxHeight,
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Scrollbar(
            controller: _inner,
            thumbVisibility: false,
            thickness: 5,
            radius: const Radius.circular(99),
            child: ScrollConfiguration(
              // Our explicit Scrollbar below lives on the module's left edge;
              // suppress the platform's automatic right-edge twin.
              behavior: ScrollConfiguration.of(
                context,
              ).copyWith(scrollbars: false),
              child: ListView(
                controller: _inner,
                primary: false,
                padding: const EdgeInsets.only(left: 7),
                physics: const ClampingScrollPhysics(),
                children: [
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: widget.child,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    super.key,
    required this.category,
    required this.checked,
    required this.meta,
    required this.onTap,
    required this.onSecondaryTap,
  });

  final ExploreCategory category;
  final bool checked;
  final String meta;
  final VoidCallback onTap;
  final ValueChanged<BuildContext> onSecondaryTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        onSecondaryTap: () => onSecondaryTap(context),
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          height: 31,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              children: [
                _CheckBox(
                  checked: checked,
                  color: ExplorePalette.brand,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    category.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: checked
                          ? ExplorePalette.brand
                          : const Color(0xFF31443A),
                      fontSize: 12.2,
                      fontWeight: checked ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  meta,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: ExplorePalette.faint,
                    fontSize: 9.7,
                    fontWeight: FontWeight.w600,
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

class _CheckBox extends StatelessWidget {
  const _CheckBox({required this.checked, required this.color, this.size = 18});

  final bool checked;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: checked ? color : Colors.white,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(
          color: checked ? color : const Color(0xFFC8D5CC),
          width: 1.4,
        ),
      ),
      child: checked
          ? Icon(Symbols.check, size: size - 5, color: Colors.white)
          : null,
    );
  }
}

class _TagGroupView extends StatelessWidget {
  const _TagGroupView({
    required this.group,
    required this.limit,
    required this.selectedTags,
    required this.onToggleTag,
  });

  final ExploreTagGroup group;
  final int limit;
  final Set<String> selectedTags;
  final ValueChanged<String> onToggleTag;

  @override
  Widget build(BuildContext context) {
    final warm = group.kind == ExploreTagKind.hot;
    return Padding(
      padding: EdgeInsets.only(top: group == group ? 4 : 0, bottom: 3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(5, 2, 5, 2),
            child: Text(
              group.label,
              style: TextStyle(
                color: warm ? const Color(0xFF93482F) : ExplorePalette.muted,
                fontSize: 10.3,
                fontWeight: warm ? FontWeight.w800 : FontWeight.w700,
              ),
            ),
          ),
          Wrap(
            spacing: 3,
            runSpacing: 1,
            children: [
              for (final tag in group.tags.take(limit))
                _FlatTagChip(
                  label: tag,
                  warm: warm,
                  checked: selectedTags.contains(tag),
                  onTap: () => onToggleTag(tag),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FlatTagChip extends StatelessWidget {
  const _FlatTagChip({
    required this.label,
    required this.warm,
    required this.checked,
    required this.onTap,
  });

  final String label;
  final bool warm;
  final bool checked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final checkColor = warm ? const Color(0xFFC8664B) : const Color(0xFF3F5549);
    final textColor = warm
        ? (checked ? const Color(0xFF93452D) : const Color(0xFF985036))
        : (checked ? const Color(0xFF1D2E25) : const Color(0xFF3A4D42));
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          height: 25,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _CheckBox(checked: checked, color: checkColor, size: 14),
                const SizedBox(width: 4),
                Text(
                  '#$label',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 11,
                    fontWeight: checked ? FontWeight.w700 : FontWeight.w600,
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

class _HotTopicRow extends StatelessWidget {
  const _HotTopicRow({
    required this.item,
    required this.rank,
    required this.onTap,
  });

  final LkmContentItem item;
  final int rank;
  final VoidCallback onTap;

  static const _ranks = [
    Color(0xFFD28A2F),
    Color(0xFF7D9AA8),
    Color(0xFFB3805A),
  ];

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 20,
                child: Text(
                  '$rank'.padLeft(2, '0'),
                  style: TextStyle(
                    color: rank <= _ranks.length
                        ? _ranks[rank - 1]
                        : const Color(0xFFA5AFA9),
                    fontSize: 11.6,
                    fontWeight: FontWeight.w800,
                    height: 1.5,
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
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF2C3E34),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        height: 1.46,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${item.likeCount} 赞 · ${item.commentCount} 条讨论',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: ExplorePalette.faint,
                        fontSize: 9.7,
                        height: 1.34,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActiveUserStat {
  _ActiveUserStat({required this.name});
  final String name;
  int posts = 0;
  int interactions = 0;
  double score = 0;
}

class _ActiveMemberRow extends StatelessWidget {
  const _ActiveMemberRow({required this.user, required this.rank});

  final _ActiveUserStat user;
  final int rank;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: SizedBox(
        height: 43,
        child: Row(
          children: [
            Container(
              width: 29,
              height: 29,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ExplorePalette.avatarFor(user.name),
              ),
              child: Text(
                user.name.characters.first,
                style: const TextStyle(
                  color: Color(0xFFF8FCF8),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          user.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: ExplorePalette.ink2,
                            fontSize: 12.2,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        rank.toString().padLeft(2, '0'),
                        style: const TextStyle(
                          color: ExplorePalette.faint,
                          fontSize: 9.2,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${user.posts} 篇讨论 · ${user.interactions} 次互动',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: ExplorePalette.muted,
                      fontSize: 9.9,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${user.score.round()}',
                  style: const TextStyle(
                    color: Color(0xFF3C5146),
                    fontSize: 11.2,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Text(
                  '本周热度',
                  style: TextStyle(color: ExplorePalette.faint, fontSize: 9),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HintLine extends StatelessWidget {
  const _HintLine(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 3, 4, 0),
    child: Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        color: ExplorePalette.faint,
        fontSize: 9.5,
        height: 1.3,
      ),
    ),
  );
}

class _EmptyHint extends StatelessWidget {
  const _EmptyHint({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 8, 4, 4),
    child: Text(
      text,
      style: const TextStyle(
        color: ExplorePalette.faint,
        fontSize: 10.5,
        height: 1.6,
      ),
    ),
  );
}
