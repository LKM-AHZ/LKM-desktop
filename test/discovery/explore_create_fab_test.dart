import 'package:flutter_test/flutter_test.dart';
import 'package:island/discovery/models/explore_fab_anchor.dart';
import 'package:island/discovery/widgets/explore_create_fab.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _host({required SharedPreferences preferences, required Size bounds}) {
  return MaterialApp(
    home: Scaffold(
      body: Stack(
        children: [
          ExploreCreateFab(
            bounds: bounds,
            preferences: preferences,
            onPick: (_) {},
          ),
        ],
      ),
    ),
  );
}

void main() {
  testWidgets('dragging snaps to the side and restores after rebuild', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    const bounds = Size(390, 700);

    await tester.pumpWidget(_host(preferences: preferences, bounds: bounds));
    await tester.pump();
    final fab = find.byKey(const ValueKey('explore-create-fab'));
    expect(tester.getTopLeft(fab), const Offset(330, 640));

    await tester.drag(fab, const Offset(-220, -180));
    await tester.pumpAndSettle();

    final snapped = tester.getTopLeft(fab);
    expect(snapped.dx, ExploreFabAnchor.edge);
    expect(snapped.dy, lessThan(520));

    final saved = ExploreFabAnchor.read(preferences);
    expect(saved?.side, ExploreFabSide.left);
    expect(
      saved?.verticalFraction,
      closeTo((snapped.dy - 56) / (640 - 56), 0.001),
    );

    // Remounting simulates a later page visit or app launch. The docked side
    // and height must come back from local preferences.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.pumpWidget(_host(preferences: preferences, bounds: bounds));
    await tester.pumpAndSettle();
    final restored = tester.getTopLeft(
      find.byKey(const ValueKey('explore-create-fab')),
    );
    expect(restored.dx, ExploreFabAnchor.edge);
    expect(restored.dy, closeTo(snapped.dy, 0.5));
  });
}
