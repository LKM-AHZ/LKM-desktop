import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:island/core/api/content_api.dart';
import 'package:island/discovery/models/explore_taxonomy.dart';
import 'package:island/discovery/widgets/explore_rail.dart';
import 'package:material_ui/material_ui.dart';

List<LkmContentItem> _items() {
  final now = DateTime.now();
  return [
    for (var i = 0; i < 12; i++)
      LkmContentItem(
        id: 'week-$i',
        contentType: 'discussion',
        boardId: 'board-math',
        authorId: 'author-$i',
        authorName: '作者$i',
        title: '本周主题 $i',
        excerpt: '摘要 $i',
        content: '正文 $i',
        tags: const ['大学', '傅里叶变换'],
        viewCount: 20 + i,
        likeCount: 10 + i,
        commentCount: i,
        createdAt: now.subtract(Duration(hours: i + 1)),
      ),
  ];
}

Widget _host({
  Set<String> selectedCategories = const {},
  Set<String> followed = const {'0701', '0812'},
  ValueChanged<String>? onToggleCategory,
  ValueChanged<String>? onFollowCategory,
  ValueChanged<ExploreTaxonomyTab>? onOpenTaxonomy,
}) {
  return MaterialApp(
    home: Scaffold(
      backgroundColor: const Color(0xFFF6F8F4),
      body: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 322,
          height: 1350,
          child: ExploreRail(
            items: _items(),
            boardTitles: const {'board-math': '数学'},
            selectedCategoryIds: selectedCategories,
            followedCategoryIds: followed,
            selectedTags: const {},
            enabledCommonTags: {...exploreTaxonomy.commonTags},
            enabledSecondaryTags: {...exploreTaxonomy.allSecondaryTags},
            enabledTopicTags: {...exploreTaxonomy.allTopicTags},
            customCommonTags: const {},
            onToggleCategory: onToggleCategory ?? (_) {},
            onToggleTag: (_) {},
            onFollowCategory: onFollowCategory ?? (_) {},
            onClearFilters: () {},
            onOpenItem: (_) {},
            onOpenTaxonomy: onOpenTaxonomy ?? (_) {},
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('renders exactly the five V9 blocks without old board blocks', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(700, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_host());

    for (final title in ['热门分类', '我关注的分类', '推荐标签', '本周热议', '本周活跃成员']) {
      expect(find.text(title), findsOneWidget, reason: title);
    }
    expect(find.text('热门板块'), findsNothing);
    expect(find.text('我关注的板块'), findsNothing);
    expect(find.text('内容分类'), findsNothing);
    expect(find.text('本周活跃用户'), findsNothing);
  });

  testWidgets('collapsed blocks show four rows and expand to ten', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(700, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_host());

    expect(find.byKey(const ValueKey('rail-hot-0701')), findsOneWidget);
    expect(find.byKey(const ValueKey('rail-hot-0812')), findsOneWidget);
    expect(find.text('英语'), findsOneWidget);
    expect(find.text('物理学'), findsOneWidget);
    expect(find.byKey(const ValueKey('rail-hot-0402')), findsNothing);
    expect(find.text('展开'), findsNWidgets(5));

    await tester.tap(find.text('展开').first);
    await tester.pumpAndSettle();

    expect(find.text('收起'), findsOneWidget);
    expect(find.byKey(const ValueKey('rail-hot-0402')), findsOneWidget);
    expect(find.byKey(const ValueKey('rail-hot-0710')), findsOneWidget);
    expect(find.text('展开'), findsNWidgets(4));
  });

  testWidgets('recommended tags are category-aware and hot topics stay warm', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(700, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_host(selectedCategories: {'0701'}));

    expect(find.text('常用预设'), findsOneWidget);
    expect(find.text('近 7 天热门标签'), findsNothing);
    expect(find.text('热门话题'), findsOneWidget);
    expect(find.text('#傅里叶变换'), findsOneWidget);
    expect(find.text('已选 1'), findsOneWidget);
  });

  testWidgets(
    'tapping a hot category filters and secondary tap opens follow menu',
    (tester) async {
      tester.view.physicalSize = const Size(700, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final toggled = <String>[];
      final followed = <String>[];
      final opened = <ExploreTaxonomyTab>[];

      await tester.pumpWidget(
        _host(
          onToggleCategory: toggled.add,
          onFollowCategory: followed.add,
          onOpenTaxonomy: opened.add,
        ),
      );

      await tester.tap(find.byKey(const ValueKey('rail-hot-0701')));
      expect(toggled, ['0701']);

      await tester.tap(find.text('全部').first);
      expect(opened, [ExploreTaxonomyTab.categories]);

      final row = find.byKey(const ValueKey('rail-hot-0702'));
      await tester.tapAt(tester.getCenter(row), buttons: kSecondaryButton);
      await tester.pumpAndSettle();
      expect(find.text('添加到我的关注'), findsOneWidget);
      await tester.tap(find.text('添加到我的关注'));
      await tester.pumpAndSettle();
      expect(followed, ['0702']);
    },
  );
}
