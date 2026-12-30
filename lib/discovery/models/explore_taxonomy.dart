import 'dart:convert';

import 'package:island/core/api/content_api.dart';
import 'package:island/discovery/data/explore_taxonomy_data.dart';

/// A leaf in the frontend taxonomy. It mirrors the V9 Explore prototype:
/// 14 discipline groups, language/hobby groups and pinned categories.
class ExploreCategory {
  const ExploreCategory({
    required this.id,
    required this.name,
    required this.groupKey,
    required this.groupName,
    required this.parent,
    required this.attr,
    required this.degree,
    required this.topics,
    required this.secondary,
    required this.hotCount,
  });

  final String id;
  final String name;
  final String groupKey;
  final String groupName;
  final String parent;
  final String attr;
  final String degree;
  final List<String> topics;
  final List<String> secondary;
  final int hotCount;

  bool get isPinned => groupKey == 'pinned';
}

class ExploreCategoryGroup {
  const ExploreCategoryGroup({
    required this.key,
    required this.name,
    required this.categories,
    this.hint = '',
    this.isPinned = false,
  });

  final String key;
  final String name;
  final List<ExploreCategory> categories;
  final String hint;
  final bool isPinned;
}

enum ExploreTagKind { common, secondary, hot, fallback }

enum ExploreTaxonomyTab { categories, tags }

class ExploreTagGroup {
  const ExploreTagGroup({
    required this.kind,
    required this.label,
    required this.tags,
  });

  final ExploreTagKind kind;
  final String label;
  final List<String> tags;
}

class ExploreCommunityTag {
  const ExploreCommunityTag({required this.tag, required this.count});

  final String tag;
  final int count;
}

class ExploreFallbackTag {
  const ExploreFallbackTag({required this.tag, required this.count});

  final String tag;
  final int count;
}

/// Parsed, immutable taxonomy used by the native Explore page.
class ExploreTaxonomy {
  ExploreTaxonomy._({
    required this.disciplineGroups,
    required this.extraGroups,
    required this.pinned,
    required this.commonTags,
    required this.communityTags,
    required this.hotIds,
    required this.railHotIds,
    required this.globalHotTags,
  });

  final List<ExploreCategoryGroup> disciplineGroups;
  final List<ExploreCategoryGroup> extraGroups;
  final List<ExploreCategory> pinned;
  final List<String> commonTags;
  final List<ExploreCommunityTag> communityTags;
  final List<String> hotIds;
  final List<String> railHotIds;
  final List<ExploreFallbackTag> globalHotTags;

  late final List<ExploreCategory> all = [
    for (final group in allGroups) ...group.categories,
  ];

  late final List<ExploreCategoryGroup> allGroups = [
    ...disciplineGroups,
    ...extraGroups,
    ExploreCategoryGroup(
      key: 'pinned',
      name: '置顶分类',
      categories: pinned,
      isPinned: true,
    ),
  ];

  late final Map<String, ExploreCategory> byId = {
    for (final category in all) category.id: category,
  };

  List<String> get allIds => [for (final category in all) category.id];

  List<ExploreCategory> get hotCategories => [
    for (final id in hotIds)
      if (byId[id] != null) byId[id]!,
  ];

  List<ExploreCategory> get railHotCategories => [
    for (final id in railHotIds)
      if (byId[id] != null) byId[id]!,
  ];

  String titleFor(String id) => byId[id]?.name ?? id;

  /// Groups the right rail / mobile filter recommends for the current state.
  /// Common presets stay neutral, secondary tags stay neutral and only the
  /// "热门话题" group is styled warm by the UI.
  List<ExploreTagGroup> recommendedTagGroups({
    required Set<String> selectedCategoryIds,
    required Set<String> enabledCommon,
    required Set<String> enabledSecondary,
    required Set<String> enabledTopics,
    required Set<String> customCommonTags,
  }) {
    final selected = [
      for (final id in selectedCategoryIds)
        if (byId.containsKey(id)) id,
    ];
    final order = [
      ...selected,
      for (final id in allIds)
        if (!selected.contains(id)) id,
    ];
    final tags = <ExploreTagGroup>[];
    final common = [
      for (final tag in [...commonTags, ...customCommonTags])
        if (enabledCommon.contains(tag)) tag,
    ];
    if (common.isNotEmpty) {
      tags.add(
        ExploreTagGroup(
          kind: ExploreTagKind.common,
          label: '常用预设',
          tags: common,
        ),
      );
    }
    // Secondary tags can be several per category; gather them separately so a
    // category's list is flattened into one merged group.
    final secondaryTags = <String>[];
    final secondarySeen = <String>{};
    for (final id in order) {
      for (final tag in byId[id]?.secondary ?? const <String>[]) {
        if (enabledSecondary.contains(tag) && secondarySeen.add(tag)) {
          secondaryTags.add(tag);
        }
      }
    }
    final hotTags = <String>[];
    final hotSeen = <String>{};
    for (final id in order) {
      for (final tag in (byId[id]?.topics ?? const <String>[]).take(5)) {
        if (enabledTopics.contains(tag) && hotSeen.add(tag)) hotTags.add(tag);
      }
    }
    final shown = {...secondaryTags, ...hotTags};

    if (selected.isEmpty) {
      final fallback = [...globalHotTags]
        ..sort((a, b) => b.count.compareTo(a.count));
      final tagsFallback = [
        for (final tag in fallback)
          if (!shown.contains(tag.tag)) tag,
      ].take(10).toList(growable: false);
      if (tagsFallback.isNotEmpty) {
        tags.add(
          ExploreTagGroup(
            kind: ExploreTagKind.fallback,
            label: '近 7 天热门标签',
            tags: [for (final tag in tagsFallback) tag.tag],
          ),
        );
      }
    }
    if (secondaryTags.isNotEmpty) {
      tags.add(
        ExploreTagGroup(
          kind: ExploreTagKind.secondary,
          label: '二级学科',
          tags: secondaryTags,
        ),
      );
    }
    if (hotTags.isNotEmpty) {
      tags.add(
        ExploreTagGroup(kind: ExploreTagKind.hot, label: '热门话题', tags: hotTags),
      );
    }
    return tags;
  }

  /// All known tags, used by the 「全部标签」 preference page. [fallback] tags
  /// are stored with a leading `#` in the recommendation groups.
  Iterable<String> get allCommonTags => commonTags;
  Iterable<String> get allSecondaryTags sync* {
    for (final category in all) {
      yield* category.secondary;
    }
  }

  Iterable<String> get allTopicTags sync* {
    for (final category in all) {
      yield* category.topics.take(5);
    }
  }

  /// Maps a native content item to taxonomy categories without touching the
  /// backend schema: board name, aliases, tags and category hot topics all
  /// contribute. Items that cannot be classified stay unfiltered when no
  /// category is selected.
  Set<String> categoryIdsForItem(
    LkmContentItem item, {
    required Map<String, String> boardTitles,
  }) {
    final boardTitle = (item.boardId == null ? null : boardTitles[item.boardId])
        ?.trim();
    final tagSet = {for (final tag in item.tags) tag.trim().toLowerCase()};
    final aliases = <String>[
      if (boardTitle != null && boardTitle.isNotEmpty) boardTitle,
      for (final tag in item.tags)
        if (tag.trim().isNotEmpty) tag.trim(),
    ];
    final result = <String>{};
    for (final category in all) {
      final names = {
        category.name.toLowerCase(),
        category.parent.toLowerCase(),
        ..._boardAliases[category.id] ?? const <String>[],
      };
      if (aliases.any((alias) => names.contains(alias.toLowerCase())) ||
          tagSet.any(names.contains)) {
        result.add(category.id);
        continue;
      }
      if (item.tags.any(
        (tag) =>
            category.topics.any((topic) => topic == tag) ||
            category.secondary.any((tag2) => tag2 == tag),
      )) {
        result.add(category.id);
      }
    }
    return result;
  }

  static ExploreTaxonomy load() {
    final raw = jsonDecode(exploreTaxonomyJson) as Map<String, dynamic>;
    final details = (raw['catDetail'] as Map?)?.cast<String, dynamic>() ?? {};
    final menlei = (raw['menlei'] as List? ?? const []).cast<dynamic>();
    final disciplineGroups = <ExploreCategoryGroup>[];
    for (final groupRaw in menlei) {
      final group = groupRaw as Map;
      final items = <ExploreCategory>[];
      for (final itemRaw in group['items'] as List? ?? const []) {
        final item = itemRaw as Map;
        final id = '${item['id']}';
        final detail = (details[id] as Map?) ?? const {};
        items.add(
          ExploreCategory(
            id: id,
            name: '${item['name']}',
            groupKey: 'discipline',
            groupName: '学科门类',
            parent: '${group['name']}',
            attr: '${item['attr'] ?? ''}',
            degree: '${item['degree'] ?? ''}',
            topics: _stringList(detail['topics']),
            secondary: _stringList(detail['secondary']),
            hotCount: (detail['hotCount'] as num?)?.toInt() ?? 0,
          ),
        );
      }
      disciplineGroups.add(
        ExploreCategoryGroup(
          key: 'discipline-${group['code']}',
          name: '${group['name']}',
          categories: items,
        ),
      );
    }
    final extraGroups = <ExploreCategoryGroup>[];
    for (final groupRaw in raw['extraGroups'] as List? ?? const []) {
      final group = groupRaw as Map;
      final items = <ExploreCategory>[];
      for (final leafRaw in group['leaves'] as List? ?? const []) {
        final leaf = leafRaw as Map;
        final id = '${leaf['id']}';
        final detail = (details[id] as Map?) ?? const {};
        final topics = _stringList(leaf['topics']);
        items.add(
          ExploreCategory(
            id: id,
            name: '${leaf['name']}',
            groupKey: '${group['key']}',
            groupName: '${group['name']}',
            parent: '${group['name']}',
            attr: '',
            degree: '',
            topics: topics.isEmpty ? _stringList(detail['topics']) : topics,
            secondary: _stringList(detail['secondary']),
            hotCount: (detail['hotCount'] as num?)?.toInt() ?? 0,
          ),
        );
      }
      extraGroups.add(
        ExploreCategoryGroup(
          key: '${group['key']}',
          name: '${group['name']}',
          hint: '${group['hint'] ?? ''}',
          categories: items,
        ),
      );
    }
    final pinned = <ExploreCategory>[];
    for (final pinRaw in raw['pinned'] as List? ?? const []) {
      final pin = pinRaw as Map;
      pinned.add(
        ExploreCategory(
          id: '${pin['id']}',
          name: '${pin['name']}',
          groupKey: 'pinned',
          groupName: '置顶分类',
          parent: '置顶分类',
          attr: '',
          degree: '',
          topics: const [],
          secondary: const [],
          hotCount: 0,
        ),
      );
    }
    return ExploreTaxonomy._(
      disciplineGroups: disciplineGroups,
      extraGroups: extraGroups,
      pinned: pinned,
      commonTags: _stringList(raw['commonTags']),
      communityTags: [
        for (final rawTag in raw['communityTags'] as List? ?? const [])
          ExploreCommunityTag(
            tag: '${(rawTag as Map)['tag']}',
            count: (rawTag['count'] as num?)?.toInt() ?? 0,
          ),
      ],
      hotIds: _stringList(raw['hotIds']),
      railHotIds: _stringList(raw['railHotIds']),
      globalHotTags: [
        for (final rawTag in raw['globalHotTags'] as List? ?? const [])
          ExploreFallbackTag(
            tag: '${(rawTag as Map)['tag']}',
            count: (rawTag['count'] as num?)?.toInt() ?? 0,
          ),
      ],
    );
  }

  static List<String> _stringList(Object? value) =>
      value is List ? [for (final item in value) '$item'] : const <String>[];
}

const Map<String, List<String>> _boardAliases = {
  '0701': ['数学'],
  '0702': ['物理', '物理学'],
  '0703': ['化学'],
  '0710': ['生物', '生物学'],
  '0812': ['计算机', '计算机科学', '编程'],
  '0835': ['软件工程', '软件'],
  '0402': ['心理', '心理学'],
  '0202': ['经济', '经济学', '金融'],
  '0301': ['法学', '法律'],
  '0501': ['中文', '汉语言', '中国语言文学'],
};

final exploreTaxonomy = ExploreTaxonomy.load();
