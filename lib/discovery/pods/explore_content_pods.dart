import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/core/api/api_client.dart';
import 'package:island/core/api/api_providers.dart';
import 'package:island/core/api/content_api.dart';

/// Cursor-free page state for the redesigned Explore feed.
///
/// The rich `contentItems` GraphQL query yields everything the new flat
/// timeline needs in one round-trip: board id, tags, engagement counters and
/// author information. Pages are appended on demand, so the feed is unbounded
/// until the server reports the last page.
class ExploreFeedState {
  const ExploreFeedState({
    required this.items,
    required this.page,
    required this.pages,
    required this.total,
    this.loadingMore = false,
    this.loadMoreError,
  });

  final List<LkmContentItem> items;
  final int page;
  final int pages;
  final int total;
  final bool loadingMore;
  final String? loadMoreError;

  bool get hasMore => page < pages;

  ExploreFeedState copyWith({
    List<LkmContentItem>? items,
    int? page,
    int? pages,
    int? total,
    bool? loadingMore,
    String? loadMoreError,
    bool clearLoadMoreError = false,
  }) => ExploreFeedState(
    items: items ?? this.items,
    page: page ?? this.page,
    pages: pages ?? this.pages,
    total: total ?? this.total,
    loadingMore: loadingMore ?? this.loadingMore,
    loadMoreError: clearLoadMoreError
        ? null
        : (loadMoreError ?? this.loadMoreError),
  );
}

class ExploreFeedNotifier extends AsyncNotifier<ExploreFeedState> {
  static const int pageSize = 20;

  Future<ApiPage<LkmContentItem>> _fetch(int page) {
    final session = ref.read(lkmApiSessionProvider);
    return session.run(
      () => ref.read(contentApiProvider).items(page: page, pageSize: pageSize),
    );
  }

  Future<ExploreFeedState> _firstPage() async {
    final page = await _fetch(1);
    return ExploreFeedState(
      items: page.items,
      page: page.page,
      pages: page.pages,
      total: page.total,
    );
  }

  @override
  Future<ExploreFeedState> build() => _firstPage();

  /// Pull-to-refresh / retry from the first page. Existing content is replaced
  /// atomically only when the request succeeds.
  Future<void> refresh() async {
    try {
      final next = await _firstPage();
      state = AsyncData(next);
    } catch (error, stackTrace) {
      if (state.value == null) {
        state = AsyncError(error, stackTrace);
      } else {
        state = AsyncData(state.value!.copyWith(loadMoreError: '$error'));
      }
    }
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null ||
        current.loadingMore ||
        !current.hasMore ||
        state.isLoading) {
      return;
    }
    state = AsyncData(
      current.copyWith(loadingMore: true, clearLoadMoreError: true),
    );
    try {
      final next = await _fetch(current.page + 1);
      final existingIds = current.items.map((e) => e.id).toSet();
      final merged = [
        ...current.items,
        ...next.items.where((e) => !existingIds.contains(e.id)),
      ];
      state = AsyncData(
        current.copyWith(
          items: merged,
          page: next.page,
          pages: next.pages,
          total: next.total,
          loadingMore: false,
          clearLoadMoreError: true,
        ),
      );
    } catch (error) {
      state = AsyncData(
        current.copyWith(loadingMore: false, loadMoreError: '$error'),
      );
    }
  }
}

final exploreFeedProvider =
    AsyncNotifierProvider.autoDispose<ExploreFeedNotifier, ExploreFeedState>(
      ExploreFeedNotifier.new,
    );

/// Boards the viewer follows (`GET /content/boards/me/following`).
///
/// Guests get an empty list without a network round-trip; the rail then shows
/// a login hint instead of a fake followed list.
final exploreFollowedBoardsProvider =
    FutureProvider.autoDispose<List<LkmFollowBoard>>((ref) async {
      final session = ref.watch(lkmApiSessionProvider);
      if (!session.isSignedIn) return const [];
      return session.run(() => ref.read(contentApiProvider).followingBoards());
    });
