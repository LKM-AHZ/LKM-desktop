import 'package:island/core/api/content_api.dart';
import 'package:island/discovery/models/explore_algorithm.dart';

/// Ranks the already-loaded Explore items for the selected algorithm.
///
/// The redesigned feed reads the rich content list, which has no server-side
/// ranking switch. Keeping the order local means changing the preference is
/// immediate and does not require another network round-trip.
List<LkmContentItem> rankExploreItems(
  Iterable<LkmContentItem> items, {
  required ExploreAlgorithm algorithm,
  Set<String> followedBoardIds = const <String>{},
}) {
  final ranked = items.toList(growable: false);
  if (ranked.length < 2 || algorithm == ExploreAlgorithm.latest) {
    ranked.sort(_latestFirst);
    return ranked;
  }

  int hotScore(LkmContentItem item) {
    return item.likeCount * 2 + item.commentCount * 3;
  }

  int compareHot(LkmContentItem a, LkmContentItem b) {
    final byScore = hotScore(b).compareTo(hotScore(a));
    return byScore != 0 ? byScore : _latestFirst(a, b);
  }

  if (algorithm == ExploreAlgorithm.top) {
    ranked.sort(compareHot);
    return ranked;
  }

  // Personalized: followed boards first, then engagement, then recency.
  bool isFollowed(LkmContentItem item) {
    final boardId = item.boardId;
    return boardId != null && followedBoardIds.contains(boardId);
  }

  ranked.sort((a, b) {
    final followedA = isFollowed(a);
    final followedB = isFollowed(b);
    if (followedA != followedB) return followedA ? -1 : 1;
    return compareHot(a, b);
  });
  return ranked;
}

DateTime _publishedAt(LkmContentItem item) =>
    item.publishedAt ?? item.createdAt;

int _latestFirst(LkmContentItem a, LkmContentItem b) {
  final byTime = _publishedAt(b).compareTo(_publishedAt(a));
  return byTime != 0 ? byTime : a.id.compareTo(b.id);
}
