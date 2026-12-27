import 'dart:convert';

import 'package:island/dashboard/models/dashboard_layout.dart';

/// Stable IDs for the configurable blocks of the phone dashboard.
///
/// The community IDs are shared with [DashboardLayout.defaultCardLayouts] so a
/// community card keeps the same identity on every form factor.
class MobileDashboardModules {
  MobileDashboardModules._();

  static const hero = 'hero';
  static const nextUp = 'nextUp';
  static const miniApps = 'miniApps';
  static const overview = 'overview';
  static const spotlight = 'spotlight';

  /// Phone-specific blocks above the community list.
  static const fixedIds = [hero, nextUp, miniApps, overview, spotlight];

  static const communityIds = DashboardLayout.defaultCardLayouts;

  static const defaultOrder = [
    hero,
    nextUp,
    miniApps,
    overview,
    spotlight,
    ...communityIds,
  ];

  static bool isCommunity(String id) => communityIds.contains(id);
}

/// One phone module's persisted state: its stable ID, visibility and an open
/// ended presentation variant for future density options.
class MobileDashboardModuleConfig {
  const MobileDashboardModuleConfig({
    required this.id,
    this.visible = true,
    this.variant = 'auto',
  });

  final String id;
  final bool visible;
  final String variant;

  MobileDashboardModuleConfig copyWith({bool? visible, String? variant}) {
    return MobileDashboardModuleConfig(
      id: id,
      visible: visible ?? this.visible,
      variant: variant ?? this.variant,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'visible': visible,
    'variant': variant,
  };
}

/// Persisted phone layout. It lives beside [DashboardConfig] rather than inside
/// the legacy `vertical_layouts` list, which older clients only understand for
/// the four community cards.
class MobileDashboardConfig {
  const MobileDashboardConfig({this.version = 2, required this.modules});

  static const currentVersion = 2;

  final int version;
  final List<MobileDashboardModuleConfig> modules;

  factory MobileDashboardConfig.defaults() {
    return MobileDashboardConfig(
      modules: [
        for (final id in MobileDashboardModules.defaultOrder)
          MobileDashboardModuleConfig(id: id),
      ],
    );
  }

  /// Translate a layout saved by the previous (community-cards-only) editor.
  /// Existing order and removed cards are preserved; new phone blocks default
  /// to visible above them.
  factory MobileDashboardConfig.fromLegacyLayouts(List<String>? layouts) {
    final communityOrder = DashboardLayout.resolveCardLayouts(layouts);
    return MobileDashboardConfig(
      modules: [
        for (final id in MobileDashboardModules.fixedIds)
          MobileDashboardModuleConfig(id: id),
        for (final id in communityOrder) MobileDashboardModuleConfig(id: id),
        for (final id in MobileDashboardModules.communityIds)
          if (!communityOrder.contains(id))
            MobileDashboardModuleConfig(id: id, visible: false),
      ],
    );
  }

  /// Parse stored JSON defensively. Unknown/duplicate IDs are dropped; known
  /// modules missing from the stored list are appended as hidden so an older
  /// or partially written config can never make a module permanently
  /// unreachable.
  static MobileDashboardConfig resolve(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return MobileDashboardConfig.defaults();
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return MobileDashboardConfig.defaults();
      final rawItems = decoded['items'];
      if (rawItems is! List) return MobileDashboardConfig.defaults();
      final byId = <String, MobileDashboardModuleConfig>{};
      for (final item in rawItems) {
        if (item is! Map) continue;
        final id = item['id'];
        if (id is! String ||
            !MobileDashboardModules.defaultOrder.contains(id)) {
          continue;
        }
        if (byId.containsKey(id)) continue;
        final visible = item['visible'];
        final variant = item['variant'];
        byId[id] = MobileDashboardModuleConfig(
          id: id,
          visible: visible is bool ? visible : true,
          variant: variant is String && variant.isNotEmpty ? variant : 'auto',
        );
      }
      if (byId.isEmpty) return MobileDashboardConfig.defaults();
      return MobileDashboardConfig(
        version: decoded['version'] is int
            ? decoded['version'] as int
            : currentVersion,
        modules: [
          ...byId.values,
          for (final id in MobileDashboardModules.defaultOrder)
            if (!byId.containsKey(id))
              MobileDashboardModuleConfig(id: id, visible: false),
        ],
      );
    } on FormatException {
      return MobileDashboardConfig.defaults();
    }
  }

  List<String> get visibleModuleIds => [
    for (final module in modules)
      if (module.visible) module.id,
  ];

  Map<String, dynamic> toJson() => {
    'version': currentVersion,
    'items': [for (final module in modules) module.toJson()],
  };
}
