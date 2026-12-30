import 'dart:math' as math;

import 'package:island/discovery/models/explore_taxonomy.dart';
import 'package:island/discovery/widgets/explore_theme.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

Future<void> showExploreTaxonomyDialog(
  BuildContext context, {
  required ExploreTaxonomyTab initialTab,
  required Set<String> followedCategoryIds,
  required Set<String> enabledCommonTags,
  required Set<String> enabledSecondaryTags,
  required Set<String> enabledTopicTags,
  required Set<String> customCommonTags,
  required ValueChanged<String> onToggleFollow,
  required void Function(String group, String tag) onTogglePreference,
  required ValueChanged<String> onAddCustomCommon,
}) {
  return showDialog<void>(
    context: context,
    useRootNavigator: true,
    barrierColor: const Color(0x99101C16),
    builder: (_) => ExploreTaxonomyDialog(
      initialTab: initialTab,
      followedCategoryIds: followedCategoryIds,
      enabledCommonTags: enabledCommonTags,
      enabledSecondaryTags: enabledSecondaryTags,
      enabledTopicTags: enabledTopicTags,
      customCommonTags: customCommonTags,
      onToggleFollow: onToggleFollow,
      onTogglePreference: onTogglePreference,
      onAddCustomCommon: onAddCustomCommon,
    ),
  );
}

/// Full-screen style taxonomy dialog: 「全部分类 / 全部标签」.
/// Categories selected here become followed categories; tag squares here only
/// decide whether a tag is offered in the Explore recommendation pool.
class ExploreTaxonomyDialog extends StatefulWidget {
  const ExploreTaxonomyDialog({
    super.key,
    required this.initialTab,
    required this.followedCategoryIds,
    required this.enabledCommonTags,
    required this.enabledSecondaryTags,
    required this.enabledTopicTags,
    required this.customCommonTags,
    required this.onToggleFollow,
    required this.onTogglePreference,
    required this.onAddCustomCommon,
  });

  final ExploreTaxonomyTab initialTab;
  final Set<String> followedCategoryIds;
  final Set<String> enabledCommonTags;
  final Set<String> enabledSecondaryTags;
  final Set<String> enabledTopicTags;
  final Set<String> customCommonTags;
  final ValueChanged<String> onToggleFollow;
  final void Function(String group, String tag) onTogglePreference;
  final ValueChanged<String> onAddCustomCommon;

  @override
  State<ExploreTaxonomyDialog> createState() => _ExploreTaxonomyDialogState();
}

class _ExploreTaxonomyDialogState extends State<ExploreTaxonomyDialog> {
  late ExploreTaxonomyTab _tab = widget.initialTab;
  late final Set<String> _followed = {...widget.followedCategoryIds};
  late final Set<String> _common = {...widget.enabledCommonTags};
  late final Set<String> _secondary = {...widget.enabledSecondaryTags};
  late final Set<String> _topics = {...widget.enabledTopicTags};
  late final Set<String> _custom = {...widget.customCommonTags};
  final Set<String> _openCategoryGroups = {'pinned'};
  final Set<String> _openTagGroups = {'common'};

  void _toggleFollow(String id) {
    setState(() {
      if (!_followed.add(id)) _followed.remove(id);
    });
    widget.onToggleFollow(id);
  }

  void _toggleGroup(ExploreCategoryGroup group) {
    final ids = [for (final category in group.categories) category.id];
    final previous = {..._followed};
    final allFollowed = ids.every(_followed.contains);
    setState(() {
      if (allFollowed) {
        _followed.removeAll(ids);
      } else {
        _followed.addAll(ids);
      }
    });
    for (final id in ids) {
      if (previous.contains(id) != _followed.contains(id)) {
        // Keep the parent's selected/followed state aligned one id at a time.
        widget.onToggleFollow(id);
      }
    }
  }

  void _togglePreference(String group, String tag) {
    setState(() {
      final target = group == 'common'
          ? _common
          : group == 'secondary'
          ? _secondary
          : _topics;
      if (!target.add(tag)) target.remove(tag);
    });
    widget.onTogglePreference(group, tag);
  }

  void _addCustom(String tag) {
    setState(() {
      _custom.add(tag);
      _common.add(tag);
    });
    widget.onAddCustomCommon(tag);
  }

  Future<void> _openPicker() async {
    await showDialog<void>(
      context: context,
      builder: (_) =>
          _CommunityTagPicker(initialAdded: {..._custom}, onAdd: _addCustom),
    );
  }

  @override
  Widget build(BuildContext context) {
    final taxonomy = exploreTaxonomy;
    final screen = MediaQuery.sizeOf(context);
    final allTagCount = {
      ...taxonomy.commonTags,
      ..._custom,
      ...taxonomy.allSecondaryTags,
      ...taxonomy.allTopicTags,
    }.length;

    return Dialog(
      elevation: 0,
      backgroundColor: const Color(0xFFFBFCF8),
      surfaceTintColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(
        horizontal: screen.width < 700 ? 12 : 36,
        vertical: screen.height < 700 ? 18 : 44,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: Color(0xFFDCE5DC)),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 1080,
          maxHeight: math.min(820, screen.height * .9),
        ),
        child: SizedBox(
          width: 1040,
          height: math.min(820, screen.height * .9),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 16, 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '全部分类 / 全部标签',
                            style: TextStyle(
                              color: ExplorePalette.ink,
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            '勾选分类即关注，会出现在探索页「我关注的分类」；勾选父级会同时勾选它下面的所有分类。',
                            style: TextStyle(
                              color: ExplorePalette.muted,
                              fontSize: 11.5,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: '关闭',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Symbols.close, size: 20),
                      color: ExplorePalette.muted,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    _TaxonomyTabButton(
                      key: const ValueKey('taxonomy-categories-tab'),
                      icon: Symbols.grid_view,
                      label: '全部分类',
                      count: taxonomy.all.length,
                      active: _tab == ExploreTaxonomyTab.categories,
                      onTap: () =>
                          setState(() => _tab = ExploreTaxonomyTab.categories),
                    ),
                    const SizedBox(width: 8),
                    _TaxonomyTabButton(
                      key: const ValueKey('taxonomy-tags-tab'),
                      icon: Symbols.sell,
                      label: '全部标签',
                      count: allTagCount,
                      active: _tab == ExploreTaxonomyTab.tags,
                      onTap: () =>
                          setState(() => _tab = ExploreTaxonomyTab.tags),
                    ),
                    const Spacer(),
                    Text(
                      '已关注 ${_followed.length} 个分类',
                      style: const TextStyle(
                        color: ExplorePalette.faint,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Container(height: 1, color: ExplorePalette.line),
              Expanded(
                child: _tab == ExploreTaxonomyTab.categories
                    ? _buildCategories(taxonomy)
                    : _buildTags(taxonomy),
              ),
              Container(height: 1, color: ExplorePalette.line),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 14),
                child: Row(
                  children: [
                    const Icon(
                      Symbols.info,
                      size: 14,
                      color: ExplorePalette.faint,
                    ),
                    const SizedBox(width: 6),
                    const Expanded(
                      child: Text(
                        '分类与标签均可多选；分类与标签同时勾选时，只在探索页取交集筛选。',
                        style: TextStyle(
                          color: ExplorePalette.faint,
                          fontSize: 10.5,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: ExplorePalette.brand,
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        minimumSize: const Size(0, 36),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(11),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      child: const Text('完成'),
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

  Widget _buildCategories(ExploreTaxonomy taxonomy) {
    final pinnedGroup = taxonomy.allGroups.firstWhere((g) => g.isPinned);
    final groups = [
      pinnedGroup,
      ...taxonomy.disciplineGroups,
      ...taxonomy.extraGroups,
    ];
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final group in groups) ...[
            _CategoryGroupPanel(
              group: group,
              followed: _followed,
              expanded: _openCategoryGroups.contains(group.key),
              onToggleExpanded: () => setState(() {
                if (!_openCategoryGroups.add(group.key)) {
                  _openCategoryGroups.remove(group.key);
                }
              }),
              onToggleGroup: () => _toggleGroup(group),
              onToggleCategory: _toggleFollow,
            ),
            const SizedBox(height: 4),
          ],
        ],
      ),
    );
  }

  Widget _buildTags(ExploreTaxonomy taxonomy) {
    final secondaryGroups = <String, List<String>>{};
    for (final category in taxonomy.all) {
      if (category.secondary.isNotEmpty) {
        secondaryGroups
            .putIfAbsent(category.name, () => <String>[])
            .addAll(category.secondary);
      }
    }
    final topicGroups = [
      for (final category in taxonomy.all)
        if (category.topics.isNotEmpty)
          (category: category, topics: category.topics.take(5).toList()),
    ];
    final commonTags = [
      for (final tag in [...taxonomy.commonTags, ..._custom]) tag,
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            '「全部标签」的方格只决定是否在探索页「推荐标签」中展示，不会直接筛选帖子；点击标签才筛选帖子流。',
            style: TextStyle(
              color: ExplorePalette.muted,
              fontSize: 11.5,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 10),
          _TagGroupPanel(
            title: '常用预设标签',
            icon: Symbols.sell,
            countLabel:
                '已勾选 ${_common.intersection(commonTags.toSet()).length} / ${commonTags.length} 个',
            expanded: _openTagGroups.contains('common'),
            onToggle: () => setState(() {
              if (!_openTagGroups.add('common')) {
                _openTagGroups.remove('common');
              }
            }),
            actions: [
              TextButton.icon(
                key: const ValueKey('taxonomy-add-common'),
                onPressed: _openPicker,
                icon: const Icon(Symbols.add, size: 14),
                label: const Text('添加'),
                style: TextButton.styleFrom(
                  foregroundColor: ExplorePalette.brand600,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  minimumSize: const Size(0, 28),
                  textStyle: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '勾选后才在探索页「推荐标签 · 常用预设」中展示；不依赖任何分类，点击标签即可只按该标签筛选帖子。',
                  style: TextStyle(
                    color: ExplorePalette.faint,
                    fontSize: 10.5,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    for (final tag in commonTags)
                      _PreferenceTagChip(
                        label: tag,
                        checked: _common.contains(tag),
                        onTap: () => _togglePreference('common', tag),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          _TagGroupPanel(
            title: '二级学科标签',
            icon: Symbols.menu_book,
            countLabel:
                '已勾选 ${_secondary.intersection(taxonomy.allSecondaryTags.toSet()).length} / ${taxonomy.allSecondaryTags.length} 个',
            expanded: _openTagGroups.contains('secondary-root'),
            onToggle: () => setState(() {
              if (!_openTagGroups.add('secondary-root')) {
                _openTagGroups.remove('secondary-root');
              }
            }),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  '按一级学科收纳，可逐层展开；勾选后会在探索页推荐标签的「二级学科」一组里直接展示。',
                  style: TextStyle(
                    color: ExplorePalette.faint,
                    fontSize: 10.5,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 6),
                for (final entry in secondaryGroups.entries)
                  _TagSubGroup(
                    title: entry.key,
                    tags: entry.value,
                    enabled: _secondary,
                    openKey: 'secondary:${entry.key}',
                    openGroups: _openTagGroups,
                    onToggleOpen: () => setState(() {
                      final key = 'secondary:${entry.key}';
                      if (!_openTagGroups.add(key)) _openTagGroups.remove(key);
                    }),
                    onToggleTag: (tag) => _togglePreference('secondary', tag),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          _TagGroupPanel(
            title: '各分类热门话题标签',
            icon: Symbols.local_fire_department,
            countLabel:
                '已勾选 ${_topics.intersection(taxonomy.allTopicTags.toSet()).length} / ${taxonomy.allTopicTags.length} 个',
            expanded: _openTagGroups.contains('hot-root'),
            onToggle: () => setState(() {
              if (!_openTagGroups.add('hot-root')) {
                _openTagGroups.remove('hot-root');
              }
            }),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  '每个分类取近 7 天讨论数最多的前 5 个话题；单独勾选后会在探索页推荐标签的「热门话题」一组里直接展示。标签本身仍可由发帖人任意填写，可无。',
                  style: TextStyle(
                    color: ExplorePalette.faint,
                    fontSize: 10.5,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 6),
                for (final entry in topicGroups)
                  _TagSubGroup(
                    title: entry.category.name,
                    tags: entry.topics,
                    enabled: _topics,
                    openKey: 'hot:${entry.category.id}',
                    openGroups: _openTagGroups,
                    warm: true,
                    onToggleOpen: () => setState(() {
                      final key = 'hot:${entry.category.id}';
                      if (!_openTagGroups.add(key)) _openTagGroups.remove(key);
                    }),
                    onToggleTag: (tag) => _togglePreference('hot', tag),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TaxonomyTabButton extends StatelessWidget {
  const _TaxonomyTabButton({
    super.key,
    required this.icon,
    required this.label,
    required this.count,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final int count;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? ExplorePalette.brand50 : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: active ? const Color(0xFFB9D8C5) : const Color(0x00FFFFFF),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 15,
                color: active ? ExplorePalette.brand600 : ExplorePalette.muted,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: active ? ExplorePalette.brand : ExplorePalette.ink2,
                  fontSize: 12.5,
                  fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '$count',
                style: const TextStyle(
                  color: ExplorePalette.faint,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryGroupPanel extends StatelessWidget {
  const _CategoryGroupPanel({
    required this.group,
    required this.followed,
    required this.expanded,
    required this.onToggleExpanded,
    required this.onToggleGroup,
    required this.onToggleCategory,
  });

  final ExploreCategoryGroup group;
  final Set<String> followed;
  final bool expanded;
  final VoidCallback onToggleExpanded;
  final VoidCallback onToggleGroup;
  final ValueChanged<String> onToggleCategory;

  @override
  Widget build(BuildContext context) {
    final count = group.categories
        .where((category) => followed.contains(category.id))
        .length;
    final all = group.categories.isNotEmpty && count == group.categories.length;
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0x0F14231C))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: onToggleExpanded,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: onToggleGroup,
                    child: _DialogCheck(
                      checked: all,
                      color: ExplorePalette.brand,
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          group.name,
                          style: const TextStyle(
                            color: ExplorePalette.ink,
                            fontSize: 13.2,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (group.hint.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            group.hint,
                            style: const TextStyle(
                              color: ExplorePalette.faint,
                              fontSize: 10.3,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Text(
                    '已选 $count / ${group.categories.length}',
                    style: const TextStyle(
                      color: ExplorePalette.faint,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    expanded ? Symbols.expand_less : Symbols.expand_more,
                    size: 18,
                    color: ExplorePalette.faint,
                  ),
                ],
              ),
            ),
          ),
          if (expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(35, 0, 4, 12),
              child: Wrap(
                spacing: 7,
                runSpacing: 7,
                children: [
                  for (final category in group.categories)
                    _CategoryChip(
                      key: ValueKey('taxonomy-cat-${category.id}'),
                      category: category,
                      checked: followed.contains(category.id),
                      onTap: () => onToggleCategory(category.id),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    super.key,
    required this.category,
    required this.checked,
    required this.onTap,
  });

  final ExploreCategory category;
  final bool checked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: checked ? ExplorePalette.brand50 : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(9),
        side: BorderSide(
          color: checked ? const Color(0xFFB9D8C5) : const Color(0x1714231C),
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
              _DialogCheck(
                checked: checked,
                color: ExplorePalette.brand,
                size: 15,
              ),
              const SizedBox(width: 5),
              Text(
                category.name,
                style: TextStyle(
                  color: checked
                      ? ExplorePalette.brand
                      : const Color(0xFF42564B),
                  fontSize: 11.5,
                  fontWeight: checked ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TagGroupPanel extends StatelessWidget {
  const _TagGroupPanel({
    required this.title,
    required this.icon,
    required this.countLabel,
    required this.expanded,
    required this.onToggle,
    required this.child,
    this.actions = const [],
  });

  final String title;
  final IconData icon;
  final String countLabel;
  final bool expanded;
  final VoidCallback onToggle;
  final Widget child;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF5F8F3),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE4EBE2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 9, 10, 9),
              child: Row(
                children: [
                  Icon(icon, size: 17, color: ExplorePalette.brand600),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            color: ExplorePalette.ink,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          countLabel,
                          style: const TextStyle(
                            color: ExplorePalette.faint,
                            fontSize: 10.3,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ...actions,
                  Icon(
                    expanded ? Symbols.expand_less : Symbols.expand_more,
                    size: 19,
                    color: ExplorePalette.faint,
                  ),
                ],
              ),
            ),
          ),
          if (expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: child,
            ),
        ],
      ),
    );
  }
}

class _TagSubGroup extends StatelessWidget {
  const _TagSubGroup({
    required this.title,
    required this.tags,
    required this.enabled,
    required this.openKey,
    required this.openGroups,
    required this.onToggleOpen,
    required this.onToggleTag,
    this.warm = false,
  });

  final String title;
  final List<String> tags;
  final Set<String> enabled;
  final String openKey;
  final Set<String> openGroups;
  final VoidCallback onToggleOpen;
  final ValueChanged<String> onToggleTag;
  final bool warm;

  @override
  Widget build(BuildContext context) {
    final open = openGroups.contains(openKey);
    final count = tags.where(enabled.contains).length;
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0x0F14231C))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: onToggleOpen,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 2),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        color: warm
                            ? const Color(0xFF93482F)
                            : ExplorePalette.ink2,
                        fontSize: 12.2,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    '已勾选 $count / ${tags.length}',
                    style: const TextStyle(
                      color: ExplorePalette.faint,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(width: 3),
                  Icon(
                    open ? Symbols.expand_less : Symbols.expand_more,
                    size: 16,
                    color: ExplorePalette.faint,
                  ),
                ],
              ),
            ),
          ),
          if (open)
            Padding(
              padding: const EdgeInsets.fromLTRB(2, 0, 2, 9),
              child: Wrap(
                spacing: 2,
                runSpacing: 2,
                children: [
                  for (final tag in tags)
                    _PreferenceTagChip(
                      label: tag,
                      warm: warm,
                      checked: enabled.contains(tag),
                      onTap: () => onToggleTag(tag),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _PreferenceTagChip extends StatelessWidget {
  const _PreferenceTagChip({
    required this.label,
    required this.checked,
    required this.onTap,
    this.warm = false,
  });

  final String label;
  final bool checked;
  final VoidCallback onTap;
  final bool warm;

  @override
  Widget build(BuildContext context) {
    final color = warm ? const Color(0xFFC8664B) : const Color(0xFF3F5549);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          height: 29,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _DialogCheck(checked: checked, color: color, size: 15),
                const SizedBox(width: 5),
                Text(
                  '#$label',
                  style: TextStyle(
                    color: warm
                        ? const Color(0xFF985036)
                        : const Color(0xFF3A4D42),
                    fontSize: 11.3,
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

class _DialogCheck extends StatelessWidget {
  const _DialogCheck({
    required this.checked,
    required this.color,
    this.size = 18,
  });

  final bool checked;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: checked ? color : Colors.white,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(
          color: checked ? color : const Color(0xFFC7D2CA),
          width: 1.3,
        ),
      ),
      child: checked
          ? Icon(Symbols.check, size: size - 5, color: Colors.white)
          : null,
    );
  }
}

class _CommunityTagPicker extends StatefulWidget {
  const _CommunityTagPicker({required this.initialAdded, required this.onAdd});

  final Set<String> initialAdded;
  final ValueChanged<String> onAdd;

  @override
  State<_CommunityTagPicker> createState() => _CommunityTagPickerState();
}

class _CommunityTagPickerState extends State<_CommunityTagPicker> {
  late final Set<String> _added = {...widget.initialAdded};

  @override
  Widget build(BuildContext context) {
    final taxonomy = exploreTaxonomy;
    return Dialog(
      elevation: 0,
      backgroundColor: const Color(0xFFFBFCF8),
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xFFDCE5DC)),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 650),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      '添加常用预设标签',
                      style: TextStyle(
                        color: ExplorePalette.ink,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Symbols.close, size: 19),
                    color: ExplorePalette.muted,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                '从大家创建的标签里选择，加入你的常用预设；加入后会出现在探索页「推荐标签 · 常用预设」中，可随时取消勾选。',
                style: TextStyle(
                  color: ExplorePalette.muted,
                  fontSize: 11.5,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.separated(
                  itemCount: taxonomy.communityTags.length,
                  separatorBuilder: (_, _) =>
                      const Divider(height: 1, color: ExplorePalette.line),
                  itemBuilder: (context, index) {
                    final item = taxonomy.communityTags[index];
                    final added = _added.contains(item.tag);
                    return InkWell(
                      key: ValueKey('community-tag-${item.tag}'),
                      onTap: added
                          ? null
                          : () {
                              setState(() => _added.add(item.tag));
                              widget.onAdd(item.tag);
                            },
                      child: SizedBox(
                        height: 44,
                        child: Row(
                          children: [
                            Icon(
                              added ? Symbols.check_circle : Symbols.add_circle,
                              size: 18,
                              color: added
                                  ? ExplorePalette.brand
                                  : ExplorePalette.faint,
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Text(
                                '#${item.tag}',
                                style: TextStyle(
                                  color: added
                                      ? ExplorePalette.brand
                                      : ExplorePalette.ink2,
                                  fontSize: 12.3,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Text(
                              '${item.count} 人使用',
                              style: const TextStyle(
                                color: ExplorePalette.faint,
                                fontSize: 10.5,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              added ? '已添加' : '添加',
                              style: TextStyle(
                                color: added
                                    ? ExplorePalette.brand
                                    : ExplorePalette.ink2,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                '这些标签来自其他用户的发帖，未预先归类；添加到常用预设后，它们和「初中 / 高中 / 大学 / 竞赛 / 项目 / 科普」一样只按标签本身筛选帖子。',
                style: TextStyle(
                  color: ExplorePalette.faint,
                  fontSize: 10.3,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
