import 'package:material_ui/material_ui.dart';

/// Paper surfaces and ink accents for the home and desktop navigation only.
/// Surfaces follow the app theme, including dark mode and custom colors.
class WorkbenchPalette {
  WorkbenchPalette.of(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = scheme.brightness == Brightness.dark;
    canvas = scheme.surface;
    rail = dark
        ? scheme.surfaceContainerLow
        : Color.lerp(scheme.surface, scheme.surfaceContainerLow, .6)!;
    panel = scheme.surfaceContainerLow;
    soft = scheme.surfaceContainer;
    line = scheme.outlineVariant;
    ink = scheme.onSurface;
    muted = scheme.onSurfaceVariant;
    accent = dark ? const Color(0xFF76E1D0) : const Color(0xFF0D8D84);
    accentSoft = dark ? const Color(0xFF243E35) : const Color(0xFFDDEFE9);
  }

  late final Color canvas,
      rail,
      panel,
      soft,
      line,
      ink,
      muted,
      accent,
      accentSoft;

  ThemeData applyTo(ThemeData base) => base.copyWith(
    colorScheme: base.colorScheme.copyWith(
      primary: accent,
      onPrimary: base.brightness == Brightness.dark ? hero : Colors.white,
      primaryContainer: accentSoft,
      onPrimaryContainer: base.brightness == Brightness.dark ? mint : hero,
      surface: canvas,
      surfaceContainerLow: panel,
      outlineVariant: line,
    ),
  );

  static const hero = Color(0xFF162B23);
  static const heroEnd = Color(0xFF203F34);
  static const heroText = Color(0xFFF7FAF5);
  static const mint = Color(0xFF76E1D0);
  static const amber = Color(0xFFEAB15D);
}
