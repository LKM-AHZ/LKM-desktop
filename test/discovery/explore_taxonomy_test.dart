import 'package:flutter_test/flutter_test.dart';
import 'package:island/core/api/content_api.dart';
import 'package:island/discovery/models/explore_taxonomy.dart';

LkmContentItem _item({
  String id = 'item',
  String title = '测试讨论',
  String author = '作者',
  String? boardId,
  List<String> tags = const [],
  int hoursAgo = 1,
}) {
  final now = DateTime.now();
  return LkmContentItem(
    id: id,
    contentType: 'discussion',
    boardId: boardId,
    authorId: 'author-$author',
    authorName: author,
    title: title,
    excerpt: 'excerpt',
    content: 'content',
    tags: tags,
    viewCount: 10,
    likeCount: 12,
    commentCount: 3,
    createdAt: now.subtract(Duration(hours: hoursAgo)),
  );
}

void main() {
  group('ExploreTaxonomy', () {
    test('loads the V9 188-category snapshot', () {
      final taxonomy = exploreTaxonomy;
      expect(taxonomy.disciplineGroups, hasLength(14));
      expect(taxonomy.all, hasLength(188));
      expect(taxonomy.extraGroups.map((g) => g.name), ['语言学习', '兴趣爱好']);
      expect(taxonomy.pinned.map((c) => c.name), ['官方发布', '平台导论']);
      expect(taxonomy.byId['0701']!.name, '数学');
      expect(taxonomy.byId['0701']!.hotCount, 86);
      expect(taxonomy.byId['0812']!.secondary, contains('计算机应用技术'));
      expect(taxonomy.byId['lang-en']!.topics, hasLength(5));
      expect(taxonomy.railHotCategories.first.name, '数学');
      expect(taxonomy.railHotCategories, hasLength(10));
    });

    test('recommendations follow selected categories and keep warm topics', () {
      final taxonomy = exploreTaxonomy;
      final groups = taxonomy.recommendedTagGroups(
        selectedCategoryIds: {'0701'},
        enabledCommon: {...taxonomy.commonTags, '考研'},
        enabledSecondary: {...taxonomy.allSecondaryTags},
        enabledTopics: {...taxonomy.allTopicTags},
        customCommonTags: const {'考研'},
      );

      expect(groups.map((g) => g.label), ['常用预设', '二级学科', '热门话题']);
      final common = groups.firstWhere((g) => g.label == '常用预设');
      expect(common.kind, ExploreTagKind.common);
      expect(common.tags, containsAll(['初中', '科普', '考研']));
      expect(groups.firstWhere((g) => g.label == '二级学科').tags, [
        '基础数学',
        '计算数学',
        '应用数学',
        '概率论与数理统计',
        '运筹学与控制论',
      ]);
      expect(
        groups.firstWhere((g) => g.label == '二级学科').tags,
        isNot(contains('金融学')),
      );
      final hot = groups.firstWhere((g) => g.label == '热门话题');
      expect(hot.kind, ExploreTagKind.hot);
      expect(hot.tags.take(5), ['傅里叶变换', '线性代数', '数学建模', '概率思维', '数论入门']);
    });

    test('falls back to near-7-day hot tags when no category is selected', () {
      final taxonomy = exploreTaxonomy;
      final groups = taxonomy.recommendedTagGroups(
        selectedCategoryIds: const {},
        enabledCommon: {...taxonomy.commonTags},
        enabledSecondary: {...taxonomy.allSecondaryTags},
        enabledTopics: {...taxonomy.allTopicTags},
        customCommonTags: const {},
      );
      expect(groups.map((g) => g.kind), [
        ExploreTagKind.common,
        ExploreTagKind.fallback,
      ]);
      expect(groups.last.label, '近 7 天热门标签');
      expect(groups.last.tags.first, '傅里叶变换');
      expect(groups.where((g) => g.kind == ExploreTagKind.secondary), isEmpty);
      expect(groups.where((g) => g.kind == ExploreTagKind.hot), isEmpty);
    });

    test('maps native content to categories by board alias, tag or topic', () {
      final taxonomy = exploreTaxonomy;
      final math = taxonomy.categoryIdsForItem(
        _item(boardId: 'board-math'),
        boardTitles: const {'board-math': '数学'},
      );
      expect(math, contains('0701'));

      final physics = taxonomy.categoryIdsForItem(
        _item(tags: const ['量子物理']),
        boardTitles: const {},
      );
      expect(physics, contains('0702'));

      final computer = taxonomy.categoryIdsForItem(
        _item(boardId: 'board-cs', tags: const ['算法学习']),
        boardTitles: const {'board-cs': '计算机'},
      );
      expect(computer, contains('0812'));

      final unknown = taxonomy.categoryIdsForItem(
        _item(tags: const ['完全不存在的标签']),
        boardTitles: const {},
      );
      expect(unknown, isEmpty);
    });
  });
}
