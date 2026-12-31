import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:island/discovery/models/explore_fab_anchor.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test(
    'defaults to the bottom-right corner and survives a round trip',
    () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();

      expect(ExploreFabAnchor.read(preferences), isNull);
      expect(
        ExploreFabAnchor.defaultAnchor.resolve(const Size(390, 700)),
        const Offset(314, 624),
      );

      const saved = ExploreFabAnchor(
        side: ExploreFabSide.left,
        verticalFraction: 0.25,
      );
      saved.save(preferences);
      final restored = ExploreFabAnchor.read(preferences);

      expect(restored?.side, ExploreFabSide.left);
      expect(restored?.verticalFraction, 0.25);
    },
  );

  test('snaps to the nearest edge and keeps the vertical ratio on resize', () {
    final anchor = ExploreFabAnchor.fromPosition(
      const Offset(94, 444),
      const Size(390, 700),
    );

    expect(anchor.side, ExploreFabSide.left);
    final resolved = anchor.resolve(const Size(390, 700));
    expect(resolved.dx, ExploreFabAnchor.edge);
    expect(resolved.dy, closeTo(444, 0.001));

    final wider = anchor.resolve(const Size(900, 700));
    expect(wider.dx, ExploreFabAnchor.edge);
    expect(wider.dy, closeTo(resolved.dy, 0.001));

    final right = ExploreFabAnchor.fromPosition(
      const Offset(300, 100),
      const Size(390, 700),
    );
    expect(right.side, ExploreFabSide.right);
    expect(right.resolve(const Size(900, 700)).dx, 824);
  });

  test('ignores malformed local data and uses safe clamps', () async {
    SharedPreferences.setMockInitialValues({
      ExploreFabAnchor.storageKey: '{broken',
    });
    final preferences = await SharedPreferences.getInstance();
    expect(ExploreFabAnchor.read(preferences), isNull);

    final anchor = ExploreFabAnchor.fromPosition(
      const Offset(-500, 5000),
      const Size(390, 700),
    );
    expect(anchor.side, ExploreFabSide.left);
    expect(anchor.verticalFraction, 1);
    expect(anchor.resolve(const Size(390, 700)).dx, ExploreFabAnchor.edge);
    expect(anchor.resolve(const Size(390, 700)).dy, 624);
  });
}
