import 'dart:convert';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Which horizontal edge the mobile create button is docked to.
enum ExploreFabSide { left, right }

/// A size-independent description of the mobile create button's position.
///
/// Storing the docked side and the vertical fraction instead of raw pixels
/// keeps the button on its chosen edge when the window or screen is resized.
@immutable
class ExploreFabAnchor {
  const ExploreFabAnchor({required this.side, required this.verticalFraction});

  static const storageKey = 'explore_create_fab_anchor_v1';
  static const size = 58.0;
  static const edge = 18.0;
  static const topSafe = 56.0;

  static const defaultAnchor = ExploreFabAnchor(
    side: ExploreFabSide.right,
    verticalFraction: 1,
  );

  final ExploreFabSide side;
  final double verticalFraction;

  static ExploreFabAnchor? read(SharedPreferences preferences) {
    final raw = preferences.getString(storageKey);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final side = switch (decoded['side']) {
        'left' => ExploreFabSide.left,
        'right' => ExploreFabSide.right,
        _ => null,
      };
      final fraction = decoded['verticalFraction'];
      if (side == null || fraction is! num || !fraction.isFinite) return null;
      return ExploreFabAnchor(
        side: side,
        verticalFraction: fraction.toDouble().clamp(0, 1).toDouble(),
      );
    } on FormatException {
      return null;
    }
  }

  String encode() =>
      jsonEncode({'side': side.name, 'verticalFraction': verticalFraction});

  void save(SharedPreferences preferences) {
    preferences.setString(storageKey, encode());
  }

  /// Resolves this anchor for the current viewport.
  Offset resolve(Size bounds) {
    final maxX = maxXFor(bounds);
    final maxY = maxYFor(bounds);
    final top = topSafe + verticalFraction * math.max(0, maxY - topSafe);
    return Offset(side == ExploreFabSide.left ? edge : maxX, top);
  }

  /// Captures the edge and vertical fraction after a drag ends.
  static ExploreFabAnchor fromPosition(Offset position, Size bounds) {
    final maxX = maxXFor(bounds);
    final maxY = maxYFor(bounds);
    final x = position.dx.clamp(edge, maxX).toDouble();
    final y = position.dy.clamp(topSafe, maxY).toDouble();
    final side = x + size / 2 < bounds.width / 2
        ? ExploreFabSide.left
        : ExploreFabSide.right;
    final span = maxY - topSafe;
    return ExploreFabAnchor(
      side: side,
      verticalFraction: span <= 0 ? 1 : ((y - topSafe) / span).clamp(0, 1),
    );
  }

  static double maxXFor(Size bounds) =>
      math.max(edge, bounds.width - size - edge).toDouble();

  static double maxYFor(Size bounds) =>
      math.max(topSafe, bounds.height - size - edge).toDouble();
}
