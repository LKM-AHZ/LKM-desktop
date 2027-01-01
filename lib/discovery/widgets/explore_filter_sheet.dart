import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/core/config.dart';
import 'package:island/discovery/models/explore_algorithm.dart';
import 'package:island/discovery/models/explore_taxonomy.dart';
import 'package:island/discovery/widgets/explore_algorithm_controls.dart';
import 'package:island/discovery/widgets/explore_theme.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// Mobile filter sheet following the V9 taxonomy model: hot/followed
/// categories, category-aware recommended tags, and a door to the full
/// 188-category / all-tags preference page.
class ExploreFilterSheet extends ConsumerStatefulWidget {
  const ExploreFilterSheet({
    super.key,
    required this.initialCategoryIds,
    required this.followedCategoryIds,
    required this.enabledCommonTags,
    required this.enabledSecondaryTags,
    required this.enabledTopicTags,
    required this.customCommonTags,
    required this.initialTags,
    required this.onToggleCategory,
    required this.onToggleTag,
    required this.onClear,
    required this.onOpenTaxonomy,
  });

  final Set<String> initialCategoryIds;
  final Set<String> followedCategoryIds;
  final Set<String> enabledCommonTags;
  final Set<String> enabledSecondaryTags;
  final Set<String> enabledTopicTags;
  final Set<String> customCommonTags;
  final Set<String> initialTags;
  final ValueChanged<String> onToggleCategory;
  final ValueChanged<String> onToggleTag;
  final VoidCallback onClear;
  final VoidCallback onOpenTaxonomy;

  @override
  ConsumerState<ExploreFilterSheet> createState() => _ExploreFilterSheetState();
}

class _ExploreFilterSheetState extends ConsumerState<ExploreFilterSheet> {
  late final Set<String> _categories = {...widget.initialCategoryIds};
  late final Set<String> _tags = {...widget.initialTags};

  void _setAlgorithm(ExploreAlgorithm algorithm) {
    final settings = ref.read(appSettingsProvider).exploreSettings;
    if (settings.mode == algorithm.storageValue) return;
    ref
        .read(appSettingsProvider.notifier)
        .setExploreSettings(settings.copyWith(mode: algorithm.storageValue));
  }

  void _toggleCategory(String id) {
    setState(() {
      if (!_categories.add(id)) _categories.remove(id);
    });
    widget.onToggleCategory(id);
  }

  void _toggleTag(String tag) {
    setState(() {
      if (!_tags.add(tag)) _tags.remove(tag);
    });
    widget.onToggleTag(tag);
  }

  @override
  Widget build(BuildContext context) {
    final taxonomy = exploreTaxonomy;
    final algorithm = ExploreAlgorithm.fromStorage(
      ref.watch(
        appSettingsProvider.select((settings) => settings.exploreSettings.mode),
      ),
    );
    final hot = taxonomy.hotCategories.take(6).toList(growable: false);
    final followed = [
      for (final id in widget.followedCategoryIds)
        if (taxonomy.byId[id] != null) taxonomy.byId[id]!,
    ];
    final groups = taxonomy.recommendedTagGroups(
      selectedCategoryIds: _categories,
      enabledCommon: widget.enabledCommonTags,
      enabledSecondary: widget.enabledSecondaryTags,
      enabledTopics: widget.enabledTopicTags,
      customCommonTags: widget.customCommonTags,
    );
    final activeCount = _categories.length + _tags.length;
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * .88,
      ),
      padding: EdgeInsets.fromLTRB(20, 9, 20, bottom + 16),
      decoration: const BoxDecoration(
        color: Color(0xFFFBFCF8),
        borderRadius: BorderRadius.vertical(top: Radius.circular(27)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFD4DCD4),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '筛选信息流',
                        style: TextStyle(
                          color: ExplorePalette.ink,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        '点击分类直接筛选帖子流，再点一次取消；推荐标签随所选分类变化',
                        style: TextStyle(
                          color: ExplorePalette.muted,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
                InkWell(
                  onTap: () => Navigator.of(context).pop(),
                  customBorder: const CircleBorder(),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFFEEF2EA),
                    ),
                    child: const Icon(
                      Symbols.close,
                      size: 17,
                      color: ExplorePalette.muted,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ExploreAlgorithmCard(
              selected: algorithm,
              onSelected: _setAlgorithm,
            ),
            const SizedBox(height: 16),
            _SheetHeading(
              icon: Symbols.grid_view,
              title: '热门分类',
              trailing: '按近 7 天讨论数排序',
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final category in hot)
                  _SheetCategoryTile(
                    key: ValueKey('sheet-hot-${category.id}'),
                    title: category.name,
                    checked: _categories.contains(category.id),
                    onTap: () => _toggleCategory(category.id),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            _SheetHeading(
              icon: Symbols.star,
              title: '我关注的分类',
              trailing: '已关注 ${followed.length} 个',
            ),
            const SizedBox(height: 8),
            if (followed.isEmpty)
              const Text(
                '还没有关注分类。可以到全部分类里勾选，或在桌面端右键热门分类添加。',
                style: TextStyle(color: ExplorePalette.muted, fontSize: 11.5),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final category in followed)
                    _SheetCategoryTile(
                      key: ValueKey('sheet-followed-${category.id}'),
                      title: category.name,
                      checked: _categories.contains(category.id),
                      onTap: () => _toggleCategory(category.id),
                    ),
                ],
              ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: widget.onOpenTaxonomy,
                iconAlignment: IconAlignment.end,
                icon: const Icon(Symbols.chevron_right, size: 14),
                label: const Text('查看全部分类 / 全部标签'),
                style: TextButton.styleFrom(
                  foregroundColor: ExplorePalette.brand600,
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 32),
                  textStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Container(height: 1, color: ExplorePalette.line),
            const SizedBox(height: 14),
            _SheetHeading(
              icon: Symbols.sell,
              title: '推荐标签',
              iconColor: ExplorePalette.violet,
              trailing: '已选 ${_tags.length}',
            ),
            const SizedBox(height: 2),
            const Text(
              '常用预设 + 二级学科 + 各分类热门话题 TOP5 · 在「全部标签」里勾选决定是否推荐 · 与分类同时勾选时取交集',
              style: TextStyle(
                color: ExplorePalette.muted,
                fontSize: 10.5,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 8),
            if (groups.isEmpty)
              const Text(
                '推荐标签为空：到「全部标签」里勾选想在推荐标签中展示的标签。',
                style: TextStyle(color: ExplorePalette.muted, fontSize: 11.5),
              )
            else
              for (final group in groups)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: Text(
                          group.label,
                          style: TextStyle(
                            color: group.kind == ExploreTagKind.hot
                                ? const Color(0xFF93482F)
                                : ExplorePalette.muted,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Wrap(
                        spacing: 3,
                        runSpacing: 2,
                        children: [
                          for (final tag in group.tags)
                            _SheetTagChip(
                              label: tag,
                              warm: group.kind == ExploreTagKind.hot,
                              checked: _tags.contains(tag),
                              onTap: () => _toggleTag(tag),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
            const SizedBox(height: 14),
            Row(
              children: [
                OutlinedButton(
                  onPressed: () {
                    setState(() {
                      _categories.clear();
                      _tags.clear();
                    });
                    widget.onClear();
                  },
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text('清除全部'),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 44),
                      backgroundColor: ExplorePalette.brand,
                      foregroundColor: const Color(0xFFF6FFF0),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      activeCount > 0 ? '查看筛选结果' : '查看全部讨论',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetHeading extends StatelessWidget {
  const _SheetHeading({
    required this.icon,
    required this.title,
    required this.trailing,
    this.iconColor = ExplorePalette.brand600,
  });

  final IconData icon;
  final String title;
  final String trailing;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: iconColor),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: ExplorePalette.ink,
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Text(
          trailing,
          style: const TextStyle(color: ExplorePalette.faint, fontSize: 10.5),
        ),
      ],
    );
  }
}

class _SheetCategoryTile extends StatelessWidget {
  const _SheetCategoryTile({
    super.key,
    required this.title,
    required this.checked,
    required this.onTap,
  });

  final String title;
  final bool checked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: SizedBox(
          height: 36,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _SheetCheck(
                  checked: checked,
                  color: ExplorePalette.brand,
                  size: 16,
                ),
                const SizedBox(width: 7),
                Text(
                  title,
                  style: TextStyle(
                    color: checked
                        ? ExplorePalette.brand
                        : const Color(0xFF31443A),
                    fontSize: 11.8,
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

class _SheetTagChip extends StatelessWidget {
  const _SheetTagChip({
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
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: SizedBox(
          height: 30,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _SheetCheck(checked: checked, color: checkColor, size: 15),
                const SizedBox(width: 5),
                Text(
                  '#$label',
                  style: TextStyle(
                    color: warm
                        ? const Color(0xFF985036)
                        : const Color(0xFF3A4D42),
                    fontSize: 11.5,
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

class _SheetCheck extends StatelessWidget {
  const _SheetCheck({
    required this.checked,
    required this.color,
    required this.size,
  });

  final bool checked;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: checked ? color : Colors.white,
        borderRadius: BorderRadius.circular(size * .3),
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
