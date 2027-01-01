import 'package:flutter_test/flutter_test.dart';
import 'package:island/discovery/models/explore_taxonomy.dart';
import 'package:island/discovery/widgets/explore_taxonomy_dialog.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

Widget _harness({
  required ExploreTaxonomyTab tab,
  required List<String> followed,
  required List<String> preferences,
  required List<String> added,
}) {
  return MaterialApp(
    home: Scaffold(
      body: Builder(
        builder: (context) => TextButton(
          onPressed: () => showExploreTaxonomyDialog(
            context,
            initialTab: tab,
            followedCategoryIds: const {},
            enabledCommonTags: {...exploreTaxonomy.commonTags},
            enabledSecondaryTags: {...exploreTaxonomy.allSecondaryTags},
            enabledTopicTags: {...exploreTaxonomy.allTopicTags},
            customCommonTags: const {},
            onToggleFollow: followed.add,
            onTogglePreference: (group, tag) => preferences.add('$group:$tag'),
            onAddCustomCommon: added.add,
          ),
          child: const Text('open'),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets(
    'all-tags page toggles recommendation preferences and adds a community tag',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final preferences = <String>[];
      final added = <String>[];
      await tester.pumpWidget(
        _harness(
          tab: ExploreTaxonomyTab.tags,
          followed: [],
          preferences: preferences,
          added: added,
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text('常用预设标签'), findsOneWidget);
      expect(find.text('二级学科标签'), findsOneWidget);
      expect(find.text('各分类热门话题标签'), findsOneWidget);
      expect(find.text('#大学'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('taxonomy-add-common')));
      await tester.pumpAndSettle();
      expect(find.text('添加常用预设标签'), findsOneWidget);
      await tester.ensureVisible(
        find.byKey(const ValueKey('community-tag-考研')),
      );
      await tester.tap(find.byKey(const ValueKey('community-tag-考研')));
      await tester.pumpAndSettle();
      expect(added, ['考研']);
      expect(find.text('已添加'), findsOneWidget);

      await tester.tap(find.byIcon(Symbols.close).last);
      await tester.pumpAndSettle();

      final tag = find.text('#大学');
      await tester.ensureVisible(tag);
      await tester.tap(tag);
      expect(preferences, ['common:大学']);
    },
  );

  testWidgets('all-categories page expands a group and follows a leaf', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final followed = <String>[];
    await tester.pumpWidget(
      _harness(
        tab: ExploreTaxonomyTab.categories,
        followed: followed,
        preferences: [],
        added: [],
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('已关注 0 个分类'), findsOneWidget);
    expect(find.text('官方发布'), findsOneWidget);
    expect(find.text('哲学'), findsOneWidget);
    await tester.tap(find.text('哲学'));
    await tester.pumpAndSettle();
    final leaf = find.byKey(const ValueKey('taxonomy-cat-0101'));
    expect(leaf, findsOneWidget);
    await tester.tap(leaf);
    expect(followed, ['0101']);

    await tester.tap(find.byKey(const ValueKey('taxonomy-tags-tab')));
    await tester.pumpAndSettle();
    expect(find.text('常用预设标签'), findsOneWidget);
  });
}
