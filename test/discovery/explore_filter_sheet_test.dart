import 'package:flutter_test/flutter_test.dart';
import 'package:island/discovery/models/explore_taxonomy.dart';
import 'package:island/discovery/widgets/explore_filter_sheet.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'secondary and hot-topic tags stay hidden until a category is selected',
    (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ExploreFilterSheet(
              initialCategoryIds: const {},
              followedCategoryIds: const {'0701', '0812'},
              enabledCommonTags: {...exploreTaxonomy.commonTags},
              enabledSecondaryTags: {...exploreTaxonomy.allSecondaryTags},
              enabledTopicTags: {...exploreTaxonomy.allTopicTags},
              customCommonTags: const {},
              initialTags: const {},
              onToggleCategory: (_) {},
              onToggleTag: (_) {},
              onClear: () {},
              onOpenTaxonomy: () {},
            ),
          ),
        ),
      );

      expect(find.text('常用预设'), findsOneWidget);
      expect(find.text('近 7 天热门标签'), findsOneWidget);
      expect(find.text('二级学科'), findsNothing);
      expect(find.text('热门话题'), findsNothing);
      expect(find.text('#基础数学'), findsNothing);

      await tester.tap(find.byKey(const ValueKey('sheet-hot-0701')));
      await tester.pump();

      expect(find.text('常用预设'), findsOneWidget);
      expect(find.text('二级学科'), findsOneWidget);
      expect(find.text('热门话题'), findsOneWidget);
      expect(find.text('#基础数学'), findsOneWidget);
      expect(find.text('#傅里叶变换'), findsOneWidget);
      expect(find.text('近 7 天热门标签'), findsNothing);
      expect(find.text('#金融学'), findsNothing);
    },
  );
}
