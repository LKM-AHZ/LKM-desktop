import 'package:material_ui/material_ui.dart';

/// Paper surfaces and ink accents for the home and desktop navigation only.
/// Surfaces follow the app theme, including dark mode and custom colors.
class WorkbenchPalette {
  WorkbenchPalette.of(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = scheme.brightness == Brightness.dark;
    isDark = dark;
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
    inkSoft = dark
        ? scheme.onSurface.withValues(alpha: .86)
        : const Color(0xFF405148);
    faint = dark
        ? scheme.onSurfaceVariant.withValues(alpha: .78)
        : const Color(0xFF929D97);
    gold = dark ? const Color(0xFFF0BC78) : const Color(0xFFD38A36);
    amberInk = dark ? const Color(0xFFF4C784) : const Color(0xFF99601F);
    amberSoft = dark ? const Color(0xFF3B2E20) : const Color(0xFFFBF0DE);
    successSoft = dark ? const Color(0xFF1A3A32) : const Color(0xFFE4F2ED);
    panelHover = dark
        ? Color.alphaBlend(accent.withValues(alpha: .06), panel)
        : const Color(0xFFF7FAF8);
  }

  late final bool isDark;
  late final Color canvas,
      rail,
      panel,
      panelHover,
      soft,
      line,
      ink,
      inkSoft,
      muted,
      faint,
      accent,
      accentSoft,
      gold,
      amberInk,
      amberSoft,
      successSoft;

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
