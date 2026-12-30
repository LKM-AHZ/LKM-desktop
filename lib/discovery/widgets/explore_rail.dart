import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/core/api/content_api.dart';
import 'package:island/discovery/pods/explore_content_pods.dart';
import 'package:island/discovery/widgets/explore_theme.dart';
import 'package:island/posts/pods/post_categories.dart';
import 'package:island/posts/screens/post_detail.dart'
    show contentBoardsProvider;
import 'package:island/route.gr.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// Desktop third column of the Explore page.
///
/// It owns its own vertical scroll controller so the rail and the feed scroll
/// independently. Every block is flat: transparent, no rounded card, no
/// shadow; only one faint hairline separates neighboring blocks. Board rows
/// intentionally have no colored glyph in front of them.
class ExploreRail extends ConsumerStatefulWidget {
  const ExploreRail({
    super.key,
    required this.items,
    required this.boardTitles,
    required this.selectedBoardIds,
    required this.selectedTags,
    required this.onToggleBoard,
    required this.onToggleTag,
    required this.onClearFilters,
    required this.onOpenItem,
  });

  final List<LkmContentItem> items;
  final Map<String, String> boardTitles;
  final Set<String> selectedBoardIds;
  final Set<String> selectedTags;
  final ValueChanged<String> onToggleBoard;
  final ValueChanged<String> onToggleTag;
  final VoidCallback onClearFilters;
  final ValueChanged<LkmContentItem> onOpenItem;

  @override
  ConsumerState<ExploreRail> createState() => _ExploreRailState();
}

class _ExploreRailState extends ConsumerState<ExploreRail> {
  final _scroll = ScrollController();
  bool _hotBoardsExpanded = true;
  bool _followedExpanded = true;
  bool _categoriesExpanded = true;
  bool _tagsExpanded = true;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final boardsAsync = ref.watch(contentBoardsProvider);
    final followedAsync = ref.watch(exploreFollowedBoardsProvider);
    final categoriesAsync = ref.watch(postCategoriesProvider);
    final popularTagsAsync = ref.watch(popularPostTagsProvider);
    final boards = boardsAsync.value ?? const <LkmBoard>[];
    final boardCount = <String, int>{};
    for (final item in widget.items) {
      final id = item.boardId;
      if (id != null) boardCount[id] = (boardCount[id] ?? 0) + 1;
    }

    final publicBoards = boards
        .where((b) => b.isPublic && b.isActive && b.parentId == null)
        .toList();
    final rankedBoards = [...publicBoards]
      ..sort((a, b) {
        final byCount = (boardCount[b.id] ?? 0).compareTo(
          boardCount[a.id] ?? 0,
        );
        if (byCount != 0) return byCount;
        return a.title.compareTo(b.title);
      });

    final tagCounts = <String, int>{};
    for (final item in widget.items) {
      for (final tag in item.tags) {
        final normalized = tag.trim();
        if (normalized.isEmpty) continue;
        tagCounts[normalized] = (tagCounts[normalized] ?? 0) + 1;
      }
    }
    final rankedTags = tagCounts.entries.toList()
      ..sort((a, b) {
        final byCount = b.value.compareTo(a.value);
        return byCount != 0 ? byCount : a.key.compareTo(b.key);
      });
    final quickTags = <String>[
      for (final entry in rankedTags.take(10)) entry.key,
      for (final selected in widget.selectedTags)
        if (!tagCounts.containsKey(selected)) selected,
    ];
    final recommendedTags = <String>[
      ...quickTags,
      for (final tag in popularTagsAsync.value?.items ?? const [])
        if (tag.slug.trim().isNotEmpty && !quickTags.contains(tag.slug))
          tag.slug,
    ].take(16).toList(growable: false);

    final weekAgo = DateTime.now().subtract(const Duration(days: 7));
    final weekly = widget.items
        .where((it) => (it.publishedAt ?? it.createdAt).isAfter(weekAgo))
        .toList();
    final hotItems = [...weekly]..sort((a, b) => _heat(b).compareTo(_heat(a)));
    final activeUsers = _activeUsers(weekly);

    return Scrollbar(
      controller: _scroll,
      thumbVisibility: false,
      child: ListView(
        controller: _scroll,
        primary: false,
        padding: const EdgeInsets.fromLTRB(2, 24, 6, 40),
        children: [
          _RailBlock(
            first: true,
            title: '热门板块',
            icon: Symbols.category,
            subtitle: '正在被讨论的学科角落',
            trailing: TextButton(
              onPressed: () => context.router.push(HubRoute()),
              style: _linkStyle,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('全部 ${publicBoards.length}'),
                  const Icon(Symbols.chevron_right, size: 14),
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AnimatedSize(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topCenter,
                  child: _hotBoardsExpanded
                      ? _HotBoards(
                          boardsAsync: boardsAsync,
                          boards: rankedBoards,
                          counts: boardCount,
                          onRetry: () => ref.invalidate(contentBoardsProvider),
                        )
                      : const SizedBox(width: double.infinity),
                ),
                _CollapseButton(
                  expanded: _hotBoardsExpanded,
                  expandedLabel: '收起板块',
                  collapsedLabel: '展开板块',
                  onTap: () =>
                      setState(() => _hotBoardsExpanded = !_hotBoardsExpanded),
                ),
              ],
            ),
          ),
          _RailDivider(),
          _RailBlock(
            title: '我关注的板块',
            icon: Symbols.category,
            subtitle: '勾选后，信息流只展示这些板块的讨论',
            trailing: _CountLabel('已选 ${widget.selectedBoardIds.length}'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AnimatedSize(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topCenter,
                  child: _followedExpanded
                      ? followedAsync.when(
                          loading: () => const _FollowSkeleton(),
                          error: (_, _) => _InlineError(
                            message: '暂时无法读取关注的板块',
                            onRetry: () =>
                                ref.invalidate(exploreFollowedBoardsProvider),
                          ),
                          data: (followed) => followed.isEmpty
                              ? const _EmptyHint(
                                  text: '还没有关注的板块。登录后可以在板块主页关注，并在这里快速勾选。',
                                )
                              : Column(
                                  children: [
                                    for (final board in followed)
                                      _FollowedBoardRow(
                                        board: board,
                                        count: boardCount[board.boardId] ?? 0,
                                        checked: widget.selectedBoardIds
                                            .contains(board.boardId),
                                        onTap: () =>
                                            widget.onToggleBoard(board.boardId),
                                      ),
                                  ],
                                ),
                        )
                      : const SizedBox(width: double.infinity),
                ),
                const _HintLine('可多选 · 与标签同时勾选时取交集'),
                _CollapseButton(
                  expanded: _followedExpanded,
                  expandedLabel: '收起板块',
                  collapsedLabel: '展开板块',
                  onTap: () =>
                      setState(() => _followedExpanded = !_followedExpanded),
                ),
              ],
            ),
          ),
          _RailDivider(),
          _RailBlock(
            title: '内容分类',
            icon: Symbols.sell,
            iconColor: ExplorePalette.violet,
            subtitle: '社区原生的帖子分类，点击查看分类内容',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AnimatedSize(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topCenter,
                  child: _categoriesExpanded
                      ? categoriesAsync.when(
                          loading: () => const _FollowSkeleton(),
                          error: (_, _) => _InlineError(
                            message: '暂时无法读取内容分类',
                            onRetry: () =>
                                ref.invalidate(postCategoriesProvider),
                          ),
                          data: (pagination) {
                            final categories = pagination.items;
                            if (categories.isEmpty) {
                              return const _EmptyHint(text: '社区还没有创建内容分类。');
                            }
                            return Column(
                              children: [
                                for (final category in categories)
                                  _CategoryRow(
                                    label: category.categoryTranslationKey.tr(),
                                    usage: category.usage,
                                    onTap: () => context.router.push(
                                      PostCategoryDetailRoute(
                                        slug: category.slug,
                                        isCategory: true,
                                      ),
                                    ),
                                  ),
                              ],
                            );
                          },
                        )
                      : const SizedBox(width: double.infinity),
                ),
                _CollapseButton(
                  expanded: _categoriesExpanded,
                  expandedLabel: '收起分类',
                  collapsedLabel: '展开分类',
                  onTap: () => setState(
                    () => _categoriesExpanded = !_categoriesExpanded,
                  ),
                ),
              ],
            ),
          ),
          _RailDivider(),
          _RailBlock(
            title: '推荐标签',
            icon: Symbols.tag,
            iconColor: ExplorePalette.violet,
            subtitle: '勾选后只看带这些标签的帖子',
            trailing: _CountLabel('已选 ${widget.selectedTags.length}'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AnimatedSize(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topCenter,
                  child: _tagsExpanded
                      ? recommendedTags.isEmpty
                            ? const _EmptyHint(text: '等到有带标签的讨论出现，这里会列出热门话题。')
                            : Padding(
                                padding: const EdgeInsets.only(
                                  top: 10,
                                  bottom: 5,
                                ),
                                child: Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: [
                                    for (final tag in recommendedTags)
                                      _QuickTagChip(
                                        label: tag,
                                        checked: widget.selectedTags.contains(
                                          tag,
                                        ),
                                        onTap: () => widget.onToggleTag(tag),
                                      ),
                                  ],
                                ),
                              )
                      : const SizedBox(width: double.infinity),
                ),
                _CollapseButton(
                  expanded: _tagsExpanded,
                  expandedLabel: '收起标签',
                  collapsedLabel: '展开标签',
                  onTap: () => setState(() => _tagsExpanded = !_tagsExpanded),
                ),
              ],
            ),
          ),
          _RailDivider(),
          _RailBlock(
            title: '本周热议',
            icon: Symbols.trending_up,
            subtitle: '大家这一周都在聊什么',
            child: _HotTopics(
              items: hotItems.take(4).toList(growable: false),
              onOpen: widget.onOpenItem,
              loading: widget.items.isEmpty,
            ),
          ),
          _RailDivider(),
          _RailBlock(
            title: '本周活跃用户',
            icon: Symbols.local_fire_department,
            iconColor: ExplorePalette.amber,
            subtitle: '这一周参与讨论最积极的伙伴',
            child: _ActiveUsers(
              users: activeUsers,
              loading: widget.items.isEmpty,
            ),
          ),
          if (widget.selectedBoardIds.isNotEmpty ||
              widget.selectedTags.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 14),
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
    final list = byAuthor.values.toList()
      ..sort((a, b) => b.score.compareTo(a.score));
    return list.take(5).toList(growable: false);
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
    required this.child,
    this.trailing,
    this.iconColor = ExplorePalette.brand600,
    this.first = false,
  });

  final String title;
  final IconData icon;
  final Color iconColor;
  final String subtitle;
  final Widget child;
  final Widget? trailing;
  final bool first;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(2, first ? 5 : 20, 2, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(icon, size: 16, color: iconColor),
                        const SizedBox(width: 6),
                        Text(
                          title,
                          style: const TextStyle(
                            color: ExplorePalette.ink,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.15,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: ExplorePalette.muted,
                        fontSize: 11,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: 8), trailing!],
            ],
          ),
          child,
        ],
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
        fontSize: 10.5,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

class _CollapseButton extends StatelessWidget {
  const _CollapseButton({
    required this.expanded,
    required this.expandedLabel,
    required this.collapsedLabel,
    required this.onTap,
  });

  final bool expanded;
  final String expandedLabel;
  final String collapsedLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: TextButton.icon(
        onPressed: onTap,
        iconAlignment: IconAlignment.end,
        icon: Icon(
          expanded ? Symbols.keyboard_arrow_up : Symbols.expand_more,
          size: 16,
        ),
        label: Text(expanded ? expandedLabel : collapsedLabel),
        style: _linkStyle,
      ),
    );
  }
}

class _HotBoards extends StatelessWidget {
  const _HotBoards({
    required this.boardsAsync,
    required this.boards,
    required this.counts,
    required this.onRetry,
  });

  final AsyncValue<List<LkmBoard>> boardsAsync;
  final List<LkmBoard> boards;
  final Map<String, int> counts;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (boardsAsync.isLoading && boards.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 11),
        child: _BoardSkeleton(showCheckbox: false),
      );
    }
    if (boardsAsync.hasError && boards.isEmpty) {
      return _InlineError(message: '暂时无法读取板块列表', onRetry: onRetry);
    }
    if (boards.isEmpty) {
      return const _EmptyHint(text: '暂时还没有公开板块。');
    }
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        children: [
          for (final board in boards.take(5))
            _HotBoardRow(
              board: board,
              count: counts[board.id] ?? 0,
              onTap: () => context.router.push(
                BoardDetailRoute(id: board.id, title: board.title),
              ),
            ),
        ],
      ),
    );
  }
}

class _HotBoardRow extends StatelessWidget {
  const _HotBoardRow({
    required this.board,
    required this.count,
    required this.onTap,
  });

  final LkmBoard board;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final description = (board.description ?? '').trim();
    final sub = description.isNotEmpty
        ? description
        : (count > 0 ? '本周已有 $count 条讨论' : '等待第一条讨论');
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    board.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: ExplorePalette.ink,
                      fontSize: 12.8,
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    sub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: ExplorePalette.muted,
                      fontSize: 10.8,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            if (count > 0) ...[
              const SizedBox(width: 8),
              Text(
                '$count 篇',
                style: const TextStyle(
                  color: ExplorePalette.brand500,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FollowedBoardRow extends StatelessWidget {
  const _FollowedBoardRow({
    required this.board,
    required this.count,
    required this.checked,
    required this.onTap,
  });

  final LkmFollowBoard board;
  final int count;
  final bool checked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: checked ? const Color(0xFFEFF6EF) : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 7),
          child: Row(
            children: [
              _CheckBox(checked: checked, color: ExplorePalette.brand),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  board.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: checked
                        ? ExplorePalette.brand
                        : const Color(0xFF3B4D43),
                    fontSize: 12.5,
                    fontWeight: checked ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
              ),
              if (count > 0)
                Text(
                  '$count 篇',
                  style: TextStyle(
                    color: checked
                        ? ExplorePalette.brand500
                        : ExplorePalette.faint,
                    fontSize: 10.3,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.label,
    required this.usage,
    required this.onTap,
  });

  final String label;
  final int usage;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: Row(
          children: [
            const Icon(Symbols.sell, size: 15, color: ExplorePalette.violet),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: ExplorePalette.ink,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (usage > 0)
              Text(
                '$usage 篇',
                style: const TextStyle(
                  color: ExplorePalette.faint,
                  fontSize: 10.3,
                  fontWeight: FontWeight.w600,
                ),
              ),
            const Icon(
              Symbols.chevron_right,
              size: 15,
              color: ExplorePalette.faint,
            ),
          ],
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
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: checked ? color : const Color(0xFFC8D5CC),
          width: 1.4,
        ),
      ),
      child: checked
          ? Icon(Symbols.check, size: size - 6, color: Colors.white)
          : null,
    );
  }
}

class _QuickTagChip extends StatelessWidget {
  const _QuickTagChip({
    required this.label,
    required this.checked,
    required this.onTap,
  });

  final String label;
  final bool checked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: checked ? const Color(0xFFF0EBF9) : const Color(0xFFFAF9FC),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(9),
        side: BorderSide(
          color: checked ? const Color(0xFFC9BAE6) : const Color(0xFFE8E3F2),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(7, 6, 9, 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _CheckBox(
                checked: checked,
                color: ExplorePalette.violet,
                size: 15,
              ),
              const SizedBox(width: 4),
              Text(
                '#$label',
                style: TextStyle(
                  color: checked
                      ? const Color(0xFF59428F)
                      : const Color(0xFF615873),
                  fontSize: 11.2,
                  fontWeight: checked ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HotTopics extends StatelessWidget {
  const _HotTopics({
    required this.items,
    required this.onOpen,
    required this.loading,
  });

  final List<LkmContentItem> items;
  final ValueChanged<LkmContentItem> onOpen;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Padding(
        padding: EdgeInsets.only(top: 11),
        child: _TopicSkeleton(),
      );
    }
    if (items.isEmpty) {
      return const _EmptyHint(text: '本周还没有讨论，来发起第一个话题吧。');
    }
    const ranks = [Color(0xFFD28A2F), Color(0xFF7D9AA8), Color(0xFFB3805A)];
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++)
            InkWell(
              onTap: () => onOpen(items[i]),
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 22,
                      child: Text(
                        '${i + 1}'.padLeft(2, '0'),
                        style: TextStyle(
                          color: i < ranks.length
                              ? ranks[i]
                              : const Color(0xFFA5AFA9),
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          height: 1.45,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            items[i].title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF2C3E34),
                              fontSize: 12.3,
                              fontWeight: FontWeight.w600,
                              height: 1.55,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${items[i].likeCount} 赞 · ${items[i].commentCount} 条讨论',
                            style: const TextStyle(
                              color: ExplorePalette.faint,
                              fontSize: 10.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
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

class _ActiveUsers extends StatelessWidget {
  const _ActiveUsers({required this.users, required this.loading});

  final List<_ActiveUserStat> users;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Padding(
        padding: EdgeInsets.only(top: 12),
        child: _UserSkeleton(),
      );
    }
    if (users.isEmpty) {
      return const _EmptyHint(text: '本周还没有活跃用户数据。');
    }
    return Padding(
      padding: const EdgeInsets.only(top: 9),
      child: Column(
        children: [
          for (var i = 0; i < users.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 7),
              child: Row(
                children: [
                  SizedBox(
                    width: 20,
                    child: Text(
                      '${i + 1}'.padLeft(2, '0'),
                      style: const TextStyle(
                        color: ExplorePalette.faint,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: ExplorePalette.avatarFor(users[i].name),
                    ),
                    child: Text(
                      users[i].name.characters.first,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          users[i].name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: ExplorePalette.ink,
                            fontSize: 12.4,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${users[i].posts} 篇讨论 · ${users[i].interactions} 次互动',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: ExplorePalette.muted,
                            fontSize: 10.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _HintLine extends StatelessWidget {
  const _HintLine(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 6, 4, 2),
    child: Row(
      children: [
        const Icon(Symbols.info, size: 12, color: ExplorePalette.faint),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: ExplorePalette.faint,
              fontSize: 10,
              height: 1.5,
            ),
          ),
        ),
      ],
    ),
  );
}

class _EmptyHint extends StatelessWidget {
  const _EmptyHint({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 12, 4, 6),
    child: Text(
      text,
      style: const TextStyle(
        color: ExplorePalette.muted,
        fontSize: 11.5,
        height: 1.65,
      ),
    ),
  );
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
    child: Row(
      children: [
        Expanded(
          child: Text(
            message,
            style: const TextStyle(color: ExplorePalette.muted, fontSize: 11.5),
          ),
        ),
        TextButton(
          onPressed: onRetry,
          style: _linkStyle,
          child: Text('retry'.tr()),
        ),
      ],
    ),
  );
}

class _Bone extends StatelessWidget {
  const _Bone({required this.width, required this.height, this.radius = 6});
  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: const Color(0xFFE3EAE1),
      borderRadius: BorderRadius.circular(radius),
    ),
  );
}

class _BoardSkeleton extends StatelessWidget {
  const _BoardSkeleton({required this.showCheckbox});
  final bool showCheckbox;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var i = 0; i < 5; i++)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 7),
          child: Row(
            children: [
              if (showCheckbox) ...[
                const _Bone(width: 18, height: 18, radius: 6),
                const SizedBox(width: 9),
              ],
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Bone(width: 90, height: 10, radius: 5),
                    SizedBox(height: 7),
                    _Bone(width: 150, height: 7, radius: 4),
                  ],
                ),
              ),
              const _Bone(width: 30, height: 8, radius: 4),
            ],
          ),
        ),
    ],
  );
}

class _FollowSkeleton extends StatelessWidget {
  const _FollowSkeleton();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Column(
      children: [
        for (var i = 0; i < 4; i++)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: Row(
              children: [
                _Bone(width: 18, height: 18, radius: 6),
                SizedBox(width: 9),
                _Bone(width: 110, height: 10, radius: 5),
                Spacer(),
                _Bone(width: 30, height: 8, radius: 4),
              ],
            ),
          ),
      ],
    ),
  );
}

class _TopicSkeleton extends StatelessWidget {
  const _TopicSkeleton();

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var i = 0; i < 4; i++)
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4, vertical: 9),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Bone(width: 18, height: 10, radius: 4),
              SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Bone(width: 190, height: 10, radius: 5),
                    SizedBox(height: 8),
                    _Bone(width: 90, height: 7, radius: 4),
                  ],
                ),
              ),
            ],
          ),
        ),
    ],
  );
}

class _UserSkeleton extends StatelessWidget {
  const _UserSkeleton();

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var i = 0; i < 4; i++)
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Row(
            children: [
              _Bone(width: 18, height: 10, radius: 4),
              SizedBox(width: 10),
              _Bone(width: 28, height: 28, radius: 14),
              SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Bone(width: 72, height: 10, radius: 5),
                    SizedBox(height: 7),
                    _Bone(width: 130, height: 7, radius: 4),
                  ],
                ),
              ),
            ],
          ),
        ),
    ],
  );
}
