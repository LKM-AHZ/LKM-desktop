import 'package:flutter/gestures.dart' show kLongPressTimeout;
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
  testWidgets('long-press drag snaps to the side and restores after rebuild', (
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
    expect(tester.getTopLeft(fab), const Offset(314, 624));

    final gesture = await tester.startGesture(tester.getCenter(fab));
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
    await gesture.moveBy(const Offset(-220, -180));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    final snapped = tester.getTopLeft(fab);
    expect(snapped.dx, ExploreFabAnchor.edge);
    expect(snapped.dy, closeTo(444, 0.5));

    final saved = ExploreFabAnchor.read(preferences);
    expect(saved?.side, ExploreFabSide.left);
    expect(saved?.verticalFraction, closeTo((444 - 56) / (624 - 56), 0.001));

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
    expect(restored.dy, closeTo(444, 0.5));
  });
}
