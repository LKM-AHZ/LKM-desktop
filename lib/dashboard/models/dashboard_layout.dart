/// Shared card layout IDs and migration for mobile / desktop dashboards.
class DashboardLayout {
  DashboardLayout._();

  /// V2 default and only configurable dashboard sections. Account details,
  /// weather, mini apps and the community spotlight are now fixed placement
  /// blocks above this scrolling list.
  static const defaultCardLayouts = [
    'questions',
    'projects',
    'columns',
    'competitions',
  ];

  /// Legacy full-height column groups → individual section cards.
  static const columnToCards = <String, List<String>>{
    'postsColumn': ['columns'],
    'socialColumn': ['notifications'],
    'chatsColumn': ['chatList'],
  };

  /// Normalize a saved layout list: expand old column IDs, drop unactivated.
  static List<String> resolveCardLayouts(List<String>? layouts) {
    const previousLkmDefault = [
      'personal',
      'questions',
      'projects',
      'columns',
      'competitions',
      'leaderboard',
    ];
    const previousFullDefault = [
      'personal',
      'questions',
      'projects',
      'columns',
      'competitions',
      'leaderboard',
      'weather',
      'chatList',
      'notifications',
    ];
    const legacyDefault = [
      'checkIn',
      'weather',
      'fortuneCard',
      'postFeatured',
      'friendsOverview',
      'notifications',
      'chatList',
      'fortuneGraph',
    ];
    final source =
        (layouts == null ||
            layouts.isEmpty ||
            layouts.join(',') == legacyDefault.join(',') ||
            layouts.join(',') == previousLkmDefault.join(',') ||
            layouts.join(',') == previousFullDefault.join(','))
        ? defaultCardLayouts
        : layouts;
    final normalized = source
        .expand((id) => columnToCards[id] ?? <String>[id])
        .map((id) => id == 'postFeatured' ? 'columns' : id)
        .where(defaultCardLayouts.contains)
        .toSet()
        .toList();
    // A saved upstream-only layout must still open a usable LKM home.
    return normalized.isEmpty ? List.of(defaultCardLayouts) : normalized;
  }
}
