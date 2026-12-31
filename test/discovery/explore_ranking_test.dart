import 'package:flutter_test/flutter_test.dart';
import 'package:island/core/api/content_api.dart';
import 'package:island/discovery/models/explore_algorithm.dart';
import 'package:island/discovery/utils/explore_ranking.dart';

LkmContentItem _item(
  String id, {
  required String boardId,
  required int daysAgo,
  required int likes,
  required int comments,
}) {
  final published = DateTime(2026, 12, 31).subtract(Duration(days: daysAgo));
  return LkmContentItem(
    id: id,
    contentType: 'discussion',
    title: id,
    excerpt: '',
    content: '',
    authorName: 'tester',
    tags: const [],
    viewCount: 0,
    likeCount: likes,
    commentCount: comments,
    createdAt: published,
    publishedAt: published,
    boardId: boardId,
  );
}

void main() {
  final items = [
    _item('a', boardId: 'board-a', daysAgo: 4, likes: 1, comments: 0),
    _item('b', boardId: 'followed', daysAgo: 1, likes: 0, comments: 0),
    _item('c', boardId: 'board-x', daysAgo: 2, likes: 10, comments: 5),
    _item('d', boardId: 'board-y', daysAgo: 3, likes: 2, comments: 2),
  ];

  test('latest orders by published time', () {
    final ranked = rankExploreItems(items, algorithm: ExploreAlgorithm.latest);
    expect(ranked.map((e) => e.id), ['b', 'c', 'd', 'a']);
  });

  test('top orders by engagement score', () {
    final ranked = rankExploreItems(items, algorithm: ExploreAlgorithm.top);
    expect(ranked.map((e) => e.id), ['c', 'd', 'a', 'b']);
  });

  test('personalized puts followed boards first then ranks by engagement', () {
    final ranked = rankExploreItems(
      items,
      algorithm: ExploreAlgorithm.personalized,
      followedBoardIds: const {'followed'},
    );
    expect(ranked.map((e) => e.id), ['b', 'c', 'd', 'a']);
  });

  test('storage values fall back to personalized', () {
    expect(ExploreAlgorithm.fromStorage('top'), ExploreAlgorithm.top);
    expect(ExploreAlgorithm.fromStorage('latest'), ExploreAlgorithm.latest);
    expect(
      ExploreAlgorithm.fromStorage('unknown'),
      ExploreAlgorithm.personalized,
    );
    expect(ExploreAlgorithm.fromStorage(null), ExploreAlgorithm.personalized);
  });
}
