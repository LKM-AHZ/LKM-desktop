import 'dart:async';

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/core/api/api_providers.dart';
import 'package:island/core/api/columns_api.dart';
import 'package:island/core/api/content_api.dart';
import 'package:island/core/api/projects_api.dart';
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

int _engagementScore(LkmContentItem item) =>
    item.likeCount * 2 + item.commentCount * 3;

/// Top content for the compact search suggestions ("本周热议"). There is no
/// server ranking endpoint for this yet, so the first content page is ranked
/// by engagement on the client.
final searchHotTopicsProvider =
    FutureProvider.autoDispose<List<LkmContentItem>>((ref) async {
      final session = ref.watch(lkmApiSessionProvider);
      final page = await session.run(
        () => ref.watch(contentApiProvider).items(pageSize: 20),
      );
      final sorted = [...page.items]
        ..sort((a, b) => _engagementScore(b).compareTo(_engagementScore(a)));
      return sorted.take(10).toList(growable: false);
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
