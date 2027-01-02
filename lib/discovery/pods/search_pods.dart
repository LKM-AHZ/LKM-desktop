import 'dart:async';

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/core/api/api_client.dart';
import 'package:island/core/api/api_providers.dart';
import 'package:island/core/api/columns_api.dart';
import 'package:island/core/api/content_api.dart';
import 'package:island/core/api/projects_api.dart';
import 'package:island/core/api/search_api.dart';
import 'package:island/core/config.dart';
import 'package:island/hub/pods/hub_pod.dart';

const _kSearchHistoryKey = 'universal_search_history_v1';
const kSearchHistoryLimit = 10;

/// Local search history. Keys are stored in [SharedPreferences] because there
/// is no search-history endpoint yet.
final searchHistoryProvider =
    NotifierProvider<SearchHistoryNotifier, List<String>>(
      SearchHistoryNotifier.new,
    );

class SearchHistoryNotifier extends Notifier<List<String>> {
  @override
  List<String> build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return prefs.getStringList(_kSearchHistoryKey) ?? const [];
  }

  void add(String query) {
    final value = query.trim();
    if (value.isEmpty) return;
    final next = [
      value,
      ...state.where((item) => item != value),
    ].take(kSearchHistoryLimit).toList(growable: false);
    state = next;
    unawaited(
      ref
          .read(sharedPreferencesProvider)
          .setStringList(_kSearchHistoryKey, next),
    );
  }

  void remove(String query) {
    final next = state.where((item) => item != query).toList(growable: false);
    state = next;
    unawaited(
      ref
          .read(sharedPreferencesProvider)
          .setStringList(_kSearchHistoryKey, next),
    );
  }

  void clear() {
    state = const [];
    unawaited(ref.read(sharedPreferencesProvider).remove(_kSearchHistoryKey));
  }
}

/// Top content for the compact search suggestions ("本周热议"), ranked by the
/// server (like×2 + comment×3 within the last week).
final searchHotTopicsProvider =
    FutureProvider.autoDispose<List<LkmContentItem>>((ref) async {
      final session = ref.watch(lkmApiSessionProvider);
      return session.run(
        () => ref.watch(contentApiProvider).hotTopics(days: 7, limit: 10),
      );
    });

class SearchLandingAux {
  const SearchLandingAux({
    required this.columns,
    required this.projects,
    required this.boards,
  });

  final List<ColumnSummary> columns;
  final List<ProjectSummary> projects;
  final List<LkmBoard> boards;
}

Future<T> _safeFetch<T>(Future<T> Function() request, T fallback) async {
  try {
    return await request();
  } catch (_) {
    return fallback;
  }
}

/// Directory data used on the empty search page and by the local directory
/// scopes until the backend exposes real search endpoints for them.
final searchLandingAuxProvider = FutureProvider.autoDispose<SearchLandingAux>((
  ref,
) async {
  final session = ref.watch(lkmApiSessionProvider);
  final results = await Future.wait<dynamic>([
    _safeFetch(
      () =>
          session.run(() => ref.read(columnsApiProvider).columns(pageSize: 20)),
      const ColumnPage(items: [], total: 0, page: 1, pages: 0),
    ),
    _safeFetch(
      () => session.run(() => ref.read(projectsApiProvider).projects()),
      const <ProjectSummary>[],
    ),
    _safeFetch(
      () => session.run(() => ref.read(contentApiProvider).boards()),
      const <LkmBoard>[],
    ),
  ]);
  return SearchLandingAux(
    columns: (results[0] as ColumnPage).items,
    projects: results[1] as List<ProjectSummary>,
    boards: results[2] as List<LkmBoard>,
  );
});

// ———————— 服务端口径：聚合计数 / 标签统计 / 榜单 / 联想 ————————

/// Per-scope hit counts for the scope tab strip; null on failure (tabs fall
/// back to plain labels).
final searchCountsProvider = FutureProvider.autoDispose
    .family<SearchCounts?, String>((ref, query) async {
      if (query.trim().isEmpty) return null;
      final session = ref.watch(lkmApiSessionProvider);
      return _safeFetch(
        () => session.run(() => ref.read(searchApiProvider).counts(query)),
        null,
      );
    });

/// Tag stats for the `#tag` search banner; null on failure.
final searchTagStatsProvider = FutureProvider.autoDispose
    .family<SearchTagStats?, String>((ref, tag) async {
      if (tag.trim().isEmpty) return null;
      final session = ref.watch(lkmApiSessionProvider);
      return _safeFetch(
        () => session.run(() => ref.read(searchApiProvider).tagStats(tag)),
        null,
      );
    });

/// Strict tag-member search results (`GET /search?tag=`).
final tagSearchResultsProvider = FutureProvider.autoDispose
    .family<ApiPage<SearchHit>, String>((ref, tag) {
      final session = ref.watch(lkmApiSessionProvider);
      return session.run(
        () => ref.read(searchApiProvider).searchByTag(tag, limit: 30),
      );
    });

/// 优秀专栏榜：关注数 → 点赞数 → 创建时间（服务端口径）。
final featuredColumnsProvider = FutureProvider.autoDispose<List<SearchHit>>((
  ref,
) async {
  final session = ref.watch(lkmApiSessionProvider);
  return _safeFetch(
    () => session.run(
      () => ref.read(searchApiProvider).featuredColumns(limit: 10),
    ),
    const <SearchHit>[],
  );
});

/// 精品榜：赞×2+评×3+浏览÷10（服务端口径）。
final premiumContentProvider = FutureProvider.autoDispose<List<SearchHit>>((
  ref,
) async {
  final session = ref.watch(lkmApiSessionProvider);
  return _safeFetch(
    () => session.run(
      () => ref.read(searchApiProvider).premiumContent(limit: 10),
    ),
    const <SearchHit>[],
  );
});

/// 活跃人员榜：窗口内作者发布与互动贡献（服务端口径）。
final activePeopleProvider =
    FutureProvider.autoDispose<List<SearchActivePerson>>((ref) async {
      final session = ref.watch(lkmApiSessionProvider);
      return _safeFetch(
        () => session.run(
          () => ref.read(searchApiProvider).activePeople(limit: 5),
        ),
        const <SearchActivePerson>[],
      );
    });

/// 兴趣推荐内容源：关注板块内最新内容（匿名/无关注回落近 7 天精品口径）。
final searchRecommendationsProvider =
    FutureProvider.autoDispose<List<SearchHit>>((ref) async {
      final session = ref.watch(lkmApiSessionProvider);
      return _safeFetch(
        () => session.run(
          () => ref.read(searchApiProvider).recommendations(limit: 6),
        ),
        const <SearchHit>[],
      );
    });

/// Type-ahead suggestions while typing (debounced by the search screen).
final searchSuggestionsProvider = FutureProvider.autoDispose
    .family<List<SearchSuggestion>, String>((ref, query) async {
      if (query.trim().isEmpty) return const <SearchSuggestion>[];
      final session = ref.watch(lkmApiSessionProvider);
      return _safeFetch(
        () => session.run(() => ref.read(searchApiProvider).suggest(query)),
        const <SearchSuggestion>[],
      );
    });
