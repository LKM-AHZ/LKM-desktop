import 'package:material_ui/material_ui.dart';

/// Palette of the chosen Explore redesign (方案 B「留白分隔」).
///
/// The rest of the app keeps its theme-driven colors; Explore deliberately
/// pins this light editorial palette so the flat typography, the lime
/// highlighter and the hairline rules stay consistent across platforms.
abstract final class ExplorePalette {
  static const bg = Color(0xFFF3F5EF);
  static const surface = Color(0xFFFFFEFA);
  static const ink = Color(0xFF14231C);
  static const ink2 = Color(0xFF34453C);
  static const text = Color(0xFF57685F);
  static const muted = Color(0xFF6B7B73);
  static const faint = Color(0xFF8D9A93);
  static const brand = Color(0xFF0F3B2E);
  static const brand700 = Color(0xFF174B3B);
  static const brand600 = Color(0xFF1F604B);
  static const brand500 = Color(0xFF2F7D62);
  static const brand50 = Color(0xFFEFF6F0);
  static const brand100 = Color(0xFFE4EFE7);
  static const lime = Color(0xFFD8F08F);
  static const limeSoft = Color(0xFFEEF7D2);
  static const violet = Color(0xFF6D59A6);
  static const violetSoft = Color(0xFFF0ECFA);
  static const violetLine = Color(0xFFDDD5F1);
  static const coral = Color(0xFFC45F42);
  static const amber = Color(0xFFB97B24);
  static const blue = Color(0xFF4670B8);

  static const line = Color(0x1614231C); // rgba(20,35,28,.085)
  static const lineSoft = Color(0x1314231C);
  static const cardBorder = Color(0x1114231C);
  static const shadow = Color(0x1A0F3B2E);

  static const avatarColors = <Color>[
    Color(0xFFD98A3D),
    Color(0xFF2E7C60),
    Color(0xFFC8664B),
    Color(0xFF4E7DC4),
    Color(0xFF8068BD),
    Color(0xFF3A9A92),
    Color(0xFFB65B76),
  ];

  static Color avatarFor(String value) {
    if (value.isEmpty) return avatarColors[1];
    var hash = 0;
    for (final code in value.codeUnits) {
      hash = (hash * 31 + code) & 0x7fffffff;
    }
    return avatarColors[hash % avatarColors.length];
  }
}
