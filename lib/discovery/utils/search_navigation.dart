import 'package:auto_route/auto_route.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:island/discovery/models/search_scope.dart';
import 'package:island/route.gr.dart';

export 'package:island/discovery/models/search_scope.dart';

/// Section the universal search page currently searches.
///
/// The same value drives the scope menu in the search field, the result tab
/// strip and the default chosen by contextual entries (for example chat opens
/// the search page with [SearchScope.info]).
final searchScopeProvider = NotifierProvider<SearchScopeNotifier, SearchScope>(
  SearchScopeNotifier.new,
);

class SearchScopeNotifier extends Notifier<SearchScope> {
  @override
  SearchScope build() => SearchScope.all;

  void select(SearchScope scope) => state = scope;
}

/// Root-tab index the search page should return to, when it was opened from a
/// contextual search box rather than from the search tab itself.
final searchReturnTabProvider = NotifierProvider<SearchReturnTabNotifier, int?>(
  SearchReturnTabNotifier.new,
);

class SearchReturnTabNotifier extends Notifier<int?> {
  @override
  int? build() => null;

  void set(int? index) => state = index;

  void clear() => state = null;
}

/// One-shot query handed to the universal search page by an outside entry
/// point (the command palette or a contextual search box).
final searchQuerySeedProvider =
    NotifierProvider<SearchQuerySeedNotifier, String?>(
      SearchQuerySeedNotifier.new,
    );

class SearchQuerySeedNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void seed(String query) => state = query;

  void clear() => state = null;
}

/// Focus request for the universal search field, bumped by entry points outside
/// the page.
final searchFocusRequestProvider =
    NotifierProvider<SearchFocusRequestNotifier, int>(
      SearchFocusRequestNotifier.new,
    );

class SearchFocusRequestNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void request() => state = state + 1;
}

/// Switches the tab shell to the universal search tab, optionally focusing
/// [scope] and remembering the tab it came from for the back action.
///
/// [tab] is the old three-section vocabulary kept for callers that already
/// pointed at the search page (explore's mobile app bar and the chat search
/// header). It is translated into the nine-scope vocabulary without touching
/// those pages.
enum SearchTab { posts, accounts, messages }

void openUniversalSearch(
  BuildContext context, {
  SearchScope? scope,
  SearchTab? tab,
}) {
  final container = ProviderScope.containerOf(context, listen: false);
  final resolvedScope =
      scope ??
      switch (tab) {
        SearchTab.posts => SearchScope.all,
        SearchTab.accounts => SearchScope.account,
        SearchTab.messages => SearchScope.info,
        null => null,
      };
  if (resolvedScope != null) {
    container.read(searchScopeProvider.notifier).select(resolvedScope);
  }

  final tabsRouter = AutoTabsRouter.of(context);
  final index = tabsRouter.stackData.indexWhere(
    (data) => data.name == UniversalSearchRoute.name,
  );
  if (index >= 0) {
    if (tabsRouter.activeIndex != index) {
      container
          .read(searchReturnTabProvider.notifier)
          .set(tabsRouter.activeIndex);
      tabsRouter.setActiveIndex(index);
    }
  }
}
