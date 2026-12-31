import 'package:flutter_test/flutter_test.dart';
import 'package:island/discovery/models/explore_algorithm.dart';
import 'package:island/discovery/widgets/explore_algorithm_controls.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('mobile card shows all three tendencies and reports a tap', (
    tester,
  ) async {
    ExploreAlgorithm? picked;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ExploreAlgorithmCard(
            selected: ExploreAlgorithm.personalized,
            onSelected: (value) => picked = value,
          ),
        ),
      ),
    );

    expect(find.text('算法倾向'), findsOneWidget);
    expect(find.text('切换后帖子流排序即时生效'), findsOneWidget);
    expect(find.text('个性化'), findsOneWidget);
    expect(find.text('热门'), findsOneWidget);
    expect(find.text('最新'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('explore-algorithm-top')));
    expect(picked, ExploreAlgorithm.top);
  });

  testWidgets('desktop filter opens a three-choice algorithm menu', (
    tester,
  ) async {
    ExploreAlgorithm? picked;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: ExploreAlgorithmMenuButton(
              selected: ExploreAlgorithm.personalized,
              onSelected: (value) => picked = value,
            ),
          ),
        ),
      ),
    );

    expect(find.text('筛选 · 个性化'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('explore-algorithm-menu')));
    await tester.pumpAndSettle();

    expect(find.text('筛选 · 算法倾向'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('explore-algorithm-option-top')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('explore-algorithm-option-latest')),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(const ValueKey('explore-algorithm-option-top')),
    );
    await tester.pumpAndSettle();
    expect(picked, ExploreAlgorithm.top);
  });
}
